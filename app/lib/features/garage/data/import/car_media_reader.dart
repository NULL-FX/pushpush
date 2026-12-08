import 'dart:io';

/// 从游戏安装目录直接读取的车辆图片资源。
class CarMedia {
  const CarMedia({this.brandLogo, this.preview});

  /// 品牌 logo 图片的本地路径。
  final String? brandLogo;

  /// 车辆缩览图的本地路径。
  final String? preview;
}

/// 读取车辆品牌 logo 与缩览图文件。
///
/// 目前支持 Assetto Corsa 的松散目录结构：
/// - 品牌 logo：`content\cars\<carId>\ui\badge.png`，缺失时回退 `logo.png`；
/// - 缩览图：`content\cars\<carId>\skins\<皮肤>\preview.jpg`。
///
/// ACC 与 LMU 的车辆资源打包在 `.pak` / `.mas` 内，暂不解析。
class CarMediaReader {
  const CarMediaReader();

  Future<CarMedia?> read({
    required String? gameRoot,
    required String game,
    required String? carId,
  }) async {
    if (gameRoot == null || game.trim().isEmpty) return null;
    if (game.trim().toUpperCase() != 'AC') return null;
    final id = carId?.trim() ?? '';
    if (id.isEmpty || id == '0') return null;

    final carDir = Directory(
      [gameRoot, 'content', 'cars', id].join(Platform.pathSeparator),
    );
    if (!await carDir.exists()) return null;

    final brandLogo = await _firstExisting([
      _join(carDir.path, ['ui', 'badge.png']),
      _join(carDir.path, ['logo.png']),
      _join(carDir.path, ['ui', 'logo.png']),
    ]);
    final preview = await _skinPreview(carDir) ??
        await _firstExisting([
          _join(carDir.path, ['ui', 'preview.jpg']),
          _join(carDir.path, ['ui', 'preview.png']),
          _join(carDir.path, ['preview.jpg']),
        ]);
    if (brandLogo == null && preview == null) return null;
    return CarMedia(brandLogo: brandLogo, preview: preview);
  }

  String _join(String root, List<String> parts) =>
      [root, ...parts].join(Platform.pathSeparator);

  Future<String?> _firstExisting(List<String> paths) async {
    for (final path in paths) {
      if (await File(path).exists()) return path;
    }
    return null;
  }

  /// 优先使用数字命名的默认皮肤（0 / 1 / 2 …）。
  Future<String?> _skinPreview(Directory carDir) async {
    final skinsDir = Directory(_join(carDir.path, ['skins']));
    if (!await skinsDir.exists()) return null;
    final dirs = await skinsDir
        .list()
        .where((entity) => entity is Directory)
        .cast<Directory>()
        .toList();
    int rank(Directory dir) =>
        int.tryParse(dir.path.split(RegExp(r'[\\/]')).last) ?? 9999;
    dirs.sort((a, b) => rank(a).compareTo(rank(b)));
    for (final dir in dirs) {
      final preview = await _firstExisting([
        _join(dir.path, ['preview.jpg']),
        _join(dir.path, ['preview.png']),
      ]);
      if (preview != null) return preview;
    }
    return null;
  }
}
