/// Adaptive backoff for the assignment poll timer.
///
/// The courier poll runs network work in a hot loop; when the backend is
/// unreachable (lab without Passport clients, dead VPN, captive portal) a
/// fixed cadence just hammers a dying endpoint and drains battery for zero
/// signal. `PollBackoff` keeps the normal cadence while requests succeed and
/// stretches the delay geometrically once they start failing, resetting on the
/// first success. Pure and side-effect free so it can be unit-tested.
class PollBackoff {
  PollBackoff({
    this.base = const Duration(seconds: 20),
    this.max = const Duration(seconds: 120),
    this.failureThreshold = 3,
  });

  /// Nominal delay between polls while the backend is healthy.
  final Duration base;

  /// Upper bound on the stretched delay.
  final Duration max;

  /// Consecutive failures required before stretching starts.
  final int failureThreshold;

  int consecutiveFailures = 0;

  /// Delay to use for the next poll.
  Duration get currentInterval {
    if (consecutiveFailures < failureThreshold) return base;
    // Stretch: base * 2^(failures - threshold + 1), clamped to [base, max].
    final stretch = consecutiveFailures - failureThreshold + 1;
    var millis = base.inMilliseconds << stretch;
    if (millis > max.inMilliseconds) millis = max.inMilliseconds;
    if (millis < base.inMilliseconds) millis = base.inMilliseconds;
    return Duration(milliseconds: millis);
  }

  void recordSuccess() => consecutiveFailures = 0;

  void recordFailure() {
    consecutiveFailures += 1;
  }

  void reset() => consecutiveFailures = 0;
}
