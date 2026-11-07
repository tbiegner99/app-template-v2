import 'dart:async';

import '../../datasources/app_settings_datasource.dart';
import '../../datasources/session_server_datasource.dart';
import '../logger.dart';
import 'renewal_outcome.dart';
import 'session_datasource.dart';
import 'session_events.dart';

export 'renewal_outcome.dart';

const _log = __SLUG_UPPER__Logger('SessionRenewer');

/// Persisted marker set when a session ended without the user asking
/// (a rejected renewal, or a legacy session past expiry). Cleared by a
/// successful sign-in.
const sessionEndedKey = 'auth.session_ended';

/// Why a renewal is being attempted. There is deliberately no timer trigger.
enum RenewalTrigger { startOrResume, on401, background }

/// Owns session renewal.
///
/// - Single-flight per isolate: concurrent callers share one network call.
/// - Compare-and-swap on the stored refresh token guards across isolates.
/// - Only a `Rejected` outcome ends the session; everything else keeps it.
class SessionRenewer {
  final SessionDatasource _session;
  final SessionServerDatasource _server;
  final AppSettingsDatasource _cache;

  Future<RenewalOutcome>? _inFlight;

  SessionRenewer({
    required SessionDatasource session,
    required SessionServerDatasource server,
    required AppSettingsDatasource cache,
  })  : _session = session,
        _server = server,
        _cache = cache;

  static SessionRenewer? _shared;

  /// Sets the instance returned by [shared]. Each isolate (the app and every
  /// background entry point) configures its own, with its own database.
  static void configure({
    required AppSettingsDatasource cache,
    SessionDatasource? session,
    SessionServerDatasource? server,
  }) {
    _shared = SessionRenewer(
      session: session ?? SessionDatasource(),
      server: server ?? SessionServerDatasource(),
      cache: cache,
    );
  }

  static SessionRenewer get shared {
    final renewer = _shared;
    if (renewer == null) {
      throw StateError('SessionRenewer.configure must run before SessionRenewer.shared is used');
    }
    return renewer;
  }

  /// Renews the session once, sharing the attempt with any concurrent caller.
  Future<RenewalOutcome> renew({RenewalTrigger trigger = RenewalTrigger.on401}) {
    final inFlight = _inFlight;
    if (inFlight != null) return inFlight;
    final attempt = _renew(trigger).whenComplete(() => _inFlight = null);
    _inFlight = attempt;
    return attempt;
  }

  /// Renews only if the access token is expired or within [leeway] of
  /// expiry. Returns null when no renewal was needed (or possible).
  ///
  /// A `legacy` session has no refresh token, so once its access token has
  /// expired it is ended exactly like a rejected renewal.
  Future<RenewalOutcome?> ensureFresh({
    Duration leeway = const Duration(minutes: 5),
    RenewalTrigger trigger = RenewalTrigger.startOrResume,
  }) async {
    switch (await _session.kind()) {
      case CredentialKind.none:
        return null;
      case CredentialKind.legacy:
        final known = await _session.accessExpiresAt() != null;
        if (known && await _session.isAccessStale(leeway: Duration.zero)) {
          return renew(trigger: trigger);
        }
        return null;
      case CredentialKind.full:
        if (!await _session.isAccessStale(leeway: leeway)) return null;
        return renew(trigger: trigger);
    }
  }

  Future<RenewalOutcome> _renew(RenewalTrigger trigger) async {
    var retriedAfterRotation = false;
    while (true) {
      final sent = await _session.getRefreshToken();
      if (sent == null) {
        if (await _session.kind() == CredentialKind.legacy) {
          _log.info('legacy session cannot be renewed (trigger=${trigger.name})');
          await _end();
          return const Rejected();
        }
        return const Unavailable('no credentials');
      }

      final outcome = await _server.refresh(sent);
      switch (outcome) {
        case Renewed():
          final stored = await _session.saveRenewedIfUnchanged(
            expectedRefreshToken: sent,
            accessToken: outcome.accessToken,
            refreshToken: outcome.refreshToken,
            frontToken: outcome.frontToken,
          );
          if (stored) {
            _log.info('session renewed (trigger=${trigger.name})');
            return outcome;
          }
          final current = await _session.getRefreshToken();
          final access = await _session.getAccessToken();
          final front = await _session.getFrontToken();
          if (current == null || access == null || front == null) {
            // Signed out or ended while the call was in flight: the result
            // must not bring the credentials back.
            _log.info('discarded a renewal result; credentials were cleared meanwhile');
            return const Unavailable('credentials cleared during renewal');
          }
          _log.info('another renewer rotated the session first; adopting its result');
          return Renewed(accessToken: access, refreshToken: current, frontToken: front);
        case Unavailable():
          return outcome;
        case Rejected():
          final current = await _session.getRefreshToken();
          if (current == null) return outcome; // already signed out or ended
          if (current != sent && !retriedAfterRotation) {
            retriedAfterRotation = true;
            _log.info('renewal rejected, but the stored token changed; retrying once');
            continue;
          }
          if (current != sent) return const Unavailable('credentials changed during renewal');
          await _end();
          return outcome;
      }
    }
  }

  /// Forced sign-out: drop the credentials, leave the marker for other
  /// isolates and the next launch, and tell any listener in this isolate.
  /// The cached identity and local databases are untouched.
  Future<void> _end() async {
    await _session.clearCredentials();
    await _cache.set(sessionEndedKey, '1');
    SessionEvents.emitRejected();
    _log.info('session ended; credentials cleared, local data kept');
  }
}
