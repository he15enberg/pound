import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pound/common/widgets/button/p_button.dart';
import 'package:pound/common/widgets/p_stat_tile.dart';
import 'package:pound/common/widgets/p_week_strip.dart';
import 'package:pound/core/theme/p_tokens.dart';
import 'package:pound/utils/theme/theme.dart';

void main() {
  for (final (name, theme) in [('light', AppTheme.lightTheme), ('dark', AppTheme.darkTheme)]) {
    group('$name theme', () {
      test('carries the Pound tokens', () {
        expect(theme.extension<PColors>(), isNotNull);
        expect(theme.scaffoldBackgroundColor, theme.extension<PColors>()!.bg);
      });

      test('main action is the inverse colour, not a brand colour', () {
        final p = theme.extension<PColors>()!;
        expect(theme.colorScheme.primary, p.inverse);
        expect(p.inverse, p.text);
        expect(p.onInverse, p.bg);
      });

      test('text has strong contrast on the background', () {
        final p = theme.extension<PColors>()!;
        expect(_contrast(p.text, p.bg), greaterThan(15));
        expect(_contrast(p.textMuted, p.bg), greaterThan(4.5)); // WCAG AA body text
        expect(_contrast(p.onInverse, p.inverse), greaterThan(15));
      });

      testWidgets('shared widgets build', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Column(
                children: [
                  const PWeekStrip(
                    days: [
                      PDayState.done,
                      PDayState.rest,
                      PDayState.done,
                      PDayState.missed,
                      PDayState.rest,
                      PDayState.planned,
                      PDayState.planned,
                    ],
                    today: 6,
                  ),
                  const PStatTile(label: 'Streak', value: '3', unit: 'wks', highlight: true),
                  PButton(label: 'Start workout', onPressed: () {}),
                ],
              ),
            ),
          ),
        );
        expect(find.text('Start workout'), findsOneWidget);
        expect(find.text('STREAK'), findsOneWidget);
      });
    });
  }

  test('tokens lerp between themes', () {
    final mid = PColors.dark.lerp(PColors.light, 0.5);
    expect(mid.bg, isNot(PColors.dark.bg));
  });
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}
