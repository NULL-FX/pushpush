import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'app.dart';
import 'features/telemetry/overlay/telemetry_overlay_app.dart';
import 'features/telemetry/overlay/telemetry_overlay_args.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // 由主程序启动的独立悬浮窗进程：只渲染一张遥测卡片，不加载主界面。
  if (overlayCardFromArgs(args) != null) {
    await runTelemetryOverlay(args);
    return;
  }

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await windowManager.ensureInitialized();

    const windowOptions = WindowOptions(
      size: Size(1360, 860),
      minimumSize: Size(1040, 700),
      center: true,
      backgroundColor: Colors.transparent,
      titleBarStyle: TitleBarStyle.hidden,
      title: 'pushpush',
    );

    // 不 await：回调要等 Flutter 首帧就绪后才会触发。
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      // Windows / Linux 需要去掉系统边框，窗口按钮内嵌在顶部 banner 右上角。
      if (!Platform.isMacOS) {
        await windowManager.setAsFrameless();
      }
      await windowManager.show();
      await windowManager.focus();
    });
  }

  runApp(const ProviderScope(child: PushpushApp()));
}
