import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/core/theme/app_theme.dart';
import 'package:pushpush/features/telemetry/domain/entities/telemetry_frame.dart';
import 'package:pushpush/features/telemetry/domain/entities/telemetry_layout.dart';
import 'package:pushpush/features/telemetry/overlay/telemetry_overlay_args.dart';
import 'package:pushpush/features/telemetry/presentation/widgets/telemetry_overlay_card.dart';

TelemetryFrame _frame() {
  return TelemetryFrame(
    timestamp: DateTime(2026, 12, 8, 12),
    source: 'acc',
    game: 'ACC',
    trackName: '蒙扎',
    carName: 'AMR GT3',
    sessionType: '练习',
    speedKph: 123.4,
    rpm: 6200,
    maxRpm: 7600,
    gear: 4,
    throttle: 0.82,
    brake: 0.1,
    clutch: 0.35,
    steer: -0.35,
    gLat: 1.2,
    gLon: 0.6,
    fuelL: 45.6,
    tyrePressures: const [26.1, 26.2, 26.3, 26.4],
    tyreTemps: const [80, 81, 82, 83],
    tyreInnerTemps: const [78, 79, 80, 81],
    tyreMiddleTemps: const [80, 81, 82, 83],
    tyreOuterTemps: const [82, 83, 84, 85],
    tyreWear: const [0.06, 0.12, 0.2, 0.24],
    trackPosition: 0.42,
    lapNumber: 3,
    currentLapMs: 92432,
    lastLapMs: 93500,
    bestLapMs: 91000,
  );
}

Future<void> _pump(
  WidgetTester tester,
  String cardId, {
  Size size = const Size(274, 180),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(
        backgroundColor: AppTheme.darkBackground,
        body: Padding(
          padding: const EdgeInsets.all(4),
          child: TelemetryOverlayCard(
            cardId: cardId,
            frame: _frame(),
            onClose: () {},
            onDrag: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 450));
}

void main() {
  testWidgets('转速悬浮窗显示标题与转速', (tester) async {
    await _pump(tester, TelemetryLayout.rpmCard, size: const Size(274, 140));

    expect(find.text('转速'), findsOneWidget);
    expect(find.text('6200'), findsOneWidget);
    expect(find.text('/ 7600 rpm'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('圈速悬浮窗显示三个圈速', (tester) async {
    await _pump(tester, TelemetryLayout.lapCard, size: const Size(274, 176));

    expect(find.text('圈速'), findsOneWidget);
    expect(find.text('当前圈'), findsOneWidget);
    expect(find.text('上一圈'), findsOneWidget);
    expect(find.text('最快圈'), findsOneWidget);
    expect(find.text('1:32.432'), findsOneWidget);
    expect(find.text('1:31.000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('踏板悬浮窗显示三个踏板百分比', (tester) async {
    await _pump(tester, TelemetryLayout.pedalsCard, size: const Size(274, 176));

    expect(find.text('油门'), findsOneWidget);
    expect(find.text('刹车'), findsOneWidget);
    expect(find.text('离合'), findsOneWidget);
    expect(find.text('82%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('胎温悬浮窗显示四个轮胎', (tester) async {
    await _pump(
      tester,
      TelemetryLayout.tyreTempCard,
      size: const Size(274, 200),
    );

    expect(find.text('胎温'), findsOneWidget);
    expect(find.text('FL'), findsOneWidget);
    expect(find.text('FR'), findsOneWidget);
    expect(find.text('RL'), findsOneWidget);
    expect(find.text('RR'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('无数据时显示等待提示', (tester) async {
    await tester.binding.setSurfaceSize(const Size(274, 140));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: TelemetryOverlayCard(
            cardId: TelemetryLayout.rpmCard,
            frame: null,
            onClose: () {},
            onDrag: () {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('等待遥测数据…'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final cardId in TelemetryLayout.defaultOrder) {
    testWidgets('$cardId 悬浮窗在设定尺寸内不溢出', (tester) async {
      await _pump(tester, cardId, size: telemetryOverlaySize(cardId));

      expect(tester.takeException(), isNull);
    });
  }
}
