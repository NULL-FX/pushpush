import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/providers/settings_providers.dart';
import 'features/telemetry/presentation/providers/telemetry_providers.dart';

class PushpushApp extends ConsumerStatefulWidget {
  const PushpushApp({super.key});

  @override
  ConsumerState<PushpushApp> createState() => _PushpushAppState();
}

class _PushpushAppState extends ConsumerState<PushpushApp> {
  @override
  void initState() {
    super.initState();
    // 启动后按已保存的图钉恢复独立悬浮窗。
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncOverlays());
  }

  void _syncOverlays() {
    if (!mounted) return;
    final cards = ref.read(settingsProvider).valueOrNull?.telemetryFloatCards;
    if (cards == null) return;
    unawaited(ref.read(telemetryOverlayManagerProvider).sync(cards));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider, (previous, next) {
      final cards = next.valueOrNull?.telemetryFloatCards;
      if (cards == null) return;
      unawaited(ref.read(telemetryOverlayManagerProvider).sync(cards));
    });

    final router = ref.watch(routerProvider);
    final settings = ref.watch(settingsProvider);
    final stored = settings.valueOrNull?.themeMode ?? ThemeMode.dark;
    // 品牌视觉以纯黑红为主，跟随系统时统一使用深色。
    final themeMode = stored == ThemeMode.system ? ThemeMode.dark : stored;

    return MaterialApp.router(
      title: 'pushpush',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      // 桌面端不再单独占用一行标题栏，窗口按钮内嵌在顶部 banner 右上角。
      routerConfig: router,
    );
  }
}
