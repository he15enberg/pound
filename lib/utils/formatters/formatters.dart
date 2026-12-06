import 'package:intl/intl.dart';

import '../../data/models/weight_unit.dart';
import '../constants/constants.dart';

class Formatters {
  Formatters._();

  static const weekdaysShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const weekdaysLong = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  /// 1 (Mon) … 7 (Sun) -> "Mon".
  static String weekdayShort(int weekday) => weekdaysShort[weekday - 1];

  /// 1 (Mon) … 7 (Sun) -> "Monday".
  static String weekdayLong(int weekday) => weekdaysLong[weekday - 1];

  /// kg (storage) -> value in [unit].
  static double toUnit(double kg, WeightUnit unit) => unit == WeightUnit.lb ? kg * AppConstants.lbPerKg : kg;

  /// Value in [unit] -> kg (storage).
  static double toKg(double value, WeightUnit unit) => unit == WeightUnit.lb ? value / AppConstants.lbPerKg : value;

  /// 62.5 kg -> "62.5 kg"; whole numbers drop the decimal. Rounded to 0.5 for lb.
  static String weight(double kg, WeightUnit unit, {bool withUnit = true}) {
    var v = toUnit(kg, unit);
    if (unit == WeightUnit.lb) v = (v * 2).round() / 2;
    final s = _trim(v);
    return withUnit ? '$s ${unit.name}' : s;
  }

  /// Total volume (kg·reps) -> "12.4k kg".
  static String volume(double kg, WeightUnit unit) {
    final v = toUnit(kg, unit);
    final s = v >= 1000 ? '${_trim((v / 100).round() / 10)}k' : _trim(v.roundToDouble());
    return '$s ${unit.name}';
  }

  /// 95 s -> "1:35"; 3725 s -> "1:02:05".
  static String clock(int seconds) {
    final h = seconds ~/ 3600, m = (seconds % 3600) ~/ 60, s = seconds % 60;
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
  }

  /// Workout length -> "45 min" / "1 h 10 min".
  static String duration(Duration d) {
    final h = d.inHours, m = d.inMinutes % 60;
    if (h == 0) return '$m min';
    return m == 0 ? '$h h' : '$h h $m min';
  }

  /// "Today", "Yesterday", or "12 Mar".
  static String relativeDay(DateTime date, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final d = DateTime(date.year, date.month, date.day);
    final diff = DateTime(n.year, n.month, n.day).difference(d).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat(d.year == n.year ? 'd MMM' : 'd MMM yyyy').format(d);
  }

  /// "Mon, 12 Mar".
  static String dayMonth(DateTime d) => DateFormat('EEE, d MMM').format(d);

  static String _trim(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}
