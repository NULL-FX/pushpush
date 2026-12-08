import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import '../../../core/theme/app_theme.dart';
import '../data/sources/acc_telemetry_source.dart';
import '../domain/entities/telemetry_frame.dart';
import '../presentation/widgets/telemetry_overlay_card.dart';
import 'parent_process_watch.dart';
import 'telemetry_overlay_args.dart';

/// 独立悬浮窗进程的启动入口。
Future<void> runTelemetryOverlay(List<String> args) async {
  final cardId = overlayCardFromArgs(args);
  if (cardId == null) return;
  final parentPid = overlayParentPidFromArgs(args);
  final slot = overlaySlotFromArgs(args);
  final size = telemetryOverlaySize(cardId);

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await windowManager.ensureInitialized();
    windowManager.waitUntilReadyToShow(
      WindowOptions(
        size: size,
        minimumSize: size,
        maximumSize: size,
        center: false,
        alwaysOnTop: true,
        skipTaskbar: true,
        backgroundColor: AppTheme.darkBackground,
        titleBarStyle: TitleBarStyle.hidden,
        title: 'pushpush 悬浮遥测',
      ),
      () async {
        try {
          if (Platform.isWindows) {
            await windowManager.setAsFrameless();
            await windowManager.setAlignment(overlaySlotAlignment(slot));
          }
          await windowManager.setResizable(false);
          await windowManager.setAlwaysOnTop(true);
          await windowManager.setSkipTaskbar(true);
          await windowManager.show();
        } catch (_) {
          // 窗口装饰失败时仍显示默认窗口。
        }
      },
    );
  }

  runApp(TelemetryOverlayApp(cardId: cardId, parentPid: parentPid));
}

/// 单个数据卡片的悬浮窗应用：独立读取共享内存并做 30Hz 节流刷新。
class TelemetryOverlayApp extends StatefulWidget {
  const TelemetryOverlayApp({super.key, required this.cardId, this.parentPid});

  final String cardId;
  final int? parentPid;

  @override
  State<TelemetryOverlayApp> createState() => _TelemetryOverlayAppState();
}

class _TelemetryOverlayAppState extends State<TelemetryOverlayApp> {
  final AccTelemetrySource _source = AccTelemetrySource(
    pollInterval: const Duration(milliseconds: 20),
  );

  StreamSubscription<TelemetryFrame>? _subscription;
  ParentProcessWatch? _parentWatch;
  Timer? _pump;
  TelemetryFrame? _latest;
  TelemetryFrame? _frame;

  @override
  void initState() {
    super.initState();
    _subscription = _source.frames.listen((frame) => _latest = frame);
    unawaited(_source.start());
    _pump = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (!mounted) return;
      final next = _latest;
      if (next == null || identical(next, _frame)) return;
      setState(() => _frame = next);
    });
    _parentWatch = ParentProcessWatch(
      parentPid: widget.parentPid ?? 0,
      onExit: () => exit(0),
    )..start();
  }

  @override
  void dispose() {
    _pump?.cancel();
    _parentWatch?.stop();
    unawaited(_subscription?.cancel());
    unawaited(_source.dispose());
    super.dispose();
  }

  void _close() {
    exit(0);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: Scaffold(
        backgroundColor: AppTheme.darkBackground,
        body: Padding(
          padding: const EdgeInsets.all(4),
          child: TelemetryOverlayCard(
            cardId: widget.cardId,
            frame: _frame,
            onClose: _close,
            onDrag: () => unawaited(windowManager.startDragging()),
          ),
        ),
      ),
    );
  }
}
