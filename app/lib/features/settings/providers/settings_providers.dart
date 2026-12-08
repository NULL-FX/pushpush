import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../shared/models/app_settings.dart';

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() {
    return ref.watch(settingsRepositoryProvider).load();
  }

  Future<void> _update(AppSettings settings) async {
    await ref.read(settingsRepositoryProvider).save(settings);
    state = AsyncData(settings);
  }

  AppSettings get _current => state.valueOrNull ?? const AppSettings();

  Future<void> setThemeMode(ThemeMode mode) =>
      _update(_current.copyWith(themeMode: mode));

  Future<void> setAutoSaveTelemetry(bool enabled) =>
      _update(_current.copyWith(autoSaveTelemetry: enabled));

  Future<void> setSaveOtherPlayersTelemetry(bool enabled) =>
      _update(_current.copyWith(saveOtherPlayersTelemetry: enabled));

  /// 将卡片加入或移出悬浮面板。
  Future<void> setTelemetryFloatCard(String id, bool floating) {
    if (!AppSettings.defaultTelemetryCardOrder.contains(id)) {
      return Future<void>.value();
    }
    final cards = <String>{..._current.telemetryFloatCards};
    if (floating) {
      cards.add(id);
    } else {
      cards.remove(id);
    }
    final ordered = <String>[
      for (final card in AppSettings.defaultTelemetryCardOrder)
        if (cards.contains(card)) card,
    ];
    return _update(
      _current.copyWith(
        telemetryFloatCards: List<String>.unmodifiable(ordered),
      ),
    );
  }

  Future<void> setTelemetryCardOrder(List<String> order) => _update(
    _current.copyWith(telemetryCardOrder: List<String>.unmodifiable(order)),
  );

  Future<void> setTelemetryCardVisible(String id, bool visible) {
    final hidden = <String>{..._current.telemetryHiddenCards};
    if (visible) {
      hidden.remove(id);
    } else {
      hidden.add(id);
    }
    return _update(
      _current.copyWith(telemetryHiddenCards: hidden.toList()..sort()),
    );
  }

  Future<void> setTelemetryLayoutColumns(int columns) => _update(
    _current.copyWith(
      telemetryLayoutColumns: columns < 0 ? 0 : (columns > 2 ? 2 : columns),
    ),
  );

  Future<void> resetTelemetryLayout() => _update(
    _current.copyWith(
      telemetryCardOrder: AppSettings.defaultTelemetryCardOrder,
      telemetryHiddenCards: const <String>[],
      telemetryLayoutColumns: 0,
    ),
  );

  /// 添加游戏根目录；路径重复（忽略大小写与末尾分隔符）时不重复添加。
  Future<void> addGameRoot(GameRootBinding binding) async {
    final path = _normalizePath(binding.path);
    if (path.isEmpty) return;
    final roots = _current.gameRoots;
    if (roots.any((item) => _normalizePath(item.path) == path)) return;
    await _update(
      _current.copyWith(
        gameRoots: [
          ...roots,
          GameRootBinding(path: binding.path.trim(), game: binding.game),
        ],
      ),
    );
  }

  /// 解绑指定游戏根目录。
  Future<void> removeGameRoot(String path) async {
    final target = _normalizePath(path);
    final roots = _current.gameRoots
        .where((item) => _normalizePath(item.path) != target)
        .toList();
    await _update(_current.copyWith(gameRoots: roots));
  }

  static String _normalizePath(String path) {
    var value = path.trim().replaceAll('/', '\\');
    while (value.length > 3 && value.endsWith('\\')) {
      value = value.substring(0, value.length - 1);
    }
    return value.toLowerCase();
  }
}
