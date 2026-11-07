/// Result of one session renewal attempt .
/// Only [Rejected] ends a session.
sealed class RenewalOutcome {
  const RenewalOutcome();
}

/// The service issued a new token pair.
class Renewed extends RenewalOutcome {
  final String accessToken;
  final String refreshToken;
  final String frontToken;

  const Renewed({
    required this.accessToken,
    required this.refreshToken,
    required this.frontToken,
  });
}

/// The service answered HTTP 401: the refresh token is unknown, expired,
/// revoked or reuse-detected.
class Rejected extends RenewalOutcome {
  const Rejected();
}

/// Timeout, connection error, 5xx, 429, a malformed 200 or any other
/// status. The session stays valid; renewal is retried on a later trigger.
class Unavailable extends RenewalOutcome {
  final String reason;

  const Unavailable(this.reason);
}
