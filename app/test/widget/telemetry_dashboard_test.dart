import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/core/theme/app_theme.dart';
import 'package:pushpush/features/telemetry/domain/entities/telemetry_frame.dart';
import 'package:pushpush/features/telemetry/domain/entities/telemetry_layout.dart';
import 'package:pushpush/features/telemetry/presentation/widgets/telemetry_chart.dart';
import 'package:pushpush/features/telemetry/presentation/widgets/telemetry_dashboard.dart';
import 'package:pushpush/features/telemetry/presentation/widgets/telemetry_layout_dialog.dart';

TelemetryFrame _frame({
  String game = 'AC',
  int second = 0,
  double trackPosition = 0.42,
  double? carX = 100,
  double? carZ = 200,
}) {
  return TelemetryFrame(
    timestamp: DateTime(2026, 12, 4, 12, 0, second),
    source: game == 'ACC' ? 'acc' : 'ac',
    game: game,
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
    gVert: 0.1,
    fuelL: 45.6,
    tyrePressures: const [26.1, 26.2, 26.3, 26.4],
    tyreTemps: const [80, 81, 82, 83],
    tyreInnerTemps: const [78, 79, 80, 81],
    tyreMiddleTemps: const [80, 81, 82, 83],
    tyreOuterTemps: const [82, 83, 84, 85],
    tyreWear: const [0.06, 0.12, 0.2, 0.24],
    brakeTemps: const [300, 310, 320, 330],
    trackPosition: trackPosition,
    carX: carX,
    carZ: carZ,
    lapNumber: 3,
    position: 2,
    currentLapMs: 92432,
    lastLapMs: 93500,
    bestLapMs: 91000,
  );
}

/// 一段闭合的实时世界坐标轨迹，用于绘制赛道位置。
List<TelemetryFrame> _trackFrames({String game = 'AC'}) {
  const coords = <List<double>>[
    [0, 0],
    [40, 0],
    [80, 20],
    [100, 60],
    [80, 100],
    [40, 110],
    [0, 80],
    [-10, 40],
  ];
  return [
    for (var i = 0; i < coords.length; i++)
      _frame(
        game: game,
        second: i,
        trackPosition: i == coords.length - 1 ? 0.42 : i / coords.length,
        carX: coords[i][0],
        carZ: coords[i][1],
      ),
  ];
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(1200, 2400),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('折线图面板显示车速、挡位与方向盘', (tester) async {
    await _pump(
      tester,
      TelemetryChart(frames: _trackFrames(), activeFrame: _frame()),
    );

    final speed = tester.widget<Text>(
      find.byKey(const Key('chart-speed-value')),
    );
    expect(speed.data, '123');
    final gear = tester.widget<Text>(find.byKey(const Key('chart-gear-value')));
    expect(gear.data, '4');
    expect(find.text('km/h'), findsOneWidget);
    expect(find.text('方向盘'), findsOneWidget);
    expect(find.text('左 35%'), findsOneWidget);
    // 折线图不绘制离合与圈速。
    expect(find.text('离合'), findsNothing);
  });

  testWidgets('自定义布局按顺序显示并隐藏卡片', (tester) async {
    await _pump(
      tester,
      TelemetryDashboard(
        frames: _trackFrames(),
        layout: TelemetryLayout.resolve(
          order: const ['fuel', 'session', 'track', 'tyreTemp'],
          hidden: const ['tyreTemp', 'tyrePressure', 'tyreWear'],
          columns: 1,
        ),
      ),
    );

    // 轮胎相关卡片被隐藏。
    expect(find.text('内'), findsNothing);
    expect(find.text('左前'), findsNothing);
    // 其余卡片仍完整渲染，油量排在第一位。
    expect(find.text('45.6'), findsOneWidget);
    expect(find.text('蒙扎'), findsOneWidget);
    expect(find.text('蒙扎 · 实时位置'), findsOneWidget);

    final fuelTop = tester.getTopLeft(find.text('油量')).dy;
    final sessionTop = tester.getTopLeft(find.text('场次信息')).dy;
    expect(fuelTop, lessThan(sessionTop));
  });

  testWidgets('回放与实时页共用的布局入口可点击', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TelemetryDashboardHeader(onEditLayout: () => tapped = true),
        ),
      ),
    );

    expect(find.text('遥测卡片'), findsOneWidget);
    await tester.tap(find.text('布局'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('隐藏全部卡片时显示恢复提示', (tester) async {
    await _pump(
      tester,
      TelemetryDashboard(
        frames: _trackFrames(),
        layout: TelemetryLayout.resolve(hidden: TelemetryLayout.defaultOrder),
      ),
    );

    expect(find.text('已隐藏全部遥测卡片'), findsOneWidget);
    expect(find.textContaining('重新选择要显示的卡片'), findsOneWidget);
  });

  testWidgets('仪表盘渲染场次、轮胎内中外温、磨损与圈速', (tester) async {
    await _pump(tester, TelemetryDashboard(frames: _trackFrames()));

    // 场次信息。
    expect(find.text('蒙扎'), findsOneWidget);
    expect(find.text('AMR GT3'), findsOneWidget);
    expect(find.text('练习'), findsOneWidget);

    // 四轮胎压。
    expect(find.textContaining('26.1 psi'), findsOneWidget);
    expect(find.textContaining('26.2 psi'), findsOneWidget);
    expect(find.textContaining('26.3 psi'), findsOneWidget);
    expect(find.textContaining('26.4 psi'), findsOneWidget);

    // 胎温内 / 中 / 外三列。
    expect(find.text('内'), findsNWidgets(4));
    expect(find.text('中'), findsNWidgets(4));
    expect(find.text('外'), findsNWidgets(4));
    expect(find.text('78'), findsWidgets);
    expect(find.text('85'), findsOneWidget);

    // 轮胎剩余寿命（1 - tyreWear），文案为「剩余」。
    expect(find.text('剩余'), findsNWidgets(4));
    expect(find.text('94%'), findsOneWidget);
    expect(find.text('88%'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('76%'), findsOneWidget);

    // 刹车温度。
    expect(find.textContaining('300 ℃'), findsOneWidget);
    expect(find.textContaining('310 ℃'), findsOneWidget);
    expect(find.textContaining('320 ℃'), findsOneWidget);
    expect(find.textContaining('330 ℃'), findsOneWidget);

    // 赛道图由记录的位置采样整合，只显示实时位置。
    expect(find.text('蒙扎 · 实时位置'), findsOneWidget);
    expect(find.text('圈进度 42.0%'), findsOneWidget);

    // 圈速：当前圈 / 上一圈 / 最快圈。
    expect(find.text('1:32.432'), findsOneWidget);
    expect(find.text('1:33.500'), findsOneWidget);
    expect(find.text('1:31.000'), findsOneWidget);

    // 油量与参考刻度。
    expect(find.text('45.6'), findsOneWidget);
    expect(find.textContaining('0–100 L 参考刻度'), findsOneWidget);
  });

  testWidgets('ACC 帧的磨损显示不提供说明', (tester) async {
    await _pump(tester, TelemetryDashboard(frames: _trackFrames(game: 'ACC')));

    expect(find.text('—（ACC 不提供）'), findsNWidgets(4));
  });

  testWidgets('缺少实时坐标时显示等待/采集兜底文案', (tester) async {
    await _pump(
      tester,
      TelemetryDashboard(frames: [_frame(carX: null, carZ: null)]),
    );
    expect(find.text('等待位置数据'), findsOneWidget);
    expect(find.text('圈进度 42.0%'), findsOneWidget);

    await _pump(tester, TelemetryDashboard(frames: [_frame()]));
    expect(find.text('采集实时位置中…'), findsOneWidget);
    expect(find.text('圈进度 42.0%'), findsOneWidget);
  });

  testWidgets('窄屏 360 宽下仪表盘不溢出', (tester) async {
    await _pump(
      tester,
      TelemetryDashboard(frames: _trackFrames()),
      size: const Size(360, 1600),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('左前'), findsWidgets);
    expect(find.text('右后'), findsWidgets);
    expect(find.text('圈进度 42.0%'), findsOneWidget);
  });

  testWidgets('空数据渲染提示且不崩溃', (tester) async {
    await _pump(tester, const TelemetryDashboard());

    expect(find.text('暂无遥测数据'), findsOneWidget);
    expect(find.textContaining('启动 ACC 或 AC'), findsOneWidget);
  });

  testWidgets('卡片图钉可切换悬浮显示', (tester) async {
    String? toggled;
    final hidden = <String>[
      for (final id in TelemetryLayout.defaultOrder)
        if (id != TelemetryLayout.fuelCard) id,
    ];
    await _pump(
      tester,
      TelemetryDashboard(
        frames: [_frame()],
        layout: TelemetryLayout.resolve(
          order: const [TelemetryLayout.fuelCard],
          hidden: hidden,
        ),
        floatingCards: const {TelemetryLayout.fuelCard},
        onToggleFloat: (id) => toggled = id,
      ),
    );

    expect(find.byIcon(Icons.push_pin), findsOneWidget);
    await tester.tap(find.byTooltip('取消悬浮'));
    await tester.pump();
    expect(toggled, TelemetryLayout.fuelCard);
  });
}
