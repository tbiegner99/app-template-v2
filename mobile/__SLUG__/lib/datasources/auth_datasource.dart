import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/di/service_locator.dart';
import '../core/network/authenticated_api_client.dart';

/// Header mode: SuperTokens returns the access, refresh and front tokens in
/// response headers (st-access-token, st-refresh-token, front-token) instead
/// of cookies, and expects `Authorization: Bearer` on later calls. The mobile
/// app needs the refresh token to renew a session, which cookie mode hides.
const _headerMode = {'Content-Type': 'application/json', 'st-auth-mode': 'header'};

class AuthDatasource {
  final String _baseUrl = ServiceLocator.backendUrl;
  final AuthenticatedApiClient? _client;

  AuthDatasource({AuthenticatedApiClient? client}) : _client = client;

  /// Signs in with email/password. Returns user body and session tokens.
  Future<SignInResult> signIn(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/__SLUG__/user/signin'),
      headers: _headerMode,
      body: jsonEncode({'email': email, 'password': password}),
    ).timeout(const Duration(seconds: 10));
    if (response.statusCode == 401) throw WrongCredentialsException();
    if (response.statusCode != 200) {
      throw Exception('sign in failed: ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return _signInResult(response, body);
  }

  /// Reads the token headers of a session-creating response. A missing
  /// refresh token yields a `legacy` session that cannot be renewed.
  SignInResult _signInResult(http.Response response, Map<String, dynamic> user) {
    final refreshToken = response.headers['st-refresh-token'];
    return SignInResult(
      user: user,
      frontToken: response.headers['front-token'],
      accessToken: response.headers['st-access-token'],
      refreshToken: (refreshToken == null || refreshToken.isEmpty) ? null : refreshToken,
    );
  }

  /// Signs out: asks the backend to revoke the session. Goes through
  /// [AuthenticatedApiClient], so an expired access token is renewed first and
  /// the revoke still lands. Call before clearing local credentials.
  Future<void> signOut() async {
    await (_client ?? AuthenticatedApiClient()).post(
      Uri.parse('$_baseUrl/api/__SLUG__/user/signout'),
    );
  }
}

class SignInResult {
  final Map<String, dynamic> user;
  final String? frontToken;
  final String? accessToken;
  final String? refreshToken;

  const SignInResult({
    required this.user,
    required this.frontToken,
    required this.accessToken,
    this.refreshToken,
  });
}

class WrongCredentialsException implements Exception {
  @override
  String toString() => 'wrong credentials';
}
