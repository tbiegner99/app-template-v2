import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kAccessToken = 'auth.access_token';
const _kRefreshToken = 'auth.refresh_token';
const _kFrontToken = 'auth.front_token';
const _kUserId = 'auth.supertokens_user_id';

/// What the device currently holds .
enum CredentialKind {
  /// No credential values.
  none,

  /// Access and front token, but no refresh token: installed before
  /// session renewal was possible.
  legacy,

  /// A refresh token is present.
  full,
}

/// Secure-storage backed credential store. Reads always hit the platform
/// store, so there is no per-isolate cache to go stale between the app and
/// background isolates.
///
/// The device clock is only used to decide *when to attempt* a renewal
/// ([isAccessStale]); it never decides that a session has ended.
class SessionDatasource {
  final FlutterSecureStorage _storage;
  final DateTime Function() _now;

  SessionDatasource({FlutterSecureStorage? storage, DateTime Function()? clock})
      : _storage = storage ??
            const FlutterSecureStorage(
              // First unlock, so background sync can read credentials while
              // the device is locked after a reboot.
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            ),
        _now = clock ?? DateTime.now;

  Future<String?> getAccessToken() => _read(_kAccessToken);

  Future<String?> getRefreshToken() => _read(_kRefreshToken);

  Future<String?> getFrontToken() => _read(_kFrontToken);

  Future<String?> getUserId() => _read(_kUserId);

  Future<CredentialKind> kind() async {
    if (await getRefreshToken() != null) return CredentialKind.full;
    if (await getAccessToken() != null || await getFrontToken() != null) {
      return CredentialKind.legacy;
    }
    return CredentialKind.none;
  }

  Future<bool> hasCredentials() async => await kind() != CredentialKind.none;

  Future<bool> hasRefreshToken() async => await getRefreshToken() != null;

  /// When the access token expires, from the front token's `ate` (epoch
  /// milliseconds). Null when absent or malformed.
  Future<DateTime?> accessExpiresAt() async {
    final frontToken = await getFrontToken();
    if (frontToken == null) return null;
    try {
      final decoded = utf8.decode(base64Url.decode(base64Url.normalize(frontToken)));
      final data = jsonDecode(decoded) as Map<String, dynamic>;
      final ate = data['ate'];
      if (ate is! num) return null;
      return DateTime.fromMillisecondsSinceEpoch(ate.toInt());
    } catch (_) {
      return null;
    }
  }

  /// True when the access token is missing, expired, within [leeway] of
  /// expiry, or its expiry cannot be read. Only decides whether to *try* a
  /// renewal.
  Future<bool> isAccessStale({Duration leeway = const Duration(minutes: 5)}) async {
    if (await getAccessToken() == null) return true;
    final expiresAt = await accessExpiresAt();
    if (expiresAt == null) return true;
    return !_now().add(leeway).isBefore(expiresAt);
  }

  /// Persists a session-creating response. [refreshToken] is optional so a
  /// legacy response (no refresh token) is stored as a `legacy` session; a
  /// stale refresh token from a previous session is never kept in that case.
  /// An empty [supertokensUserId] never overwrites a stored one.
  Future<void> saveSession({
    required String accessToken,
    required String frontToken,
    required String supertokensUserId,
    String? refreshToken,
  }) async {
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _storage.write(key: _kRefreshToken, value: refreshToken);
    } else {
      await _storage.delete(key: _kRefreshToken);
    }
    await _storage.write(key: _kAccessToken, value: accessToken);
    await _storage.write(key: _kFrontToken, value: frontToken);
    if (supertokensUserId.isNotEmpty) {
      await _storage.write(key: _kUserId, value: supertokensUserId);
    }
  }

  /// Stores a renewed token pair only if the stored refresh token is still
  /// [expectedRefreshToken] (compare-and-swap). Returns false,
  /// leaving storage untouched, when another renewer rotated it or the
  /// credentials were cleared in the meantime. The refresh token is written
  /// first.
  Future<bool> saveRenewedIfUnchanged({
    required String expectedRefreshToken,
    required String accessToken,
    required String refreshToken,
    required String frontToken,
  }) async {
    if (await getRefreshToken() != expectedRefreshToken) return false;
    await _storage.write(key: _kRefreshToken, value: refreshToken);
    await _storage.write(key: _kAccessToken, value: accessToken);
    await _storage.write(key: _kFrontToken, value: frontToken);
    return true;
  }

  /// Removes all four credential values.
  Future<void> clearCredentials() async {
    await _storage.delete(key: _kAccessToken);
    await _storage.delete(key: _kRefreshToken);
    await _storage.delete(key: _kFrontToken);
    await _storage.delete(key: _kUserId);
  }

  /// One-time move of the pre-secure-storage `SharedPreferences` credentials
  /// They carry no refresh token, so the result is a `legacy`
  /// session. Idempotent; safe to call from every entry point.
  Future<void> migrateLegacyIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final oldAccess = prefs.getString(_kAccessToken);
    final oldFront = prefs.getString(_kFrontToken);
    final oldUserId = prefs.getString(_kUserId);
    if (oldAccess == null && oldFront == null && oldUserId == null) return;

    if (await getAccessToken() == null && oldAccess != null && oldAccess.isNotEmpty) {
      await _storage.write(key: _kAccessToken, value: oldAccess);
      if (oldFront != null && oldFront.isNotEmpty) {
        await _storage.write(key: _kFrontToken, value: oldFront);
      }
      if (oldUserId != null && oldUserId.isNotEmpty) {
        await _storage.write(key: _kUserId, value: oldUserId);
      }
    }
    await prefs.remove(_kAccessToken);
    await prefs.remove(_kFrontToken);
    await prefs.remove(_kUserId);
  }

  Future<String?> _read(String key) async {
    // Secure storage is backed by a platform channel/keystore that can
    // genuinely fail (a corrupted keychain, an unmocked channel in a test
    // that has nothing to do with auth) — a read failure is treated the
    // same as "nothing stored" rather than crashing the caller.
    final String? value;
    try {
      value = await _storage.read(key: key);
    } catch (_) {
      return null;
    }
    return (value == null || value.isEmpty) ? null : value;
  }
}
