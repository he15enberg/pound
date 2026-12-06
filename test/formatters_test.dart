import 'package:flutter_test/flutter_test.dart';
import 'package:pound/app.dart';
import 'package:pound/data/models/weight_unit.dart';
import 'package:pound/data/services/settings_service.dart';
import 'package:pound/utils/formatters/formatters.dart';
import 'package:pound/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';

void main() {
  group('Formatters', () {
    test('weight in kg and lb', () {
      expect(Formatters.weight(60, WeightUnit.kg), '60 kg');
      expect(Formatters.weight(62.5, WeightUnit.kg), '62.5 kg');
      expect(Formatters.weight(100, WeightUnit.lb), '220.5 lb');
    });

    test('unit round trip', () {
      final kg = Formatters.toKg(Formatters.toUnit(80, WeightUnit.lb), WeightUnit.lb);
      expect(kg, closeTo(80, 1e-9));
    });

    test('clock and duration', () {
      expect(Formatters.clock(95), '1:35');
      expect(Formatters.clock(3725), '1:02:05');
      expect(Formatters.duration(const Duration(minutes: 45)), '45 min');
      expect(Formatters.duration(const Duration(minutes: 70)), '1 h 10 min');
    });

    test('relative day', () {
      final now = DateTime(2026, 12, 6, 18);
      expect(Formatters.relativeDay(DateTime(2026, 12, 6, 7), now: now), 'Today');
      expect(Formatters.relativeDay(DateTime(2026, 12, 5), now: now), 'Yesterday');
      expect(Formatters.relativeDay(DateTime(2026, 3, 12), now: now), '12 Mar');
    });

    test('title case', () {
      expect(Formatters.titleCase('barbell bench press'), 'Barbell Bench Press');
      expect(Formatters.titleCase('cable incline fly (on stability ball)'), 'Cable Incline Fly (on Stability Ball)');
      expect(Formatters.titleCase('push-up to side plank'), 'Push-up to Side Plank');
    });

    test('rest, short list, target weight', () {
      expect(Formatters.rest(90), '1:30');
      expect(Formatters.rest(45), '0:45');
      expect(Formatters.shortList(['Chest', 'Triceps', 'Shoulders']), 'Chest, Triceps +1');
      expect(Formatters.targetWeight(null, WeightUnit.kg), '—');
      expect(Formatters.targetWeight(62.5, WeightUnit.kg), '62.5');
    });

    test('weekday names', () {
      expect(Formatters.weekdayShort(DateTime.monday), 'Mon');
      expect(Formatters.weekdayLong(DateTime.sunday), 'Sunday');
    });
  });

  test('start of week is Monday', () {
    final sat = DateTime(2026, 12, 5, 15);
    expect(HelperFunctions.startOfWeek(sat), DateTime(2026, 11, 30));
  });

  test('ISO week number', () {
    expect(HelperFunctions.isoWeek(DateTime(2026, 12, 6)), 49);
    expect(HelperFunctions.isoWeek(DateTime(2026, 1, 1)), 1);
    expect(HelperFunctions.isoWeek(DateTime(2027, 1, 1)), 53);
  });

  test('theme mode mapping', () {
    expect(App.themeModeOf('dark'), ThemeMode.dark);
    expect(App.themeModeOf('light'), ThemeMode.light);
    expect(App.themeModeOf('system'), ThemeMode.system);
  });

  test('settings copyWith keeps and clears values', () {
    const s = AppSettings(userName: 'A', weightUnit: WeightUnit.lb);
    expect(s.copyWith(themeMode: 'dark').userName, 'A');
    expect(s.copyWith(userName: null).userName, isNull);
    expect(s.copyWith().weightUnit, WeightUnit.lb);
  });
}
