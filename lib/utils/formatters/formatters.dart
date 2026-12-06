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

  /// Volume split for big numbers with a small unit: ("12.4k", "kg").
  static (String, String) volumeParts(double kg, WeightUnit unit) {
    final v = toUnit(kg, unit);
    final s = v >= 1000 ? '${_trim((v / 100).round() / 10)}k' : _trim(v.roundToDouble());
    return (s, unit.name);
  }

  /// Duration split for stat tiles: under an hour ("45", "min"), otherwise ("1:10", "h").
  static (String, String) durationParts(Duration d) {
    if (d.inMinutes < 60) return ('${d.inMinutes}', 'min');
    return ('${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')}', 'h');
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

  static const _small = {'a', 'an', 'and', 'of', 'on', 'to', 'with', 'in', 'or', 'the', 'at', 'for', 'by'};

  /// "barbell bench press (on bench)" -> "Barbell Bench Press (on Bench)".
  static String titleCase(String s) {
    final words = s.split(' ');
    return [
      for (final (i, w) in words.indexed)
        if (w.isEmpty)
          w
        else if (i > 0 && _small.contains(w.replaceAll(RegExp(r'[()]'), '')))
          w
        else if (w.startsWith('('))
          '(${w.length > 1 ? w[1].toUpperCase() + w.substring(2) : ''}'
        else
          w[0].toUpperCase() + w.substring(1),
    ].join(' ');
  }

  /// Rest length: 90 -> "1:30", 45 -> "0:45", 120 -> "2:00".
  static String rest(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  /// Muscles as a short list: "Chest, Triceps +2".
  static String shortList(List<String> items, {int max = 2}) {
    if (items.isEmpty) return '';
    if (items.length <= max) return items.join(', ');
    return '${items.take(max).join(', ')} +${items.length - max}';
  }

  /// Weight for inputs and targets: "60", "62.5", or "—" for none/bodyweight.
  static String targetWeight(double? kg, WeightUnit unit) =>
      (kg == null || kg <= 0) ? '—' : weight(kg, unit, withUnit: false);

  /// Step for weight steppers: 2.5 kg or 5 lb (in kg).
  static double weightStepKg(WeightUnit unit) => unit == WeightUnit.lb ? 5 / AppConstants.lbPerKg : 2.5;

  static String _trim(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}
