import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../../domain/entities/telemetry_frame.dart';
import 'telemetry_recorder.dart';

/// 一条录制的元信息（列表展示用，无需加载全部帧）。
class TelemetryRecordInfo {
  const TelemetryRecordInfo({
    required this.name,
    required this.startedAt,
    required this.durationMs,
    required this.frameCount,
    required this.sizeBytes,
    this.game,
    this.trackName,
    this.carName,
    this.sessionType,
    this.complete = false,
  });

  final String name;
  final DateTime startedAt;
  final int durationMs;
  final int frameCount;
  final int sizeBytes;
  final String? game;
  final String? trackName;
  final String? carName;

  /// 场次类型，例如练习 / 排位 / 正赛。
  final String? sessionType;

  /// 是否存在 end 尾行。
  final bool complete;

  /// 是否为内置示例录制（文件名以 `sample-` 开头）。
  bool get isSample => name.startsWith('sample-');
}

/// 一次完整录制：元信息 + 全部帧。
class TelemetryRecording {
  const TelemetryRecording({required this.info, required this.frames});

  final TelemetryRecordInfo info;
  final List<TelemetryFrame> frames;
}

/// 遥测录制文件存储。
///
/// 默认目录为 `getApplicationSupportDirectory()/telemetry/records`；
/// 测试可注入 [baseDir] 直接指定录制目录。
class TelemetryRecordStore {
  TelemetryRecordStore({this.baseDir});

  static const int _tailBytes = 2048;
  static const int _headBytes = 4096;

  /// 注入的录制目录；为 null 时使用应用支持目录。
  final Directory? baseDir;

  /// 返回录制目录，不存在时创建。
  Future<Directory> directory() async {
    final base = baseDir;
    if (base != null) {
      if (!await base.exists()) {
        await base.create(recursive: true);
      }
      return base;
    }
    final support = await getApplicationSupportDirectory();
    final dir = Directory(
      '${support.path}${Platform.pathSeparator}telemetry${Platform.pathSeparator}records',
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// 开始一次新录制：帧先写入 `.pending` 临时文件，本局结束后才生成正式文件。
  Future<TelemetryRecorder> start({
    required TelemetryFrame firstFrame,
    int intervalMs = 50,
  }) async {
    final dir = await directory();
    // 上次异常退出可能留下未完成的临时文件，开新局前清理。
    await _cleanupPending(dir);
    final file = await _uniqueFile(dir, firstFrame.timestamp);
    return TelemetryRecorder(
      file: file,
      firstFrame: firstFrame,
      intervalMs: intervalMs,
    );
  }

  Future<void> _cleanupPending(Directory dir) async {
    await for (final entity in dir.list()) {
      if (entity is! File ||
          !entity.path.toLowerCase().endsWith('.jsonl.pending')) {
        continue;
      }
      try {
        final stat = await entity.stat();
        // 只清理明显过期（异常退出）的临时文件，避免误删正在进行的录制。
        if (DateTime.now().difference(stat.modified) <
            const Duration(minutes: 1)) {
          continue;
        }
        await entity.delete();
      } catch (_) {
        // 删除失败不阻塞新录制。
      }
    }
  }

  /// 列出全部已完成的录制，按开始时间倒序；无效文件与未结束的临时文件自动跳过。
  ///
  /// 历史遗留的一两帧空录制（菜单/回放残留）会在这里被清理掉。
  Future<List<TelemetryRecordInfo>> list() async {
    final dir = await directory();
    final files = await dir
        .list()
        .where(
          (entity) =>
              entity is File && entity.path.toLowerCase().endsWith('.jsonl'),
        )
        .cast<File>()
        .toList();
    final infos = <TelemetryRecordInfo>[];
    for (final file in files) {
      final info = await _readInfo(file);
      if (info == null) continue;
      if (!info.isSample && info.frameCount <= 1) {
        try {
          await file.delete();
        } catch (_) {
          // 删除失败时至少不再展示这条空记录。
        }
        continue;
      }
      infos.add(info);
    }
    infos.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return infos;
  }

  /// 加载一次录制的全部帧；文件不存在或无法解析时返回 null。
  Future<TelemetryRecording?> load(String name) async {
    final file = await _fileFor(name);
    if (file == null || !await file.exists()) return null;

    final lines = await file.readAsLines();
    Map<String, dynamic>? header;
    final frames = <TelemetryFrame>[];
    int? endT;
    int? endFrames;
    var complete = false;

    for (final line in lines) {
      final map = _decodeMap(line);
      if (map == null) continue;
      switch (map['type']) {
        case 'header':
          header ??= map;
          break;
        case 'frame':
          final startedAt = _startedAtOf(header);
          if (startedAt == null) continue;
          final t = _intOf(map['t']) ?? 0;
          final payload = Map<String, dynamic>.from(map)
            ..['timestamp'] = startedAt
                .add(Duration(milliseconds: t))
                .toIso8601String();
          frames.add(TelemetryFrame.fromJson(payload));
          break;
        case 'end':
          endT = _intOf(map['t']);
          endFrames = _intOf(map['frames']);
          complete = true;
          break;
      }
    }

    final startedAt = _startedAtOf(header);
    if (startedAt == null) return null;

    final durationMs =
        endT ??
        (frames.isEmpty
            ? 0
            : frames.last.timestamp.difference(startedAt).inMilliseconds);
    final sizeBytes = await file.length();

    return TelemetryRecording(
      info: TelemetryRecordInfo(
        name: _baseName(file.path),
        startedAt: startedAt,
        durationMs: durationMs,
        frameCount: endFrames ?? frames.length,
        sizeBytes: sizeBytes,
        game: _stringOf(header?['game']),
        trackName: _stringOf(header?['trackName']),
        carName: _stringOf(header?['carName']),
        sessionType: _stringOf(header?['sessionType']),
        complete: complete,
      ),
      frames: frames,
    );
  }

  /// 删除指定录制；文件不存在返回 false。
  Future<bool> delete(String name) async {
    final file = await _fileFor(name);
    if (file == null || !await file.exists()) return false;
    await file.delete();
    return true;
  }

  Future<TelemetryRecordInfo?> _readInfo(File file) async {
    try {
      final size = await file.length();
      if (size == 0) return null;

      final headBytes = await _readRange(
        file,
        0,
        size < _headBytes ? size : _headBytes,
      );
      final headText = utf8.decode(headBytes, allowMalformed: true);
      final firstLine = headText.split('\n').first.trim();
      final header = _decodeMap(firstLine);
      if (header == null || header['type'] != 'header') return null;

      final startedAt = _startedAtOf(header);
      if (startedAt == null) return null;
      final intervalMs = _intOf(header['intervalMs']) ?? 50;

      final tailStart = size > _tailBytes ? size - _tailBytes : 0;
      final tailBytes = await _readRange(file, tailStart, size - tailStart);
      final tailText = utf8.decode(tailBytes, allowMalformed: true);

      int? endT;
      int? endFrames;
      int? lastFrameT;
      var hasEnd = false;
      for (final line in tailText.split('\n')) {
        final map = _decodeMap(line);
        if (map == null) continue;
        switch (map['type']) {
          case 'end':
            hasEnd = true;
            endT = _intOf(map['t']);
            endFrames = _intOf(map['frames']);
            break;
          case 'frame':
            final t = _intOf(map['t']);
            if (t != null) lastFrameT = t;
            break;
        }
      }

      final durationMs = endT ?? lastFrameT ?? 0;
      final frameCount =
          endFrames ??
          (hasEnd ? 0 : _estimateFrameCount(durationMs, intervalMs));

      return TelemetryRecordInfo(
        name: _baseName(file.path),
        startedAt: startedAt,
        durationMs: durationMs,
        frameCount: frameCount,
        sizeBytes: size,
        game: _stringOf(header['game']),
        trackName: _stringOf(header['trackName']),
        carName: _stringOf(header['carName']),
        sessionType: _stringOf(header['sessionType']),
        complete: hasEnd,
      );
    } catch (_) {
      return null;
    }
  }

  /// 无 end 行时按时长与采样间隔估算帧数。
  int _estimateFrameCount(int durationMs, int intervalMs) {
    if (durationMs <= 0) return 0;
    final step = intervalMs > 0 ? intervalMs : 50;
    return durationMs ~/ step + 1;
  }

  Future<File> _uniqueFile(Directory dir, DateTime time) async {
    final base = 'telemetry-${_formatTimestamp(time)}';
    var candidate = File('${dir.path}${Platform.pathSeparator}$base.jsonl');
    var index = 1;
    while (await candidate.exists()) {
      candidate = File(
        '${dir.path}${Platform.pathSeparator}$base-$index.jsonl',
      );
      index++;
    }
    return candidate;
  }

  Future<File?> _fileFor(String name) async {
    final safe = name.trim();
    // 只允许录制目录内的 .jsonl 文件名：同时挡住路径穿越与任意文件读写。
    if (safe.isEmpty ||
        safe == '.' ||
        safe == '..' ||
        safe.contains('/') ||
        safe.contains(r'\') ||
        safe.contains(':') ||
        !safe.toLowerCase().endsWith('.jsonl')) {
      return null;
    }
    final dir = await directory();
    return File('${dir.path}${Platform.pathSeparator}$safe');
  }

  Future<Uint8List> _readRange(File file, int start, int length) async {
    if (length <= 0) return Uint8List(0);
    final raf = await file.open();
    try {
      await raf.setPosition(start);
      return await raf.read(length);
    } finally {
      await raf.close();
    }
  }

  DateTime? _startedAtOf(Map<String, dynamic>? header) {
    if (header == null) return null;
    return DateTime.tryParse(_stringOf(header['startedAt']) ?? '');
  }

  String _formatTimestamp(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${time.year}${two(time.month)}${two(time.day)}-'
        '${two(time.hour)}${two(time.minute)}${two(time.second)}';
  }

  String _baseName(String path) {
    final normalized = path.replaceAll('\\', '/');
    return normalized.split('/').last;
  }
}

Map<String, dynamic>? _decodeMap(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return null;
  try {
    final decoded = jsonDecode(text);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
  } catch (_) {
    return null;
  }
}

int? _intOf(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String? _stringOf(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}
