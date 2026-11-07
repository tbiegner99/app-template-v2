import 'package:__SLUG__/core/auth/session_datasource.dart';
import 'package:__SLUG__/core/auth/session_events.dart';
import 'package:__SLUG__/core/auth/session_renewer.dart';
import 'package:__SLUG__/core/network/authenticated_api_client.dart';
import 'package:__SLUG__/datasources/session_server_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/session_test_helper.dart';
import '../../helpers/fake_settings.dart';

class _FakeServer extends SessionServerDatasource {
  final RenewalOutcome outcome;
  int calls = 0;
  _FakeServer(this.outcome);

  @override
  Future<RenewalOutcome> refresh(String refreshToken) async {
    calls++;
    return outcome;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final farFuture = DateTime.now().add(const Duration(days: 1));
  late SessionDatasource session;
  late FakeSettings cache;
  late List<SessionEvent> events;

  setUp(() async {
    resetCredentialStores();
    session = SessionDatasource();
    cache = FakeSettings();
    await session.saveSession(
      accessToken: 'stale',
      frontToken: frontTokenExpiring(farFuture),
      supertokensUserId: 'u1',
      refreshToken: 'r1',
    );
    events = [];
    final sub = SessionEvents.stream.listen(events.add);
    addTearDown(sub.cancel);
  });

  AuthenticatedApiClient clientFor(_FakeServer server, MockClientHandler handler) => AuthenticatedApiClient(
        session: session,
        renewer: SessionRenewer(session: session, server: server, cache: cache),
        client: MockClient(handler),
      );

  RenewalOutcome renewedOutcome() => Renewed(accessToken: 'fresh', refreshToken: 'r2', frontToken: frontTokenExpiring(farFuture));

  test('sends the access token as a Bearer header, never a cookie', () async {
    late http.BaseRequest seen;
    final client = clientFor(_FakeServer(const Rejected()), (req) async {
      seen = req;
      return http.Response('ok', 200);
    });

    await client.get(Uri.parse('https://example.test/thing'));

    expect(seen.headers['Authorization'], 'Bearer stale');
    expect(seen.headers.containsKey('Cookie'), isFalse);
  });

  test('a 401 renews once, then retries the request once with the new token', () async {
    final seenAuth = <String?>[];
    final server = _FakeServer(renewedOutcome());
    final client = clientFor(server, (req) async {
      seenAuth.add(req.headers['Authorization']);
      return seenAuth.length == 1 ? http.Response('', 401) : http.Response('ok', 200);
    });

    final response = await client.get(Uri.parse('https://example.test/thing'));

    expect(response.statusCode, 200);
    expect(server.calls, 1);
    expect(seenAuth, ['Bearer stale', 'Bearer fresh']);
    expect(await session.getRefreshToken(), 'r2');
  });

  test('rejected renewal returns the original 401 and emits the session event', () async {
    var apiCalls = 0;
    final client = clientFor(_FakeServer(const Rejected()), (req) async {
      apiCalls++;
      return http.Response('', 401);
    });

    final response = await client.get(Uri.parse('https://example.test/thing'));
    await Future<void>.delayed(Duration.zero);

    expect(response.statusCode, 401);
    expect(apiCalls, 1);
    expect(events, [SessionEvent.rejected]);
    expect(await session.hasCredentials(), isFalse);
  });

  test('unavailable renewal returns the original 401 and keeps the session, with no event', () async {
    var apiCalls = 0;
    final client = clientFor(_FakeServer(const Unavailable('timeout')), (req) async {
      apiCalls++;
      return http.Response('', 401);
    });

    final response = await client.get(Uri.parse('https://example.test/thing'));

    expect(response.statusCode, 401);
    expect(apiCalls, 1);
    expect(events, isEmpty);
    expect(await session.getAccessToken(), 'stale');
    expect(await session.getRefreshToken(), 'r1');
  });

  test('a second 401 after a successful renewal is returned, not retried again', () async {
    var apiCalls = 0;
    final server = _FakeServer(renewedOutcome());
    final client = clientFor(server, (req) async {
      apiCalls++;
      return http.Response('', 401);
    });

    final response = await client.get(Uri.parse('https://example.test/thing'));

    expect(response.statusCode, 401);
    expect(apiCalls, 2);
    expect(server.calls, 1);
  });

  test('a non-401 response is returned as-is with no renewal', () async {
    final server = _FakeServer(renewedOutcome());
    final client = clientFor(server, (req) async => http.Response('server error', 500));

    final response = await client.get(Uri.parse('https://example.test/thing'));

    expect(response.statusCode, 500);
    expect(server.calls, 0);
  });

  test('oneShot authenticates with the supplied token and never renews or raises events', () async {
    late http.BaseRequest seen;
    final mock = MockClient((req) async {
      seen = req;
      return http.Response('', 401);
    });
    final client = AuthenticatedApiClient.oneShot('captured', client: mock);

    final response = await client.post(Uri.parse('https://example.test/signout'));
    await Future<void>.delayed(Duration.zero);

    expect(seen.headers['Authorization'], 'Bearer captured');
    expect(response.statusCode, 401);
    expect(events, isEmpty);
    expect(await session.getRefreshToken(), 'r1');
  });

  test('a per-call timeout is honoured', () async {
    final client = clientFor(_FakeServer(const Rejected()), (req) async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return http.Response('late', 200);
    });

    expect(
      () => client.get(Uri.parse('https://example.test/slow'), timeout: const Duration(milliseconds: 20)),
      throwsA(isA<Exception>()),
    );
  });

  test('multipart retries with a rebuilt request after renewal', () async {
    final seenAuth = <String?>[];
    final client = clientFor(_FakeServer(renewedOutcome()), (req) async {
      seenAuth.add(req.headers['Authorization']);
      return seenAuth.length == 1 ? http.Response('', 401) : http.Response('ok', 200);
    });

    final response = await client.postMultipart(
      Uri.parse('https://example.test/upload'),
      fields: {'a': 'b'},
      fileFieldName: 'f',
      fileBytes: [1, 2, 3],
      fileName: 'x.bin',
    );

    expect(response.statusCode, 200);
    expect(seenAuth, ['Bearer stale', 'Bearer fresh']);
  });
}
