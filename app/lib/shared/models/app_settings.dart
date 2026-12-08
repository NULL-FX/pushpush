import 'package:flutter/material.dart';

/// 已绑定的游戏根目录（含玩家选择时指定的游戏类型）。
class GameRootBinding {
  const GameRootBinding({required this.path, this.game});

  final String path;

  /// `AC` / `ACC` / `LMU`，未指定时为 null（由扫描器自动识别）。
  final String? game;

  Map<String, dynamic> toJson() => {
    'path': path,
    if (game != null && game!.isNotEmpty) 'game': game,
  };

  factory GameRootBinding.fromJson(Object? json) {
    if (json is String) return GameRootBinding(path: json);
    if (json is Map) {
      final path = json['path']?.toString().trim() ?? '';
      final game = json['game']?.toString().trim();
      return GameRootBinding(
        path: path,
        game: (game == null || game.isEmpty) ? null : game,
      );
    }
    return const GameRootBinding(path: '');
  }

  @override
  bool operator ==(Object other) =>
      other is GameRootBinding && other.path == path && other.game == game;

  @override
  int get hashCode => Object.hash(path, game);
}

/// 应用设置（持久化在 app_settings 表）。
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.autoSaveTelemetry = true,
    this.saveOtherPlayersTelemetry = false,
    this.gameRoots = const [],
    this.telemetryCardOrder = defaultTelemetryCardOrder,
    this.telemetryHiddenCards = const [],
    this.telemetryLayoutColumns = 0,
    this.telemetryFloatCards = const [],
  });

  /// 遥测卡片默认顺序，与 telemetry 模块的 TelemetryLayout 保持一致。
  static const List<String> defaultTelemetryCardOrder = <String>[
    'session',
    'track',
    'lap',
    'rpm',
    'pedals',
    'steering',
    'gforce',
    'tyrePressure',
    'tyreTemp',
    'tyreWear',
    'fuel',
  ];

  final ThemeMode themeMode;

  /// 检测到实时遥测后自动录制（默认开启）。
  final bool autoSaveTelemetry;

  /// 是否同时保存其他玩家的遥测（回放 / 观战状态）。默认只保存自己的驾驶数据。
  final bool saveOtherPlayersTelemetry;

  /// 玩家绑定的游戏根目录（AC / ACC / LMU，可多个）。
  final List<GameRootBinding> gameRoots;

  /// 遥测卡片顺序。
  final List<String> telemetryCardOrder;

  /// 被隐藏的遥测卡片 ID。
  final List<String> telemetryHiddenCards;

  /// 遥测卡片列数：0 = 自动，1 = 单列，2 = 双列。
  final int telemetryLayoutColumns;

  /// 需要悬浮显示的遥测卡片 ID。
  final List<String> telemetryFloatCards;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? autoSaveTelemetry,
    bool? saveOtherPlayersTelemetry,
    List<GameRootBinding>? gameRoots,
    List<String>? telemetryCardOrder,
    List<String>? telemetryHiddenCards,
    int? telemetryLayoutColumns,
    List<String>? telemetryFloatCards,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      autoSaveTelemetry: autoSaveTelemetry ?? this.autoSaveTelemetry,
      saveOtherPlayersTelemetry:
          saveOtherPlayersTelemetry ?? this.saveOtherPlayersTelemetry,
      gameRoots: gameRoots ?? this.gameRoots,
      telemetryCardOrder: telemetryCardOrder ?? this.telemetryCardOrder,
      telemetryHiddenCards: telemetryHiddenCards ?? this.telemetryHiddenCards,
      telemetryLayoutColumns:
          telemetryLayoutColumns ?? this.telemetryLayoutColumns,
      telemetryFloatCards: telemetryFloatCards ?? this.telemetryFloatCards,
    );
  }

  static String encodeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.light:
        return 'light';
      case ThemeMode.system:
        return 'system';
    }
  }

  static ThemeMode decodeThemeMode(String? value) {
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }
}
