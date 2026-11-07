import 'dart:async';

import 'package:http/http.dart' as http;

import '../core/auth/renewal_outcome.dart';
import '../core/di/service_locator.dart';
import '../core/logger.dart';

const _log = __SLUG_UPPER__Logger('SessionServerDatasource');

/// The renewal call only. Deliberately does not go through
/// `AuthenticatedApiClient`, which would recurse on a failed renewal.
class SessionServerDatasource {
  final String _baseUrl;
  final http.Client _client;
  static const _timeout = Duration(seconds: 10);

  SessionServerDatasource({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ServiceLocator.backendUrl;

  /// Exchanges [refreshToken] for a new token pair and classifies the
  /// result. Never throws.
  Future<RenewalOutcome> refresh(String refreshToken) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$_baseUrl/api/__SLUG__/auth/v0/session/refresh'),
            headers: {
              'Authorization': 'Bearer $refreshToken',
              'st-auth-mode': 'header',
            },
          )
          .timeout(_timeout);
    } on TimeoutException {
      _log.warning('renewal timed out');
      return const Unavailable('timeout');
    } catch (e) {
      _log.warning('renewal failed to reach the service: ${e.runtimeType}');
      return Unavailable('error: ${e.runtimeType}');
    }

    if (response.statusCode == 401) {
      _log.info('renewal rejected by the service (401)');
      return const Rejected();
    }
    if (response.statusCode != 200) {
      _log.warning('renewal unavailable: status=${response.statusCode}');
      return Unavailable('status ${response.statusCode}');
    }

    final accessToken = response.headers['st-access-token'];
    final newRefreshToken = response.headers['st-refresh-token'];
    final frontToken = response.headers['front-token'];
    if (accessToken == null || accessToken.isEmpty || newRefreshToken == null || newRefreshToken.isEmpty || frontToken == null || frontToken.isEmpty) {
      _log.warning('renewal returned 200 without all three token headers');
      return const Unavailable('incomplete response');
    }
    return Renewed(accessToken: accessToken, refreshToken: newRefreshToken, frontToken: frontToken);
  }
}
