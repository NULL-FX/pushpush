import 'dart:convert';

import '../../../../core/db/daos/settings_dao.dart';
import '../../../shared/models/app_settings.dart';
import '../domain/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({required SettingsDao dao}) : _dao = dao;

  final SettingsDao _dao;

  static const String _keyTheme = 'theme_mode';
  static const String _keyAutoSave = 'telemetry_auto_save';
  static const String _keySaveOtherPlayers = 'telemetry_save_other_players';
  static const String _keyGameRoots = 'game_root_paths';
  static const String _keyLegacyGameRoot = 'game_root_path';
  static const String _keyTelemetryCardOrder = 'telemetry_card_order';
  static const String _keyTelemetryHiddenCards = 'telemetry_card_hidden';
  static const String _keyTelemetryLayoutColumns = 'telemetry_layout_columns';
  static const String _keyTelemetryFloatCards = 'telemetry_float_cards';

  @override
  Future<AppSettings> load() async {
    final values = await _dao.readAll();
    return AppSettings(
      themeMode: AppSettings.decodeThemeMode(values[_keyTheme]),
      // 缺省或非 false 都视为开启，保证老数据默认自动保存。
      autoSaveTelemetry: values[_keyAutoSave] != 'false',
      saveOtherPlayersTelemetry: values[_keySaveOtherPlayers] == 'true',
      gameRoots: _decodeGameRoots(values),
      telemetryCardOrder: _decodeStringList(
        values[_keyTelemetryCardOrder],
        AppSettings.defaultTelemetryCardOrder,
      ),
      telemetryHiddenCards: _decodeStringList(
        values[_keyTelemetryHiddenCards],
        const <String>[],
      ),
      telemetryLayoutColumns: _decodeColumns(
        values[_keyTelemetryLayoutColumns],
      ),
      telemetryFloatCards: _decodeFloatCards(values[_keyTelemetryFloatCards]),
    );
  }

  static List<String> _decodeFloatCards(String? raw) {
    final list = _decodeStringList(raw, const <String>[]);
    return <String>[
      for (final id in AppSettings.defaultTelemetryCardOrder)
        if (list.contains(id)) id,
    ];
  }

  static List<String> _decodeStringList(String? raw, List<String> fallback) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return <String>[
          for (final item in decoded)
            if (item is String && item.trim().isNotEmpty) item,
        ];
      }
    } catch (_) {
      // 损坏的布局数据按默认值处理。
    }
    return fallback;
  }

  static int _decodeColumns(String? raw) {
    final value = int.tryParse(raw ?? '');
    if (value == null) return 0;
    return value < 0 ? 0 : (value > 2 ? 2 : value);
  }

  static List<GameRootBinding> _decodeGameRoots(Map<String, String> values) {
    final raw = values[_keyGameRoots];
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final bindings = <GameRootBinding>[];
          for (final item in decoded) {
            // 只解析一次，避免同一条数据重复构造。
            final binding = GameRootBinding.fromJson(item);
            if (binding.path.isNotEmpty) bindings.add(binding);
          }
          return bindings;
        }
      } catch (_) {
        // 损坏的数据按未绑定处理，避免设置页无法打开。
      }
    }

    // 迁移旧版本的单目录设置。
    final legacy = values[_keyLegacyGameRoot]?.trim();
    if (legacy != null && legacy.isNotEmpty) {
      return [GameRootBinding(path: legacy)];
    }
    return const [];
  }

  @override
  Future<void> save(AppSettings settings) async {
    final now = DateTime.now();
    final roots = [
      for (final binding in settings.gameRoots)
        if (binding.path.trim().isNotEmpty) binding.toJson(),
    ];
    // 一次事务写入全部设置；避免 8 次独立写事务造成的磁盘往返。
    await _dao.writeAll({
      _keyTheme: AppSettings.encodeThemeMode(settings.themeMode),
      _keyAutoSave: settings.autoSaveTelemetry ? 'true' : 'false',
      _keySaveOtherPlayers: settings.saveOtherPlayersTelemetry
          ? 'true'
          : 'false',
      _keyGameRoots: jsonEncode(roots),
      _keyTelemetryCardOrder: jsonEncode(settings.telemetryCardOrder),
      _keyTelemetryHiddenCards: jsonEncode(settings.telemetryHiddenCards),
      _keyTelemetryLayoutColumns: '${settings.telemetryLayoutColumns}',
      _keyTelemetryFloatCards: jsonEncode(settings.telemetryFloatCards),
    }, now);
  }
}
