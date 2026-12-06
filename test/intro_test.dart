import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pound/features/intro/models/intro_timeline.dart';
import 'package:pound/features/intro/widgets/intro_gate.dart';
import 'package:pound/utils/theme/theme.dart';

void main() {
  group('timeline matches the kit', () {
    test('plate slams from 9x, invisible, to rest at 470 ms', () {
      expect(IntroTimeline.plate(0), (9.0, 0.0));
      final (s, o) = IntroTimeline.plate(470);
      expect(s, closeTo(1, 1e-9));
      expect(o, 1);
      // undershoot then overshoot
      expect(IntroTimeline.plate(0.62 * 470).$1, closeTo(.86, 1e-6));
      expect(IntroTimeline.plate(0.82 * 470).$1, closeTo(1.04, 1e-6));
    });

    test('rings and dot settle at 1 before the blast', () {
      expect(IntroTimeline.innerRing(800).$1, closeTo(1, 1e-9));
      expect(IntroTimeline.outerRing(850).$1, closeTo(1, 1e-9));
      expect(IntroTimeline.dot(850), closeTo(1, 1e-9));
      expect(IntroTimeline.dot(469), 0);
      expect(IntroTimeline.innerRing(300).$2, 0);
    });

    test('ripples only between 290 and 890 ms', () {
      expect(IntroTimeline.ripples(200), isEmpty);
      expect(IntroTimeline.ripples(400), hasLength(2));
      expect(IntroTimeline.ripples(900), isEmpty);
    });

    test('reveal runs 900 → 1460 ms and the overlay ends at 1520', () {
      expect(IntroTimeline.reveal(899), 0);
      expect(IntroTimeline.reveal(1460), 1);
      expect(IntroTimeline.done(1519), isFalse);
      expect(IntroTimeline.done(1520), isTrue);
    });

    test('no shake or flash at rest', () {
      expect(IntroTimeline.shake(0), Offset.zero);
      expect(IntroTimeline.shake(700), Offset.zero);
      expect(IntroTimeline.flash(700), 0);
      expect(IntroTimeline.flash(390), greaterThan(0));
    });

    test('keys interpolates between stops', () {
      expect(IntroTimeline.keys(.3, [(0, 0), (.6, 1.45), (1, 1)]), closeTo(.725, 1e-9));
      expect(IntroTimeline.keys(.8, [(0, 0), (.6, 1.45), (1, 1)]), closeTo(1.225, 1e-9));
    });
  });

  group('IntroGate', () {
    Widget app({bool reduce = false, Future<void>? ready}) => MaterialApp(
      theme: AppTheme.darkTheme,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce, size: const Size(400, 800)),
        child: IntroGate(ready: ready, child: const Text('home')),
      ),
    );

    setUp(IntroGate.reset);

    testWidgets('plays once, then shows only the app', (tester) async {
      await tester.pumpWidget(app());
      expect(find.text('pound'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2300)); // 1620 ms × 1.35
      await tester.pump();
      expect(find.text('pound'), findsNothing);
      expect(find.text('home'), findsOneWidget);

      // a rebuild (e.g. theme change) doesn't replay it
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app());
      expect(find.text('pound'), findsNothing);
    });

    testWidgets('holds on the logo until start-up is ready', (tester) async {
      final ready = Completer<void>();
      await tester.pumpWidget(app(ready: ready.future));
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('pound'), findsOneWidget); // still holding

      // a tap while holding finishes as soon as it's ready
      await tester.tap(find.byType(IntroGate));
      await tester.pump();
      expect(find.text('pound'), findsOneWidget);

      ready.complete();
      await tester.pump();
      await tester.pump();
      expect(find.text('pound'), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('resumes when ready arrives during the hold', (tester) async {
      final ready = Completer<void>();
      await tester.pumpWidget(app(ready: ready.future));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('pound'), findsOneWidget);
      ready.complete();
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // rest of the timeline, frame by frame
      }
      expect(find.text('pound'), findsNothing);
    });

    testWidgets('tap skips', (tester) async {
      await tester.pumpWidget(app());
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.byType(IntroGate));
      await tester.pump();
      expect(find.text('pound'), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('reduced motion: short fade', (tester) async {
      await tester.pumpWidget(app(reduce: true));
      await tester.pump(const Duration(milliseconds: 950));
      await tester.pump();
      expect(find.text('home'), findsOneWidget);
      expect(find.text('pound'), findsNothing);
    });
  });
}
