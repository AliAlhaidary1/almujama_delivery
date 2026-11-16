import 'package:flutter_test/flutter_test.dart';
import 'package:sareemart_delivery/core/poll_backoff.dart';

void main() {
  group('PollBackoff', () {
    test('nominal 20s cadence while healthy', () {
      final b = PollBackoff();
      expect(b.currentInterval, const Duration(seconds: 20));
    });

    test('stretches geometrically once failures pass the threshold', () {
      final b = PollBackoff();
      for (var i = 0; i < 3; i++) {
        b.recordFailure();
      }
      // threshold reached: 20 * 2^1 = 40s
      expect(b.currentInterval, const Duration(seconds: 40));
      b.recordFailure(); // 4 failures: 20 * 2^2 = 80s
      expect(b.currentInterval, const Duration(seconds: 80));
      b.recordFailure(); // 5 failures: clamped to max (120s)
      expect(b.currentInterval, const Duration(seconds: 120));
      b.recordFailure(); // still clamped
      expect(b.currentInterval, const Duration(seconds: 120));
    });

    test('a single success resets the stretch', () {
      final b = PollBackoff();
      for (var i = 0; i < 6; i++) {
        b.recordFailure();
      }
      expect(b.currentInterval > const Duration(seconds: 20), isTrue);
      b.recordSuccess();
      expect(b.currentInterval, const Duration(seconds: 20));
      expect(b.consecutiveFailures, 0);
    });

    test('failures below the threshold keep the base cadence', () {
      final b = PollBackoff();
      b.recordFailure();
      b.recordFailure();
      expect(b.currentInterval, const Duration(seconds: 20));
    });

    test('reset clears the stretch after logout', () {
      final b = PollBackoff();
      for (var i = 0; i < 5; i++) {
        b.recordFailure();
      }
      b.reset();
      expect(b.currentInterval, const Duration(seconds: 20));
    });
  });
}
