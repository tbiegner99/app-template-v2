import 'dart:async';

import '../core/auth/session_datasource.dart';
import '../core/auth/session_info.dart';
import '../core/auth/session_renewer.dart';
import '../core/logger.dart';
import '../core/notifications/notification_service.dart';
import '../datasources/app_settings_datasource.dart';
import '../datasources/auth_datasource.dart';

const _log = __SLUG_UPPER__Logger('AuthService');

class AuthService {
  final SessionDatasource _session;
  final AuthDatasource _authDs;
  final AppSettingsDatasource _settings;
  StreamSubscription<String>? _tokenRefreshSub;

  final SessionRenewer? _injectedRenewer;
  bool _sessionEnded = false;

  AuthService(this._session, this._authDs, this._settings, {SessionRenewer? renewer})
      : _injectedRenewer = renewer;

  SessionRenewer get _renewer => _injectedRenewer ?? SessionRenewer.shared;

  /// True once a session has ended without the user asking: a rejected
  /// renewal (here or in a background isolate), or a legacy session past
  /// expiry. Cleared by a successful sign-in.
  bool get sessionEnded => _sessionEnded;

  /// Returns true if the user should be treated as authenticated.
  ///
  /// Signed in means the device holds credentials the service has not
  /// rejected. Access-token freshness is the renewer's job, done here on
  /// start and resume:
  ///  - renewed or nothing to do -> signed in;
  ///  - renewal unavailable (offline, timeout, 5xx, ...) -> still signed in,
  ///    continuing from local data; renewal is retried on the next trigger;
  ///  - renewal rejected -> the renewer already ended the session -> false.
  Future<bool> checkSession() async {
    if (!await _session.hasCredentials()) {
      // Covers a rejection a background isolate already handled: this
      // isolate's in-memory state still needs clearing.
      if (await _settings.get(sessionEndedKey) == '1') await handleSessionEnded();
      return false;
    }

    final outcome = await _renewer.ensureFresh();
    if (outcome is Rejected) {
      await handleSessionEnded();
      return false;
    }

    await _populateSessionInfo();
    if (outcome is! Unavailable) await _registerTokenAndListenForRefresh();
    return true;
  }

  /// A session ended without the user asking: clears in-memory state but
  /// keeps the cached identity and local databases, so signing back in as the
  /// same account reuses them.
  Future<void> handleSessionEnded() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    SessionInfo.clear();
    _sessionEnded = true;
  }

  Future<String?> getUserId() => _settings.get('auth.user_id');

  Future<void> _populateSessionInfo() async {
    final id = await _settings.get('auth.user_id') ?? '';
    final email = await _settings.get('auth.user_email') ?? '';
    final displayName = await _settings.get('auth.user_display_name') ?? email;
    if (id.isNotEmpty) {
      SessionInfo.set(SessionUser(id: id, email: email, displayName: displayName));
    }
  }

  Future<void> signIn(String email, String password) async {
    final result = await _authDs.signIn(email, password);
    final userId = result.user['id'] as String?;
    final supertokensId = result.user['supertokens_id'] as String? ?? userId ?? '';
    if (result.frontToken != null) {
      await _session.saveSession(
        accessToken: result.accessToken ?? '',
        frontToken: result.frontToken!,
        supertokensUserId: supertokensId,
        refreshToken: result.refreshToken,
      );
      await _settings.remove(sessionEndedKey);
      _sessionEnded = false;
    }
    if (userId != null) {
      await _settings.set('auth.user_id', userId);
      await _settings.set('auth.user_email', email);
      await _settings.set('auth.user_display_name', result.user['displayName'] as String? ?? email);
    }
    SessionInfo.set(
      SessionUser(
        id: userId ?? '',
        email: email,
        displayName: result.user['displayName'] as String? ?? email,
      ),
    );
    await _registerTokenAndListenForRefresh();
  }

  Future<void> _registerTokenAndListenForRefresh() async {
    final fcmToken = await _getFcmToken();
    if (fcmToken != null) {
      await NotificationService.registerTokenWithBackend(fcmToken);
    }
    _tokenRefreshSub ??= NotificationService.onTokenRefresh.listen((newToken) {
      NotificationService.registerTokenWithBackend(newToken);
    });
  }

  Future<void> signOut() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    // Deregister device token before clearing session
    final fcmToken = await _getFcmToken();
    if (fcmToken != null) {
      await NotificationService.deregisterToken(fcmToken);
    }
    try {
      await _authDs.signOut();
    } catch (e) {
      // Best-effort: the device is signed out locally either way, and the
      // server session expires on its own if this call could not be made.
      _log.warning('server sign-out failed: ${e.runtimeType}');
    }
    await _session.clearCredentials();
    await _settings.remove('auth.user_id');
    await _settings.remove('auth.user_email');
    await _settings.remove('auth.user_display_name');
    SessionInfo.clear();
  }

  Future<String?> _getFcmToken() async {
    try {
      return await NotificationService.getToken();
    } catch (e) {
      _log.warning('could not read the FCM token: ${e.runtimeType}');
      return null;
    }
  }
}
