import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:nearbae_design_system/src/organisms/nb_radar_painter.dart';

import '../helpers/golden.dart';

String _formatDist(int m) => '$m m away';

void main() {
  const sampleBlips = [
    NbRadarBlip(
      id: 'b1',
      label: 'Riya',
      distanceM: 28,
      maxRangeM: 200,
      seed: 101,
    ),
    NbRadarBlip(
      id: 'b2',
      label: 'Kunal',
      distanceM: 120,
      maxRangeM: 200,
      seed: 202,
    ),
    NbRadarBlip(
      id: 'b3',
      label: 'Neha',
      distanceM: 190,
      maxRangeM: 200,
      seed: 303,
    ),
  ];

  testWidgets('tapping a blip calls onBlipTap with its id', (tester) async {
    String? tappedId;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: nbTestApp(
          NbRadar(
            blips: sampleBlips,
            scanRangeM: 200,
            onBlipTap: (id) => tappedId = id,
            youLabel: 'You',
            formatDistance: _formatDist,
            semanticLabel: 'Nearby radar',
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Kunal'));
    expect(tappedId, 'b2');
  });

  testWidgets('each blip has a semantics label and >= 48 px tap target', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: nbTestApp(
          NbRadar(
            blips: sampleBlips,
            scanRangeM: 200,
            onBlipTap: (_) {},
            youLabel: 'You',
            formatDistance: _formatDist,
            semanticLabel: 'Nearby radar',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.bySemanticsLabel('Nearby radar'), findsOneWidget);
    expect(find.bySemanticsLabel('Riya, 28 m away'), findsOneWidget);
    expect(find.bySemanticsLabel('Kunal, 120 m away'), findsOneWidget);
    expect(find.bySemanticsLabel('Neha, 190 m away'), findsOneWidget);

    for (final name in ['Riya', 'Kunal', 'Neha']) {
      final size = tester.getSize(
        find.ancestor(of: find.text(name), matching: find.byType(NbPressable)),
      );
      expect(size.width, greaterThanOrEqualTo(NbSizes.minTapTarget));
      expect(size.height, greaterThanOrEqualTo(NbSizes.minTapTarget));
    }
  });

  testWidgets('reduce motion stops radar sweep and schedules no frames', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: nbTestApp(
          NbRadar(
            blips: sampleBlips,
            scanRangeM: 200,
            onBlipTap: (_) {},
            youLabel: 'You',
            formatDistance: _formatDist,
            semanticLabel: 'Nearby radar',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  test('blip bearing is deterministic and closer blips render larger', () {
    final first = nbRadarBlipOffset(
      distanceM: 50,
      maxRangeM: 200,
      seed: 42,
      radarSize: 342,
    );
    final second = nbRadarBlipOffset(
      distanceM: 50,
      maxRangeM: 200,
      seed: 42,
      radarSize: 342,
    );
    expect(first, equals(second));

    final closeDiameter = nbRadarBlipDiameter(20, 200);
    final farDiameter = nbRadarBlipDiameter(180, 200);
    expect(closeDiameter, greaterThan(farDiameter));
    expect(nbRadarBlipDiameter(0, 200), 44);
    expect(nbRadarBlipDiameter(200, 200), 28);
  });

  test('NbRadarBlip value equality and hashCode use all fields', () {
    const a = NbRadarBlip(
      id: '1',
      label: 'Riya',
      distanceM: 28,
      maxRangeM: 200,
      seed: 7,
      isGroup: true,
      subtitle: '₹110 cart',
    );
    const b = NbRadarBlip(
      id: '1',
      label: 'Riya',
      distanceM: 28,
      maxRangeM: 200,
      seed: 7,
      isGroup: true,
      subtitle: '₹110 cart',
    );
    const c = NbRadarBlip(
      id: '1',
      label: 'Riya',
      distanceM: 30,
      maxRangeM: 200,
      seed: 7,
      isGroup: true,
      subtitle: '₹110 cart',
    );
    const d = NbRadarBlip(
      id: '1',
      label: 'Riya',
      distanceM: 28,
      maxRangeM: 200,
      seed: 7,
    );

    expect(a, equals(b));
    expect(a.hashCode, equals(b.hashCode));
    expect(a, isNot(equals(c)));
    expect(a, isNot(equals(d)));
  });

  testWidgets('group blip renders users icon, subtitle, and >= 48 px target', (
    tester,
  ) async {
    String? tappedId;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: nbTestApp(
          NbRadar(
            blips: const [
              NbRadarBlip(
                id: 'g1',
                label: 'Riya + 2',
                distanceM: 35,
                maxRangeM: 200,
                seed: 101,
                isGroup: true,
                subtitle: '₹110 cart',
              ),
            ],
            scanRangeM: 200,
            onBlipTap: (id) => tappedId = id,
            youLabel: 'You',
            formatDistance: _formatDist,
            semanticLabel: 'Nearby radar',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Riya + 2'), findsOneWidget);
    expect(find.text('₹110 cart'), findsOneWidget);
    expect(find.bySemanticsLabel('Riya + 2, ₹110 cart'), findsOneWidget);
    await tester.tap(find.text('Riya + 2'));
    expect(tappedId, 'g1');
  });

  testWidgets(
    'defaults to ~342x250 and shrinks responsively when constrained',
    (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: nbTestApp(
            NbRadar(
              blips: sampleBlips,
              scanRangeM: 200,
              onBlipTap: (_) {},
              youLabel: 'You',
              formatDistance: _formatDist,
              semanticLabel: 'Nearby radar',
            ),
          ),
        ),
      );
      await tester.pump();

      final defaultBox = tester.getSize(find.byType(NbRadar));
      expect(defaultBox.width, 342);
      expect(defaultBox.height, closeTo(250, 0.5));

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: nbTestApp(
            SizedBox(
              width: 280,
              child: NbRadar(
                blips: sampleBlips,
                scanRangeM: 200,
                onBlipTap: (_) {},
                youLabel: 'You',
                formatDistance: _formatDist,
                semanticLabel: 'Nearby radar',
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final constrainedBox = tester.getSize(find.byType(NbRadar));
      expect(constrainedBox.width, 280);
      expect(constrainedBox.height, closeTo(280 * (250 / 342), 0.5));
    },
  );

  test('NbRadarPainter.shouldRepaint detects any property change', () {
    const base = NbRadarPainter(
      sweepProgress: 0.25,
      reduceMotion: false,
      baseColor: Color(0xFFFFFFFF),
      blockColor: Color(0xFFF2F4F7),
      roadColor: Color(0xFFFAFAFB),
      roadBorderColor: Color(0xFFDDE1E8),
      ringColor: Color(0xFF2455C5),
      sweepColor: Color(0xFF2455C5),
    );
    const identical = NbRadarPainter(
      sweepProgress: 0.25,
      reduceMotion: false,
      baseColor: Color(0xFFFFFFFF),
      blockColor: Color(0xFFF2F4F7),
      roadColor: Color(0xFFFAFAFB),
      roadBorderColor: Color(0xFFDDE1E8),
      ringColor: Color(0xFF2455C5),
      sweepColor: Color(0xFF2455C5),
    );
    const moved = NbRadarPainter(
      sweepProgress: 0.5,
      reduceMotion: false,
      baseColor: Color(0xFFFFFFFF),
      blockColor: Color(0xFFF2F4F7),
      roadColor: Color(0xFFFAFAFB),
      roadBorderColor: Color(0xFFDDE1E8),
      ringColor: Color(0xFF2455C5),
      sweepColor: Color(0xFF2455C5),
    );
    const reduced = NbRadarPainter(
      sweepProgress: 0.25,
      reduceMotion: true,
      baseColor: Color(0xFFFFFFFF),
      blockColor: Color(0xFFF2F4F7),
      roadColor: Color(0xFFFAFAFB),
      roadBorderColor: Color(0xFFDDE1E8),
      ringColor: Color(0xFF2455C5),
      sweepColor: Color(0xFF2455C5),
    );

    expect(base.shouldRepaint(identical), isFalse);
    expect(base.shouldRepaint(moved), isTrue);
    expect(base.shouldRepaint(reduced), isTrue);
  });
}
