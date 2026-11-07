import 'package:http/http.dart' as http;

import '../auth/session_datasource.dart';
import '../auth/session_renewer.dart';
import '../logger.dart';

const _log = __SLUG_UPPER__Logger('AuthenticatedApiClient');

/// The one call path for every server datasource that needs a signed-in
/// user. Sends `Authorization: Bearer`.
///
/// NOT for sign-in, sign-up, SSO or the renewal call itself: a failed
/// renewal routed back through here would recurse.
///
/// On a 401 it asks [SessionRenewer] to renew (single-flight) and retries
/// the request exactly once with the new token. If renewal is rejected or
/// unavailable the original 401 is returned as-is; only the renewer's
/// `SessionEvents.rejected` means the session actually ended.
class AuthenticatedApiClient {
  final SessionDatasource _session;
  final SessionRenewer? _renewer;
  final http.Client _client;
  final String? _fixedToken;
  final bool _isOneShot;
  final Duration _defaultTimeout;

  AuthenticatedApiClient({
    SessionDatasource? session,
    SessionRenewer? renewer,
    http.Client? client,
    Duration timeout = const Duration(seconds: 10),
  })  : _session = session ?? SessionDatasource(),
        _renewer = renewer,
        _client = client ?? http.Client(),
        _fixedToken = null,
        _isOneShot = false,
        _defaultTimeout = timeout;

  /// A client that authenticates with a caller-supplied [accessToken] and
  /// never renews or raises session events. For sign-out calls made with the
  /// credentials captured before they were cleared. [accessToken] may be
  /// null (nothing was ever signed in) — the call then goes out with no
  /// Authorization header, same as the pre-renewal-feature behavior.
  AuthenticatedApiClient.oneShot(
    String? accessToken, {
    http.Client? client,
    Duration timeout = const Duration(seconds: 10),
  })  : _session = SessionDatasource(),
        _renewer = null,
        _client = client ?? http.Client(),
        _fixedToken = accessToken,
        _isOneShot = true,
        _defaultTimeout = timeout;

  Future<Map<String, String>> _headers({bool json = true}) async {
    final accessToken = _isOneShot ? _fixedToken : await _session.getAccessToken();
    return {
      if (json) 'Content-Type': 'application/json',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    };
  }

  /// [headers] are extra request headers merged over the standard ones. They are never logged.
  Future<http.Response> get(Uri url, {Duration? timeout, Map<String, String>? headers}) =>
      _send((h) => _client.get(url, headers: {...h, ...?headers}), timeout: timeout);

  Future<http.Response> post(Uri url, {Object? body, Duration? timeout, Map<String, String>? headers}) =>
      _send((h) => _client.post(url, headers: {...h, ...?headers}, body: body), timeout: timeout);

  Future<http.Response> put(Uri url, {Object? body, Duration? timeout, Map<String, String>? headers}) =>
      _send((h) => _client.put(url, headers: {...h, ...?headers}, body: body), timeout: timeout);

  Future<http.Response> patch(Uri url, {Object? body, Duration? timeout, Map<String, String>? headers}) =>
      _send((h) => _client.patch(url, headers: {...h, ...?headers}, body: body), timeout: timeout);

  Future<http.Response> delete(Uri url, {Duration? timeout, Map<String, String>? headers}) =>
      _send((h) => _client.delete(url, headers: {...h, ...?headers}), timeout: timeout);

  /// Authenticated multipart POST. Same single-retry-on-401
  /// behavior as [post]; omits `Content-Type` because
  /// [http.MultipartRequest] sets its own boundary-bearing one.
  Future<http.Response> postMultipart(
    Uri url, {
    required Map<String, String> fields,
    String? fileFieldName,
    List<int>? fileBytes,
    String? fileName,
    Duration? timeout,
  }) =>
      _send(
        (headers) async {
          final request = http.MultipartRequest('POST', url)
            ..headers.addAll(headers)
            ..fields.addAll(fields);
          if (fileFieldName != null && fileBytes != null) {
            request.files.add(http.MultipartFile.fromBytes(fileFieldName, fileBytes, filename: fileName));
          }
          final streamed = await _client.send(request);
          return http.Response.fromStream(streamed);
        },
        json: false,
        timeout: timeout,
      );

  Future<http.Response> _send(
    Future<http.Response> Function(Map<String, String> headers) request, {
    bool json = true,
    Duration? timeout,
  }) async {
    final limit = timeout ?? _defaultTimeout;
    final stopwatch = Stopwatch()..start();
    final headers = await _headers(json: json);
    _log.debug(
      'request sending: hasAuthToken=${headers.containsKey('Authorization')} '
      'oneShot=$_isOneShot timeout=${limit.inSeconds}s',
    );
    final http.Response response;
    try {
      response = await request(headers).timeout(limit);
    } catch (e, st) {
      _log.error(
        'request failed before a response after ${stopwatch.elapsedMilliseconds}ms '
        '(${e.runtimeType}): $e',
        e,
        st,
      );
      rethrow;
    }
    _log.debug(
      'response received: status=${response.statusCode} in ${stopwatch.elapsedMilliseconds}ms '
      'bytes=${response.bodyBytes.length}',
    );
    if (response.statusCode != 401) return response;

    if (_isOneShot) {
      _log.info('401 on a one-shot call; not renewing');
      return response;
    }

    final outcome = await (_renewer ?? SessionRenewer.shared).renew(trigger: RenewalTrigger.on401);
    switch (outcome) {
      case Renewed():
        _log.info('401 recovered via renewal; retrying the request once');
        final retry = await request(await _headers(json: json)).timeout(limit);
        _log.info('retry after renewal: status=${retry.statusCode}');
        return retry;
      case Rejected():
        _log.info('401 and the session was rejected');
        return response;
      case Unavailable():
        _log.warning('401 and renewal unavailable; session kept');
        return response;
    }
  }
}
