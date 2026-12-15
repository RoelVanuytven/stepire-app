import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/models/walk_clock.dart';

void main() {
  test('WalkClock telt pauzes niet mee', () {
    DateTime now = DateTime.utc(2026, 12, 15, 9);
    final WalkClock clock = WalkClock(now: () => now);

    clock.start();
    now = now.add(const Duration(seconds: 60));
    clock.pause();
    expect(clock.isPaused, isTrue);
    now = now.add(const Duration(seconds: 120));
    expect(clock.elapsed, const Duration(seconds: 60));
    clock.resume();
    now = now.add(const Duration(seconds: 30));
    clock.stop();
    now = now.add(const Duration(minutes: 5));

    expect(clock.elapsed, const Duration(seconds: 90));
    expect(clock.endedAt!.difference(clock.startedAt!).inSeconds, 210);
  });
}
