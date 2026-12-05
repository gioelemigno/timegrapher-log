/// Source of the current wall-clock time, injectable so tests can control it.
///
/// Durations are always computed from stored timestamps (never by counting
/// ticks), so they stay correct when the screen locks, the app goes to the
/// background or the process is killed. The wall clock is used rather than a
/// `Stopwatch` because on Android a `Stopwatch` does not advance while the
/// device is suspended.
abstract class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
