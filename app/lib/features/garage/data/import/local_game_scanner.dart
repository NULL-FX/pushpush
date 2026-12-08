import 'dart:convert';
import 'dart:io';

import '../../domain/entities/garage_entities.dart';
import 'import_router.dart';
import 'parser_support.dart';

/// 本地游戏数据源（AC / ACC / LMU）。
class LocalGameSource {
  const LocalGameSource({
    required this.game,
    required this.label,
    required this.directory,
    required this.exists,
    required this.fileCount,
  });

  final String game;
  final String label;

  /// 实际使用的目录（多个候选项中第一个存在的）。
  final String? directory;
  final bool exists;
  final int fileCount;

  String get statusText {
    if (!exists) return '未找到默认目录';
    if (fileCount == 0) return '目录存在，但没有可导入的成绩文件';
    return '发现 $fileCount 个成绩文件';
  }
}

/// 本地扫描结果：数据源概况 + 合并后的导入预览。
class LocalGameScan {
  const LocalGameScan({
    required this.sources,
    required this.preview,
    this.notes = const [],
  });

  final List<LocalGameSource> sources;
  final ImportPreview preview;
  final List<String> notes;

  bool get hasSessions => preview.sessions.isNotEmpty;
}

/// 单车使用统计。
class CarUsage {
  const CarUsage({
    required this.car,
    required this.sessions,
    required this.laps,
    this.distanceKm = 0,
    this.carId,
  });

  final String car;
  final int sessions;
  final int laps;

  /// 该车型累计里程（真实里程优先，缺失时按圈数估算）。
  final double distanceKm;

  /// 车型在游戏内的 ID（用于定位本地车辆资源文件）。
  final String? carId;
}

/// 调教文件。
class SetupInfo {
  const SetupInfo({required this.name, required this.car, required this.path});

  final String name;
  final String? car;
  final String path;
}

/// 一条可展示的比赛记录摘要。
class SessionDigest {
  const SessionDigest({
    required this.game,
    required this.trackName,
    required this.carName,
    required this.sessionType,
    required this.startedAt,
    required this.laps,
    this.bestLapMs,
  });

  final String game;
  final String trackName;
  final String carName;
  final String sessionType;
  final DateTime startedAt;
  final int laps;
  final int? bestLapMs;

  String get sessionTypeLabel => switch (sessionType) {
    'practice' => '练习',
    'qualifying' => '排位',
    'race' => '正赛',
    _ => '其他',
  };
}

/// 单条赛道的累计使用情况。
class TrackUsage {
  const TrackUsage({
    required this.track,
    required this.sessions,
    required this.laps,
    required this.distanceKm,
    this.bestLapMs,
  });

  final String track;
  final int sessions;
  final int laps;
  final double distanceKm;
  final int? bestLapMs;
}

/// 游戏根目录扫描报告：比赛、圈数、里程估算、车辆使用与调教文件。
class GameRootReport {
  const GameRootReport({
    required this.root,
    required this.game,
    required this.sessionCount,
    required this.raceCount,
    required this.qualifyingCount,
    required this.practiceCount,
    required this.totalLaps,
    required this.distanceKm,
    required this.unknownTracks,
    required this.cars,
    required this.setups,
    this.dataDirectory,
    this.playerName,
    this.bestLapMs,
    this.recentSessions = const [],
    this.trackStats = const [],
    this.simhubSessions = 0,
    this.fileSessions = 0,
    this.cmSessions = 0,
  });

  final String root;
  final String? game;
  final int sessionCount;
  final int raceCount;
  final int qualifyingCount;
  final int practiceCount;
  final int totalLaps;

  /// 按收录的赛道长度估算的里程（未知赛道不计入）。
  final double distanceKm;
  final Set<String> unknownTracks;
  final List<CarUsage> cars;
  final List<SetupInfo> setups;

  /// 实际读取的成绩目录（用于诊断）。
  final String? dataDirectory;
  final String? playerName;
  final int? bestLapMs;
  final List<SessionDigest> recentSessions;

  /// 按赛道汇总的场次、圈数与里程（首页里程赛道表使用）。
  final List<TrackUsage> trackStats;

  /// 来自历史录制的场次数（字段名保留以兼容旧数据）。
  final int simhubSessions;

  /// 来自本地成绩文件的场次数。
  final int fileSessions;

  /// 来自 Content Manager 统计的场次数。
  final int cmSessions;

  String get gameLabel => switch (game) {
    'AC' => '神力科莎（Assetto Corsa）',
    'ACC' => '神力科莎 竞速版（ACC）',
    'LMU' => '勒芒（Le Mans Ultimate）',
    _ => '未识别的游戏',
  };

  bool get hasData => sessionCount > 0 || setups.isNotEmpty;
}

/// 扫描本机 AC / ACC / LMU 的成绩目录，解析后可复用现有导入流程。
class LocalGameScanner {
  LocalGameScanner({
    this.maxFilesPerSource = 150,
    this.documentsDirsOverride,
    this.steamLibrariesOverride,
  });

  final int maxFilesPerSource;

  /// 测试时用于替换真实「文档」目录，避免读取本机数据。
  final List<String>? documentsDirsOverride;

  /// 测试时用于替换 Steam 库目录。
  final List<String>? steamLibrariesOverride;

  static const _setupExtensions = {'.ini', '.json', '.svm'};
  static const _maxFileBytes = 40 * 1024 * 1024;
  static const _skipFileNames = {'warnings.json'};

  List<String>? _documentsCache;
  List<String>? _steamLibrariesCache;
  final Map<String, _TrackMeta?> _acTrackCache = {};

  Future<LocalGameScan> scan({List<String> extraDirectories = const []}) async {
    if (!Platform.isWindows) {
      return const LocalGameScan(
        sources: [],
        preview: ImportPreview(format: 'local_scan'),
        notes: ['本地扫描目前仅支持 Windows'],
      );
    }

    final router = ImportRouter();
    final sources = <LocalGameSource>[];
    final sessions = <GameSessionDraft>[];
    final warnings = <String>[];
    final errors = <ImportIssue>[];
    final notes = <String>[];

    for (final candidate in await _candidates()) {
      final directory = _firstExisting(candidate.directories);
      final files = directory == null
          ? <File>[]
          : await _collectFiles(directory, game: candidate.game);
      sources.add(
        LocalGameSource(
          game: candidate.game,
          label: candidate.label,
          directory: directory,
          exists: directory != null,
          fileCount: files.length,
        ),
      );
      if (files.isNotEmpty) {
        await _parseFiles(
          files,
          router,
          sessions,
          warnings,
          errors,
          game: candidate.game,
          playerName: await _playerName(candidate.game, null),
        );
      }
    }

    // 用户手动选择的游戏根目录（或成绩目录），自动识别游戏类型。
    for (final extra in extraDirectories) {
      final exists = Directory(extra).existsSync();
      final game = exists ? _detectGame(extra) : null;
      final directories = exists
          ? await _dataDirectories(extra, game)
          : const <String>[];
      final files = <File>[];
      for (final directory in directories) {
        files.addAll(await _collectFiles(directory, game: game));
      }
      if (files.isEmpty && exists) {
        files.addAll(await _collectFiles(extra, game: game));
      }
      final name = _baseName(extra);
      sources.add(
        LocalGameSource(
          game: game ?? '自定义',
          label: switch (game) {
            'AC' => 'Assetto Corsa（所选目录）',
            'ACC' => 'Assetto Corsa Competizione（所选目录）',
            'LMU' => 'Le Mans Ultimate（所选目录）',
            _ => name.isEmpty ? extra : name,
          },
          directory: directories.isEmpty ? extra : directories.first,
          exists: exists,
          fileCount: files.length,
        ),
      );
      if (files.isNotEmpty) {
        await _parseFiles(
          files,
          router,
          sessions,
          warnings,
          errors,
          game: game,
          root: extra,
          playerName: await _playerName(game, extra),
        );
      }
    }

    // ACC 成绩文件不含赛道名，用菜单配置的当前赛季赛道兜底。
    String? accTrack;
    for (var i = 0; i < sessions.length; i++) {
      final draft = sessions[i];
      if (draft.game != 'ACC') continue;
      if (draft.trackName != '未知赛道' && draft.trackName.trim().isNotEmpty) {
        continue;
      }
      accTrack ??= await _accTrackName();
      final track = accTrack;
      if (track == null || track.trim().isEmpty) continue;
      final lengthKm = trackLengthKmOf(track);
      sessions[i] = draft.withTrack(
        track,
        trackLengthM: lengthKm == null ? null : lengthKm * 1000,
      );
    }

    if (sessions.isEmpty) {
      notes.add('没有可导入的成绩。可在对应游戏中跑完一场比赛，或手动选择文件导入。');
    }

    return LocalGameScan(
      sources: sources,
      preview: ImportPreview(
        format: '本地扫描',
        sessions: sessions,
        warnings: warnings,
        errors: errors,
      ),
      notes: notes,
    );
  }

  /// 读取指定游戏根目录的全部成绩草稿，供自动入库与交叉校验使用。
  ///
  /// 与 [inspectRoot] 使用同一套目录识别与文件解析逻辑，但不做汇总统计。
  Future<List<GameSessionDraft>> scanDrafts(
    String root, {
    String? gameHint,
    String? playerName,
  }) async {
    if (!Platform.isWindows) return const [];
    if (!Directory(root).existsSync()) return const [];

    final game = _detectGame(root) ?? gameHint;
    final directories = await _dataDirectories(root, game);
    final resolvedPlayer = playerName ?? await _playerName(game, root);
    final router = ImportRouter();
    final sessions = <GameSessionDraft>[];
    final warnings = <String>[];
    final errors = <ImportIssue>[];

    for (final directory in directories) {
      final files = await _collectFiles(directory, game: game);
      if (files.isEmpty) continue;
      await _parseFiles(
        files,
        router,
        sessions,
        warnings,
        errors,
        game: game,
        root: root,
        playerName: resolvedPlayer,
      );
    }
    return sessions;
  }

  /// 读取玩家选择的游戏根目录：自动识别游戏，统计比赛、圈数、里程、
  /// 车辆使用，并收集调教文件。玩家已指定 [gameHint] 时优先采用。
  Future<GameRootReport> inspectRoot(
    String root, {
    String? gameHint,
    String? playerName,
  }) async {
    if (!Platform.isWindows) {
      return GameRootReport(
        root: root,
        game: null,
        sessionCount: 0,
        raceCount: 0,
        qualifyingCount: 0,
        practiceCount: 0,
        totalLaps: 0,
        distanceKm: 0,
        unknownTracks: const {},
        cars: const [],
        setups: const [],
      );
    }

    final exists = Directory(root).existsSync();
    final game = (exists ? _detectGame(root) : null) ?? gameHint;
    final directories = exists
        ? await _dataDirectories(root, game)
        : const <String>[];
    final resolvedPlayer = playerName ?? await _playerName(game, root);
    final accTrack = game == 'ACC' ? await _accTrackName() : null;

    final router = ImportRouter();
    final sessions = <GameSessionDraft>[];
    final warnings = <String>[];
    final errors = <ImportIssue>[];
    String? dataDirectory;

    for (final directory in directories) {
      final files = await _collectFiles(directory, game: game);
      if (files.isEmpty) continue;
      dataDirectory ??= directory;
      await _parseFiles(
        files,
        router,
        sessions,
        warnings,
        errors,
        game: game,
        root: root,
        playerName: resolvedPlayer,
      );
    }

    var totalLaps = 0;
    var distanceKm = 0.0;
    final unknownTracks = <String>{};
    final typeCounts = <String, int>{};
    final carSessions = <String, int>{};
    final carLaps = <String, int>{};
    final trackSessions = <String, int>{};
    final trackLaps = <String, int>{};
    final trackDistance = <String, double>{};
    final trackBest = <String, int>{};
    final digests = <SessionDigest>[];
    int? bestLapMs;

    for (final session in sessions) {
      final laps =
          session.lapCount ?? session.laps.where((lap) => lap.isValid).length;
      totalLaps += laps;
      typeCounts[session.sessionType] =
          (typeCounts[session.sessionType] ?? 0) + 1;
      carSessions[session.carName] = (carSessions[session.carName] ?? 0) + 1;
      carLaps[session.carName] = (carLaps[session.carName] ?? 0) + laps;

      var trackName = session.trackName;
      var lengthM = session.trackLengthM;
      if (game == 'ACC' && trackName == '未知赛道' && accTrack != null) {
        trackName = accTrack;
      }
      if (game == 'AC' && lengthM == null) {
        final meta = _acTrackMeta(root, session.trackName);
        if (meta != null) {
          lengthM = meta.lengthM;
          trackName = meta.name ?? trackName;
        }
      }
      lengthM ??= trackLengthKmOf(trackName) == null
          ? null
          : trackLengthKmOf(trackName)! * 1000;

      if (lengthM == null) {
        unknownTracks.add(trackName);
      } else {
        distanceKm += lengthM / 1000 * laps;
      }

      final best = session.bestLapMs;
      if (best != null && (bestLapMs == null || best < bestLapMs)) {
        bestLapMs = best;
      }

      trackSessions[trackName] = (trackSessions[trackName] ?? 0) + 1;
      trackLaps[trackName] = (trackLaps[trackName] ?? 0) + laps;
      if (lengthM != null) {
        trackDistance[trackName] =
            (trackDistance[trackName] ?? 0) + lengthM / 1000 * laps;
      }
      if (best != null) {
        final current = trackBest[trackName];
        if (current == null || best < current) trackBest[trackName] = best;
      }
      digests.add(
        SessionDigest(
          game: game ?? session.game,
          trackName: trackName,
          carName: session.carName,
          sessionType: session.sessionType,
          startedAt: session.startedAt,
          laps: laps,
          bestLapMs: best,
        ),
      );
    }

    final cars =
        [
          for (final entry in carSessions.entries)
            CarUsage(
              car: entry.key,
              sessions: entry.value,
              laps: carLaps[entry.key] ?? 0,
            ),
        ]..sort((a, b) {
          final bySessions = b.sessions.compareTo(a.sessions);
          return bySessions != 0 ? bySessions : b.laps.compareTo(a.laps);
        });

    digests.sort((a, b) => b.startedAt.compareTo(a.startedAt));

    final trackStats =
        [
          for (final entry in trackSessions.entries)
            TrackUsage(
              track: entry.key,
              sessions: entry.value,
              laps: trackLaps[entry.key] ?? 0,
              distanceKm: trackDistance[entry.key] ?? 0,
              bestLapMs: trackBest[entry.key],
            ),
        ]..sort((a, b) {
          final byDistance = b.distanceKm.compareTo(a.distanceKm);
          return byDistance != 0 ? byDistance : b.laps.compareTo(a.laps);
        });

    return GameRootReport(
      root: root,
      game: game,
      sessionCount: sessions.length,
      raceCount: typeCounts['race'] ?? 0,
      qualifyingCount: typeCounts['qualifying'] ?? 0,
      practiceCount: typeCounts['practice'] ?? 0,
      totalLaps: totalLaps,
      distanceKm: distanceKm,
      unknownTracks: unknownTracks,
      cars: cars,
      setups: await _collectSetups(root, game),
      dataDirectory: dataDirectory,
      playerName: resolvedPlayer,
      bestLapMs: bestLapMs,
      recentSessions: digests.take(10).toList(),
      trackStats: trackStats,
    );
  }

  /// 通过目录名、可执行文件与特征目录识别用户选择的是哪款游戏。
  String? _detectGame(String root) {
    final lower = root.toLowerCase();

    bool has(String relative) {
      final path = '$root\\${relative.replaceAll('/', '\\')}';
      return File(path).existsSync() || Directory(path).existsSync();
    }

    if (lower.contains('competizione') || has('AC2.exe')) return 'ACC';
    if (lower.contains('le mans ultimate') ||
        has('Le Mans Ultimate.exe') ||
        has('UserData/Log')) {
      return 'LMU';
    }
    if (lower.contains('assettocorsa') ||
        has('assettocorsa.exe') ||
        has('AssettoCorsa.exe') ||
        has('content/tracks')) {
      return 'AC';
    }
    return null;
  }

  /// 已识别游戏时使用其真实成绩目录，避免对整个安装目录递归。
  Future<List<String>> _dataDirectories(String root, String? game) async {
    final documents = await _documentsDirs();
    switch (game) {
      case 'AC':
        return [
          for (final dir in documents) '$dir\\Assetto Corsa\\out',
          '$root\\out',
          '$root\\results',
        ];
      case 'ACC':
        return [
          for (final dir in documents) '$dir\\Assetto Corsa Competizione\\Results',
          '$root\\Results',
          '$root\\results',
        ];
      case 'LMU':
        return ['$root\\UserData\\Log\\Results', '$root\\UserData\\Log'];
      default:
        return [
          for (final dir in documents) '$dir\\Assetto Corsa\\out',
          for (final dir in documents)
            '$dir\\Assetto Corsa Competizione\\Results',
          '$root\\UserData\\Log\\Results',
          '$root\\out',
          '$root\\Results',
          '$root\\results',
          root,
        ];
    }
  }

  /// 读取玩家名：AC 用 `cfg/race.ini`，ACC 用 `Config/account.json`，
  /// LMU 用根目录下的 `UserData/Player/Settings.JSON`。
  Future<String?> _playerName(String? game, String? root) async {
    final documents = await _documentsDirs();
    try {
      switch (game) {
        case 'AC':
          for (final dir in documents) {
            final file = File('$dir\\Assetto Corsa\\cfg\\race.ini');
            if (!file.existsSync()) continue;
            final text = decodeTextBytes(await file.readAsBytes());
            final match = RegExp(
              r'^\s*DRIVER_NAME\s*=\s*(.+)$',
              multiLine: true,
            ).firstMatch(text);
            final name = match?.group(1)?.trim();
            if (name != null && name.isNotEmpty) return name;
          }
          return null;
        case 'ACC':
          for (final dir in documents) {
            final file = File(
              '$dir\\Assetto Corsa Competizione\\Config\\account.json',
            );
            if (!file.existsSync()) continue;
            final decoded = jsonDecode(decodeTextBytes(await file.readAsBytes()));
            if (decoded is! Map) continue;
            final first = decoded['firstName']?.toString().trim() ?? '';
            final last = decoded['lastName']?.toString().trim() ?? '';
            final full = [first, last].where((part) => part.isNotEmpty).join(' ');
            if (full.isNotEmpty) return full;
          }
          return null;
        case 'LMU':
          if (root == null) return null;
          for (final fileName in const ['Settings.JSON', 'Settings.json']) {
            final file = File('$root\\UserData\\Player\\$fileName');
            if (!file.existsSync()) continue;
            final decoded = jsonDecode(decodeTextBytes(await file.readAsBytes()));
            if (decoded is! Map) continue;
            final driver = decoded['DRIVER'];
            final player =
                (driver is Map ? driver['Player Name'] : null) ??
                decoded['Player Name'];
            final name = player?.toString().trim();
            if (name != null && name.isNotEmpty) return name;
          }
          return null;
        default:
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  /// ACC 成绩文件没有赛道名，用菜单配置里当前赛季的赛道兜底。
  Future<String?> _accTrackName() async {
    for (final dir in await _documentsDirs()) {
      final file = File(
        '$dir\\Assetto Corsa Competizione\\Config\\menuSettings.json',
      );
      if (!file.existsSync()) continue;
      try {
        final decoded = jsonDecode(decodeTextBytes(await file.readAsBytes()));
        if (decoded is! Map) continue;
        final tracks = decoded['globalSeasonTrackName'];
        if (tracks is! Map) continue;
        final season = decoded['singlePlayerSeason']?.toString();
        final track = season == null
            ? (tracks.values.isEmpty ? null : tracks.values.first)
            : tracks[season];
        final name = track?.toString().trim();
        if (name != null && name.isNotEmpty) return name;
      } catch (_) {
        // 配置损坏时忽略。
      }
    }
    return null;
  }

  /// 读取 AC 赛道元数据：`content/tracks/<track>/ui/ui_track.json`。
  _TrackMeta? _acTrackMeta(String root, String trackId) {
    if (_acTrackCache.containsKey(trackId)) return _acTrackCache[trackId];
    _TrackMeta? meta;
    try {
      final safe = trackId.replaceAll(RegExp(r'[\\/:*?"<>|]'), '').trim();
      if (safe.isNotEmpty) {
        final file = File('$root\\content\\tracks\\$safe\\ui\\ui_track.json');
        if (file.existsSync()) {
          final decoded = jsonDecode(
            decodeTextBytes(file.readAsBytesSync()),
          );
          if (decoded is Map) {
            meta = _TrackMeta(
              lengthM: _parseTrackLength(decoded['length']?.toString()),
              name: _textOrNull(decoded['name']),
            );
          }
        }
      }
    } catch (_) {
      meta = null;
    }
    _acTrackCache[trackId] = meta;
    return meta;
  }

  /// 收集调教文件：优先游戏根目录内的调教/设置目录，其次文档目录。
  Future<List<SetupInfo>> _collectSetups(String root, String? game) async {
    final documents = await _documentsDirs();
    final directories = <String>{
      if (game == 'AC' || game == null)
        for (final dir in documents) '$dir\\Assetto Corsa\\setups',
      if (game == 'ACC' || game == null)
        for (final dir in documents) '$dir\\Assetto Corsa Competizione\\Setups',
      for (final dir in documents)
        '$dir\\Le Mans Ultimate\\UserData\\Player\\Settings',
      '$root\\UserData\\Player\\Settings',
      '$root\\UserData\\Setups',
      '$root\\setups',
      '$root\\Setups',
    };

    final setups = <SetupInfo>[];
    for (final directory in directories) {
      if (!Directory(directory).existsSync()) continue;
      try {
        await for (final entity in Directory(
          directory,
        ).list(recursive: true, followLinks: false)) {
          if (entity is! File) continue;
          final lower = entity.path.toLowerCase();
          if (!_setupExtensions.any(lower.endsWith)) continue;
          setups.add(
            SetupInfo(
              name: _baseName(entity.path),
              car: _baseName(_parentPath(entity.path)),
              path: entity.path,
            ),
          );
          if (setups.length >= 400) break;
        }
      } catch (_) {
        // 忽略无权限目录。
      }
      if (setups.length >= 400) break;
    }
    return setups;
  }

  /// 常见赛道的单圈长度（km），用于估算里程；未收录的赛道不计入。
  static const Map<String, double> _trackLengths = {
    'monza': 5.793,
    'spa': 7.004,
    'imola': 4.909,
    'mugello': 5.245,
    'silverstone': 5.891,
    'brandshatch': 3.916,
    'zandvoort': 4.259,
    'barcelona': 4.657,
    'catalunya': 4.657,
    'paulricard': 5.842,
    'misano': 4.226,
    'hungaroring': 4.381,
    'nurburgring': 5.148,
    'nordschleife': 20.832,
    'suzuka': 5.807,
    'bathurst': 6.213,
    'mountpanorama': 6.213,
    'lagunaseca': 3.602,
    'kyalami': 4.522,
    'vallelunga': 4.085,
    'donington': 3.185,
    'oultonpark': 4.307,
    'snetterton': 3.0,
    'lemans': 13.626,
    'sebring': 6.019,
    'daytona': 5.729,
    'roadatlanta': 4.088,
    'fuji': 4.563,
    'qatar': 5.419,
    'portimao': 4.653,
    'algarve': 4.653,
    'cota': 5.513,
    'americas': 5.513,
    'indianapolis': 3.925,
    'watkinsglen': 5.552,
    'mosport': 3.957,
    'midohio': 3.634,
    'lasvegas': 6.201,
    // F1 / 现代赛道（AC 的 mod 赛道名通常含这些关键字）
    'miami': 5.412,
    'jeddah': 6.174,
    'lusail': 5.419,
    'yasmarina': 5.281,
    'abudhabi': 5.281,
    'baku': 6.003,
    'marinabay': 5.063,
    'singapore': 5.063,
    'mexico': 4.304,
    'montreal': 4.361,
    'gillesvilleneuve': 4.361,
    'saopaulo': 4.309,
    'istanbul': 5.338,
    'sochi': 5.848,
    // ACC 补充赛道
    'zolder': 4.011,
    'spielberg': 4.318,
    'redbullring': 4.318,
    'sugo': 4.35,
    'valencia': 4.005,
    'ricardotormo': 4.005,
    // LMU 补充赛道
    'bahrain': 5.412,
    'interlagos': 4.309,
    'estoril': 4.182,
    // AC 常见赛道
    'roadamerica': 6.515,
    'vir': 5.263,
    'sonoma': 4.47,
    'tsukuba': 2.045,
  };

  /// 根据赛道名查询已收录的单圈长度（km）；未收录返回 null。
  static double? trackLengthKmOf(String trackName) {
    final key = trackName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (key.isEmpty) return null;
    for (final entry in _trackLengths.entries) {
      if (key.contains(entry.key) || entry.key.contains(key)) {
        return entry.value;
      }
    }
    return null;
  }

  static double? _parseTrackLength(String? raw) {
    final text = (raw ?? '').trim().toLowerCase().replaceAll(',', '.');
    if (text.isEmpty) return null;
    final match = RegExp(r'([\d.]+)\s*(km|m)?').firstMatch(text);
    if (match == null) return null;
    final value = double.tryParse(match.group(1)!);
    if (value == null || value <= 0) return null;
    return switch (match.group(2)) {
      'km' => value * 1000,
      'm' => value,
      _ => value > 1000 ? value : value * 1000,
    };
  }

  static String _parentPath(String path) {
    final index = path.lastIndexOf(RegExp(r'[\\/]'));
    return index <= 0 ? '' : path.substring(0, index);
  }

  Future<void> _parseFiles(
    List<File> files,
    ImportRouter router,
    List<GameSessionDraft> sessions,
    List<String> warnings,
    List<ImportIssue> errors, {
    String? game,
    String? root,
    String? playerName,
  }) async {
    for (final file in files) {
      final name = _baseName(file.path);
      try {
        final stat = await file.stat();
        if (stat.size > _maxFileBytes) {
          warnings.add('$name：文件超过 40MB，已跳过');
          continue;
        }
        final content = decodeTextBytes(await file.readAsBytes());
        final preview = router.parse(
          name,
          content,
          modifiedAt: stat.modified.toUtc(),
          playerName: playerName,
          gameRoot: root,
        );
        sessions.addAll(preview.sessions);
        warnings.addAll(preview.warnings.map((item) => '$name：$item'));
        for (final issue in preview.errors.take(2)) {
          errors.add(
            ImportIssue(code: issue.code, message: '$name：${issue.message}'),
          );
        }
      } catch (error) {
        errors.add(
          ImportIssue(code: 'IMPORT_PARSE', message: '$name：读取失败 $error'),
        );
      }
    }
  }

  /// 各游戏默认成绩目录（小写），用于自动入库时避免与绑定目录重复扫描。
  Future<Set<String>> defaultScanDirectories() async {
    final result = <String>{};
    for (final candidate in await _candidates()) {
      final directory = _firstExisting(candidate.directories);
      if (directory != null) result.add(directory.toLowerCase());
    }
    return result;
  }

  Future<List<_Candidate>> _candidates() async {
    final documents = await _documentsDirs();
    final steamLibraries = await _steamLibraries();

    return [
      _Candidate(
        game: 'AC',
        label: 'Assetto Corsa',
        directories: [
          for (final dir in documents) '$dir\\Assetto Corsa\\out',
        ],
      ),
      _Candidate(
        game: 'ACC',
        label: 'Assetto Corsa Competizione',
        directories: [
          for (final dir in documents)
            '$dir\\Assetto Corsa Competizione\\Results',
        ],
      ),
      _Candidate(
        game: 'LMU',
        label: 'Le Mans Ultimate',
        directories: [
          for (final library in steamLibraries)
            '$library\\steamapps\\common\\Le Mans Ultimate\\UserData\\Log\\Results',
          for (final library in steamLibraries)
            '$library\\steamapps\\common\\Le Mans Ultimate\\UserData\\Log',
        ],
      ),
    ];
  }

  /// 文档目录：优先注册表 `Personal`（兼容本机重定向到 D:\文档），
  /// 只返回真实存在的目录。
  Future<List<String>> _documentsDirs() async {
    final override = documentsDirsOverride;
    if (override != null) return override;
    final cached = _documentsCache;
    if (cached != null) return cached;

    final candidates = <String>[];
    for (final key in const [
      r'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders',
      r'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders',
    ]) {
      final value = await _registryValue(key, 'Personal');
      if (value != null && value.isNotEmpty) {
        candidates.add(_expandEnv(value));
      }
    }

    final profile = Platform.environment['USERPROFILE'];
    final oneDrive = Platform.environment['OneDrive'];
    if (profile != null) candidates.add('$profile\\Documents');
    if (oneDrive != null) candidates.add('$oneDrive\\Documents');
    if (profile != null) candidates.add('$profile\\OneDrive\\Documents');

    final existing = <String>[];
    for (final candidate in candidates) {
      if (existing.any(
        (item) => item.toLowerCase() == candidate.toLowerCase(),
      )) {
        continue;
      }
      if (Directory(candidate).existsSync()) existing.add(candidate);
    }
    final result = existing.isEmpty ? candidates : existing;
    _documentsCache = result;
    return result;
  }

  /// 所有 Steam 库：注册表 `SteamPath` + 常见安装位置 + libraryfolders.vdf。
  Future<List<String>> _steamLibraries() async {
    final override = steamLibrariesOverride;
    if (override != null) return override;
    final cached = _steamLibrariesCache;
    if (cached != null) return cached;

    final roots = <String>{};
    final steamPath = await _registryValue(
      r'HKCU\Software\Valve\Steam',
      'SteamPath',
    );
    if (steamPath != null && steamPath.trim().isNotEmpty) {
      roots.add(_expandEnv(steamPath.trim()).replaceAll('/', '\\'));
    }
    if (Platform.environment['ProgramFiles(x86)'] != null) {
      roots.add('${Platform.environment['ProgramFiles(x86)']}\\Steam');
    }
    if (Platform.environment['ProgramFiles'] != null) {
      roots.add('${Platform.environment['ProgramFiles']}\\Steam');
    }
    for (final drive in const ['C', 'D', 'E', 'F', 'G']) {
      roots.add('$drive:\\Steam');
      roots.add('$drive:\\SteamLibrary');
      roots.add('$drive:\\app\\steam');
      roots.add('$drive:\\Games\\Steam');
    }

    final libraries = <String>{};
    for (final root in roots) {
      if (!Directory(root).existsSync()) continue;
      libraries.add(root);
      libraries.addAll(
        _libraryPathsFromVdf('$root\\steamapps\\libraryfolders.vdf'),
      );
    }
    final result = libraries.toList();
    _steamLibrariesCache = result;
    return result;
  }

  List<String> _libraryPathsFromVdf(String vdfPath) {
    try {
      final file = File(vdfPath);
      if (!file.existsSync()) return const [];
      final text = decodeTextBytes(file.readAsBytesSync());
      return [
        for (final match in RegExp(r'"path"\s+"([^"]+)"').allMatches(text))
          match.group(1)!.replaceAll('\\\\', '\\'),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<String?> _registryValue(String keyPath, String valueName) async {
    try {
      final result = await Process.run('reg', [
        'query',
        keyPath,
        '/v',
        valueName,
      ]);
      if (result.exitCode != 0) return null;
      final text = result.stdout.toString();
      final match = RegExp(
        '${RegExp.escape(valueName)}\\s+REG_\\w+\\s+(.+)',
      ).firstMatch(text);
      return match?.group(1)?.trim();
    } catch (_) {
      return null;
    }
  }

  static String _expandEnv(String value) {
    return value.replaceAllMapped(RegExp(r'%([^%]+)%'), (match) {
      final name = match.group(1)!;
      final expanded = Platform.environment[name];
      if (expanded != null) return expanded;
      // REG_EXPAND_SZ 里常见的 `%USERPROFILE%` 大小写不一致。
      for (final entry in Platform.environment.entries) {
        if (entry.key.toLowerCase() == name.toLowerCase()) return entry.value;
      }
      return match.group(0)!;
    });
  }

  String? _firstExisting(List<String> directories) {
    for (final directory in directories) {
      if (Directory(directory).existsSync()) return directory;
    }
    return null;
  }

  Future<List<File>> _collectFiles(String directory, {String? game}) async {
    if (!Directory(directory).existsSync()) return const [];
    final extensions = switch (game) {
      'AC' || 'ACC' => const {'.json'},
      'LMU' => const {'.xml'},
      _ => const {'.json', '.xml', '.csv'},
    };

    try {
      // 安装目录可能很大，枚举时先限制候选数量，避免长时间占用。
      final entries = <File>[];
      await for (final entity in Directory(
        directory,
      ).list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;
        final name = _baseName(entity.path).toLowerCase();
        if (_skipFileNames.contains(name)) continue;
        if (name.startsWith('batchtemplate')) continue;
        if (name.endsWith('.bak')) continue;
        if (!extensions.any(name.endsWith)) continue;
        // AC 只把 out/race_out.json 当作成绩，避免把 warnings.json 等当成绩。
        if (game == 'AC' && !name.startsWith('race_out')) continue;
        entries.add(entity);
        if (entries.length >= maxFilesPerSource * 8) break;
      }
      final dated = <(File, DateTime)>[];
      for (final file in entries) {
        try {
          dated.add((file, (await file.stat()).modified));
        } catch (_) {
          // 忽略无权限或已被删除的文件。
        }
      }
      dated.sort((a, b) => b.$2.compareTo(a.$2));
      return dated.take(maxFilesPerSource).map((item) => item.$1).toList();
    } catch (_) {
      return const [];
    }
  }

  static String? _textOrNull(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  static String _baseName(String path) => path.split(RegExp(r'[\\/]')).last;
}

class _Candidate {
  const _Candidate({
    required this.game,
    required this.label,
    required this.directories,
  });

  final String game;
  final String label;
  final List<String> directories;
}

class _TrackMeta {
  const _TrackMeta({required this.lengthM, this.name});

  final double? lengthM;
  final String? name;
}

/// 用数据库场次（历史录制 + 文件成绩，已交叉去重）构建首页里程报告。
///
/// 与逐目录扫描相比，这里覆盖历史录制但文件已被覆盖/删除的场次，
/// 因此 AC / ACC 的里程不会再因成绩文件缺失而少算。
List<GameRootReport> buildMileageReports(
  List<GameSession> sessions, {
  Map<String, int> lapCounts = const {},
}) {
  final byGame = <String, List<GameSession>>{};
  for (final session in sessions) {
    byGame.putIfAbsent(session.game, () => []).add(session);
  }
  final reports = [
    for (final entry in byGame.entries)
      _buildMileageReport(entry.key, entry.value, lapCounts),
  ];
  reports.sort((a, b) => b.distanceKm.compareTo(a.distanceKm));
  return reports;
}

/// 跨游戏合并后的车型里程。
class CarMileage {
  CarMileage({
    required this.name,
    required this.key,
    required this.games,
    required this.carIds,
    required this.distanceKm,
    required this.sessions,
    required this.laps,
  });

  final String name;
  final String key;
  final Set<String> games;

  /// 各游戏内的车型 ID（用于读取本地品牌 logo / 车辆缩览图）。
  final Map<String, String> carIds;

  double distanceKm;
  int sessions;
  int laps;
}

/// 汇总各游戏报告中的车型里程，并把不同游戏里的同一车型合并。
///
/// 名称归一化后相同、或短名称被长名称包含（如 `Ferrari 488 Gt3` 与
/// `Ferrari 488 GT3 Evo`）时视为同一车型，保留里程更高的显示名。
List<CarMileage> aggregateCarMileage(List<GameRootReport> reports) {
  final entries = <_CarMileageEntry>[];
  for (final report in reports) {
    final game = report.game ?? '未知';
    for (final car in report.cars) {
      entries.add(
        _CarMileageEntry(
          game: game,
          name: car.car,
          key: _carModelKey(car.car),
          carId: car.carId,
          distanceKm: car.distanceKm,
          sessions: car.sessions,
          laps: car.laps,
        ),
      );
    }
  }
  entries.sort((a, b) {
    final byDistance = b.distanceKm.compareTo(a.distanceKm);
    return byDistance != 0 ? byDistance : b.sessions.compareTo(a.sessions);
  });

  final groups = <CarMileage>[];
  for (final entry in entries) {
    CarMileage? target;
    for (final group in groups) {
      if (_sameCarModel(group.key, entry.key)) {
        target = group;
        break;
      }
    }
    if (target == null) {
      final carId = entry.carId;
      groups.add(
        CarMileage(
          name: entry.name,
          key: entry.key,
          games: {entry.game},
          carIds: {
            if (carId != null && carId.isNotEmpty) entry.game: carId,
          },
          distanceKm: entry.distanceKm,
          sessions: entry.sessions,
          laps: entry.laps,
        ),
      );
    } else {
      target.games.add(entry.game);
      final carId = entry.carId;
      if (carId != null && carId.isNotEmpty) {
        target.carIds.putIfAbsent(entry.game, () => carId);
      }
      target.distanceKm += entry.distanceKm;
      target.sessions += entry.sessions;
      target.laps += entry.laps;
    }
  }
  groups.sort((a, b) {
    final byDistance = b.distanceKm.compareTo(a.distanceKm);
    return byDistance != 0 ? byDistance : b.sessions.compareTo(a.sessions);
  });
  return groups;
}

class _CarMileageEntry {
  const _CarMileageEntry({
    required this.game,
    required this.name,
    required this.key,
    required this.carId,
    required this.distanceKm,
    required this.sessions,
    required this.laps,
  });

  final String game;
  final String name;
  final String key;
  final String? carId;
  final double distanceKm;
  final int sessions;
  final int laps;
}

/// 车型名归一化：忽略大小写、空格与标点；空名称或 `0` 视为未知车型。
String _carModelKey(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed == '0') return '未知车型';
  return trimmed.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\u4e00-\u9fa5]+'), '');
}

/// 同一车型判定：归一化后相同，或较短名称被较长名称包含（至少 8 个字符，
/// 避免 `M4` 这类短名误合并）。
bool _sameCarModel(String a, String b) {
  if (a == b) return true;
  if (a == '未知车型' || b == '未知车型') return false;
  final shorter = a.length <= b.length ? a : b;
  final longer = a.length <= b.length ? b : a;
  return shorter.length >= 8 && longer.contains(shorter);
}

GameRootReport _buildMileageReport(
  String game,
  List<GameSession> sessions,
  Map<String, int> lapCounts,
) {
  var totalLaps = 0;
  var distanceKm = 0.0;
  var raceCount = 0;
  var qualifyingCount = 0;
  var practiceCount = 0;
  var simhubSessions = 0;
  var fileSessions = 0;
  var cmSessions = 0;
  int? bestLapMs;
  final unknownTracks = <String>{};
  final trackAcc = <String, _TrackAcc>{};
  final carAcc = <String, _CarAcc>{};

  for (final session in sessions) {
    final laps = session.lapCount ?? lapCounts[session.id] ?? 0;
    totalLaps += laps;
    if (session.source == 'simhub' || session.source == 'simhub_datastore') {
      simhubSessions++;
    } else if (session.source == 'ac_cm') {
      cmSessions++;
    } else {
      fileSessions++;
    }
    switch (session.sessionType) {
      case 'race':
        raceCount++;
      case 'qualifying':
        qualifyingCount++;
      case 'practice':
        practiceCount++;
    }
    final best = session.bestLapMs;
    if (best != null && best > 0 && (bestLapMs == null || best < bestLapMs)) {
      bestLapMs = best;
    }

    final lengthM = _sessionLengthM(session);
    // 优先使用来源记录的真实里程（Content Manager），否则按 圈数 × 赛道长度 计算。
    final storedDistance = session.distanceM;
    double km = 0;
    if (storedDistance != null && storedDistance > 0) {
      km = storedDistance / 1000;
    } else if (lengthM != null) {
      km = lengthM / 1000 * laps;
    }
    if (km > 0) {
      distanceKm += km;
    } else {
      unknownTracks.add(session.trackName);
    }

    final track = trackAcc.putIfAbsent(
      session.trackName,
      () => _TrackAcc(session.trackName),
    );
    track.sessions++;
    track.laps += laps;
    track.distanceKm += km;
    if (best != null && best > 0 && (track.bestLapMs == null || best < track.bestLapMs!)) {
      track.bestLapMs = best;
    }

    final car = carAcc.putIfAbsent(session.carName, () => _CarAcc(session.carName));
    car.sessions++;
    car.laps += laps;
    car.distanceKm += km;
    if ((car.carId ?? '').isEmpty && (session.carId ?? '').isNotEmpty) {
      car.carId = session.carId;
    }
  }

  final tracks = trackAcc.values.toList()
    ..sort((a, b) => b.distanceKm.compareTo(a.distanceKm));
  final cars = carAcc.values.toList()..sort((a, b) => b.laps.compareTo(a.laps));

  return GameRootReport(
    root: 'database',
    game: game,
    sessionCount: sessions.length,
    raceCount: raceCount,
    qualifyingCount: qualifyingCount,
    practiceCount: practiceCount,
    totalLaps: totalLaps,
    distanceKm: distanceKm,
    unknownTracks: unknownTracks,
    cars: [
      for (final car in cars)
        CarUsage(
          car: car.car,
          sessions: car.sessions,
          laps: car.laps,
          distanceKm: car.distanceKm,
          carId: car.carId,
        ),
    ],
    setups: const [],
    dataDirectory: null,
    bestLapMs: bestLapMs,
    simhubSessions: simhubSessions,
    fileSessions: fileSessions,
    cmSessions: cmSessions,
    trackStats: [
      for (final track in tracks)
        TrackUsage(
          track: track.track,
          sessions: track.sessions,
          laps: track.laps,
          distanceKm: track.distanceKm,
          bestLapMs: track.bestLapMs,
        ),
    ],
  );
}

/// 场次赛道长度：优先入库值，其次内置表，最后用采样速度估算。
int? _sessionLengthM(GameSession session) {
  final stored = session.trackLengthM;
  if (stored != null && stored > 0) return stored;

  final km = LocalGameScanner.trackLengthKmOf(session.trackName);
  if (km != null && km > 0) return (km * 1000).round();

  final lapMs = session.averageLapMs ?? session.bestLapMs;
  final speed = session.avgSpeedKph ?? _estimatedAverageSpeed(session.maxSpeedKph);
  if (lapMs != null && lapMs > 0 && speed != null && speed > 0) {
    // 距离 = 平均速度 × 单圈时间；speed(km/h) × lapMs / 3600 = 米。
    return (speed * lapMs / 3600).round();
  }
  return null;
}

/// 没有均速采样时，按 GT3 常见的「均速 ≈ 最高速 62%」粗估。
double? _estimatedAverageSpeed(double? maxSpeedKph) {
  if (maxSpeedKph == null || maxSpeedKph <= 0) return null;
  return maxSpeedKph * 0.62;
}

class _TrackAcc {
  _TrackAcc(this.track);

  final String track;
  int sessions = 0;
  int laps = 0;
  double distanceKm = 0;
  int? bestLapMs;
}

class _CarAcc {
  _CarAcc(this.car);

  final String car;
  int sessions = 0;
  int laps = 0;
  double distanceKm = 0;
  String? carId;
}
