import '../../core/muscles.dart';
import '../../utils/constants/constants.dart';

/// A routine as shown in lists: counts, the muscles it trains and a time estimate.
class RoutineSummary {
  const RoutineSummary({
    required this.id,
    required this.name,
    required this.exerciseCount,
    required this.setCount,
    required this.muscles,
    required this.estimatedMinutes,
    this.exerciseNames = const [],
  });

  final String id;
  final String name;
  final int exerciseCount;
  final int setCount;

  /// Target muscles, most trained first.
  final List<MuscleId> muscles;
  final int estimatedMinutes;

  /// Exercise names in order (raw, lower case).
  final List<String> exerciseNames;

  /// "5 exercises · ~50 min".
  String get subtitle => '$exerciseCount exercise${exerciseCount == 1 ? '' : 's'} · ~$estimatedMinutes min';
}

/// Shared maths for routines.
abstract final class RoutineMath {
  /// Seconds of work per set (average).
  static const workSecondsPerSet = 40;

  /// Setup / walking between exercises.
  static const changeoverSeconds = 60;

  /// Rough workout length: work + rest between sets + changeovers. Rounded to 5 min, at least 5.
  static int estimateMinutes(Iterable<({int sets, int restSeconds})> items) {
    var seconds = 0;
    for (final it in items) {
      if (it.sets <= 0) continue;
      seconds += it.sets * workSecondsPerSet + (it.sets - 1) * it.restSeconds + changeoverSeconds;
    }
    if (seconds == 0) return 0;
    final minutes = (seconds / 60 / 5).round() * 5;
    return minutes < 5 ? 5 : minutes;
  }

  static const defaultSets = 3;
  static const defaultReps = 10;
  static const defaultRest = AppConstants.defaultRestSeconds;
}
