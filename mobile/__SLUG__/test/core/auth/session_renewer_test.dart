import 'dart:async';

import 'package:__SLUG__/core/auth/session_datasource.dart';
import 'package:__SLUG__/core/auth/session_events.dart';
import 'package:__SLUG__/core/auth/session_renewer.dart';
import 'package:__SLUG__/datasources/session_server_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';

import '../../helpers/session_test_helper.dart';
import '../../helpers/fake_settings.dart';

class _ScriptedServer extends SessionServerDatasource {
  final Future<RenewalOutcome> Function(String refreshToken, int call) script;
  final List<String> sentTokens = [];

  _ScriptedServer(this.script);

  @override
  Future<RenewalOutcome> refresh(String refreshToken) {
    sentTokens.add(refreshToken);
    return script(refreshToken, sentTokens.length);
  }
}

void main() {
  final now = DateTime(2026, 1, 1, 12);
  late SessionDatasource session;
  late FakeSettings cache;
  late List<String> logs;
  late void Function(LogEvent) listener;
  late List<SessionEvent> events;
  late StreamSubscription<SessionEvent> eventsSub;

  Future<void> signIn({String? refresh = 'r1', Duration expiresIn = const Duration(minutes: -1)}) => session.saveSession(
        accessToken: 'a1',
        frontToken: frontTokenExpiring(now.add(expiresIn)),
        supertokensUserId: 'st-1',
        refreshToken: refresh,
      );

  SessionRenewer renewerFor(_ScriptedServer server) => SessionRenewer(session: session, server: server, cache: cache);

  Renewed renewed(int n) => Renewed(accessToken: 'a$n', refreshToken: 'r$n', frontToken: frontTokenExpiring(now.add(const Duration(hours: 1))));

  setUp(() {
    resetCredentialStores();
    session = SessionDatasource(clock: () => now);
    cache = FakeSettings();
    logs = [];
    listener = (e) => logs.add(e.message.toString());
    Logger.addLogListener(listener);
    events = [];
    eventsSub = SessionEvents.stream.listen(events.add);
  });

  tearDown(() async {
    Logger.removeLogListener(listener);
    await eventsSub.cancel();
  });

  test('concurrent callers share one network call and one outcome', () async {
    await signIn();
    final gate = Completer<RenewalOutcome>();
    final server = _ScriptedServer((_, _) => gate.future);
    final renewer = renewerFor(server);

    final calls = [renewer.renew(), renewer.renew(), renewer.renew()];
    await Future<void>.delayed(Duration.zero);
    gate.complete(renewed(2));
    final outcomes = await Future.wait(calls);

    expect(server.sentTokens, ['r1']);
    expect(outcomes.every((o) => o is Renewed), isTrue);
    expect(await session.getRefreshToken(), 'r2');
    expect(await session.getAccessToken(), 'a2');
    expect(await session.getUserId(), 'st-1');
  });

  test('a later renewal after the first completes makes a new call', () async {
    await signIn();
    final server = _ScriptedServer((_, n) async => renewed(n + 1));
    final renewer = renewerFor(server);
    await renewer.renew();
    await renewer.renew();
    expect(server.sentTokens, ['r1', 'r2']);
  });

  test('CAS: adopts the tokens another renewer stored while the call was in flight', () async {
    await signIn();
    final server = _ScriptedServer((_, _) async {
      await session.saveRenewedIfUnchanged(
        expectedRefreshToken: 'r1',
        accessToken: 'other-a',
        refreshToken: 'other-r',
        frontToken: frontTokenExpiring(now.add(const Duration(hours: 1))),
      );
      return renewed(2);
    });

    final outcome = await renewerFor(server).renew();

    expect(outcome, isA<Renewed>());
    expect((outcome as Renewed).refreshToken, 'other-r');
    expect(await session.getRefreshToken(), 'other-r');
    expect(await session.getAccessToken(), 'other-a');
  });

  test('a rejection is re-checked: if the stored token changed, retry once with the newer one', () async {
    await signIn();
    final server = _ScriptedServer((token, n) async {
      if (n == 1) {
        await session.saveRenewedIfUnchanged(
          expectedRefreshToken: 'r1',
          accessToken: 'other-a',
          refreshToken: 'other-r',
          frontToken: frontTokenExpiring(now.add(const Duration(hours: 1))),
        );
        return const Rejected();
      }
      return renewed(3);
    });

    final outcome = await renewerFor(server).renew();

    expect(server.sentTokens, ['r1', 'other-r']);
    expect(outcome, isA<Renewed>());
    expect(await session.getRefreshToken(), 'r3');
    expect(await cache.get(sessionEndedKey), isNull);
  });

  test('a rejection with an unchanged token ends the session: credentials cleared, marker set, event emitted', () async {
    await signIn();
    await cache.set('auth.user_id', 'user-1');
    final server = _ScriptedServer((_, _) async => const Rejected());

    final outcome = await renewerFor(server).renew();
    await Future<void>.delayed(Duration.zero);

    expect(outcome, isA<Rejected>());
    expect(await session.hasCredentials(), isFalse);
    expect(await cache.get(sessionEndedKey), '1');
    expect(await cache.get('auth.user_id'), 'user-1', reason: 'cached identity is kept');
    expect(events, [SessionEvent.rejected]);
  });

  test('unavailable leaves credentials untouched and sets no marker', () async {
    await signIn();
    final server = _ScriptedServer((_, _) async => const Unavailable('timeout'));

    final outcome = await renewerFor(server).renew();

    expect(outcome, isA<Unavailable>());
    expect(await session.getRefreshToken(), 'r1');
    expect(await session.getAccessToken(), 'a1');
    expect(await cache.get(sessionEndedKey), isNull);
    expect(events, isEmpty);
  });

  test('a renewal in flight when the user signs out never restores credentials', () async {
    await signIn();
    final gate = Completer<RenewalOutcome>();
    final server = _ScriptedServer((_, _) => gate.future);
    final pending = renewerFor(server).renew();
    await Future<void>.delayed(Duration.zero);

    await session.clearCredentials(); // user signs out
    gate.complete(renewed(2));
    final outcome = await pending;

    expect(outcome, isA<Unavailable>());
    expect(await session.hasCredentials(), isFalse);
    expect(await cache.get(sessionEndedKey), isNull);
    expect(events, isEmpty);
  });

  test('a rejection after the user signed out neither sets the marker nor emits', () async {
    await signIn();
    final gate = Completer<RenewalOutcome>();
    final server = _ScriptedServer((_, _) => gate.future);
    final pending = renewerFor(server).renew();
    await Future<void>.delayed(Duration.zero);

    await session.clearCredentials();
    gate.complete(const Rejected());
    await pending;

    expect(await cache.get(sessionEndedKey), isNull);
    expect(events, isEmpty);
  });

  test('a lost renewal response is retried with the old token; if then rejected the session ends without looping', () async {
    await signIn();
    final server = _ScriptedServer((_, n) async => n == 1 ? const Unavailable('timeout') : const Rejected());
    final renewer = renewerFor(server);

    expect(await renewer.renew(), isA<Unavailable>());
    expect(await session.getRefreshToken(), 'r1');
    expect(await renewer.renew(), isA<Rejected>());

    expect(server.sentTokens, ['r1', 'r1']);
    expect(await session.hasCredentials(), isFalse);
    expect(await cache.get(sessionEndedKey), '1');
  });

  group('ensureFresh', () {
    test('returns null and makes no call when the access token is fresh or there are no credentials', () async {
      final server = _ScriptedServer((_, _) async => renewed(2));
      final renewer = renewerFor(server);
      expect(await renewer.ensureFresh(), isNull);

      await signIn(expiresIn: const Duration(hours: 1));
      expect(await renewer.ensureFresh(), isNull);
      expect(server.sentTokens, isEmpty);
    });

    test('renews when the token is expired or within the leeway', () async {
      await signIn(expiresIn: const Duration(minutes: 3));
      final server = _ScriptedServer((_, n) async => renewed(n + 1));
      expect(await renewerFor(server).ensureFresh(), isA<Renewed>());
      expect(server.sentTokens, ['r1']);
    });

    test('legacy session with a fresh access token is left alone', () async {
      await signIn(refresh: null, expiresIn: const Duration(minutes: 3));
      final server = _ScriptedServer((_, _) async => renewed(2));
      expect(await renewerFor(server).ensureFresh(), isNull);
      expect(await session.hasCredentials(), isTrue);
      expect(server.sentTokens, isEmpty);
    });

    test('legacy session past expiry is ended like a rejection, with no network call', () async {
      await signIn(refresh: null, expiresIn: const Duration(minutes: -1));
      final server = _ScriptedServer((_, _) async => renewed(2));

      final outcome = await renewerFor(server).ensureFresh();

      expect(outcome, isA<Rejected>());
      expect(server.sentTokens, isEmpty);
      expect(await session.hasCredentials(), isFalse);
      expect(await cache.get(sessionEndedKey), '1');
    });
  });

  test('log output never contains a token value', () async {
    await signIn();
    await renewerFor(_ScriptedServer((_, _) async => renewed(2))).renew();
    await renewerFor(_ScriptedServer((_, _) async => const Rejected())).renew();

    expect(logs, isNotEmpty);
    for (final line in logs) {
      for (final secret in ['r1', 'r2', 'a1', 'a2', frontTokenExpiring(now.add(const Duration(hours: 1)))]) {
        expect(line.contains(secret), isFalse, reason: 'log line leaked "$secret": $line');
      }
    }
  });
}
