import 'package:__SLUG__/core/auth/session_datasource.dart';
import 'package:__SLUG__/core/network/authenticated_api_client.dart';
import 'package:__SLUG__/datasources/auth_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/session_test_helper.dart';

void main() {
  test('sign-out sends the access token as a Bearer header to the signout route', () async {
    resetCredentialStores();
    final session = SessionDatasource();
    await session.saveSession(
      accessToken: 'a1',
      frontToken: frontTokenExpiring(DateTime.now().add(const Duration(hours: 1))),
      supertokensUserId: 'st-1',
      refreshToken: 'r1',
    );
    late http.Request seen;
    final client = MockClient((request) async {
      seen = request;
      return http.Response('{"message":"signed out successfully"}', 200);
    });

    await AuthDatasource(
      client: AuthenticatedApiClient(session: session, client: client),
    ).signOut();

    expect(seen.method, 'POST');
    expect(seen.url.path, endsWith('/user/signout'));
    expect(seen.headers['Authorization'], 'Bearer a1');
  });
}
