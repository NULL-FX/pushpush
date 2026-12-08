/// 赛道攻略数据模型。
class TrackGuide {
  const TrackGuide({
    required this.id,
    required this.name,
    required this.zhName,
    required this.country,
    required this.lengthM,
    required this.turns,
    required this.raceFormat,
    required this.lapRecord,
    required this.character,
    required this.aliases,
    required this.corners,
    required this.setups,
  });

  final String id;
  final String name;
  final String zhName;
  final String country;
  final int lengthM;
  final int turns;

  /// 比赛形式，例如「53 圈 · 306.7 km」。
  final String raceFormat;

  /// 赛道纪录（含年份与车手）。
  final String lapRecord;

  /// 赛道特征与整体驾驶思路。
  final String character;

  /// 用于匹配成绩文件中的赛道名。
  final List<String> aliases;

  final List<CornerGuide> corners;
  final List<GameSetupGuide> setups;
}

/// 弯道/路段攻略：刹车点、走线与提示。
class CornerGuide {
  const CornerGuide({
    required this.name,
    required this.zhName,
    required this.brake,
    required this.line,
    required this.tip,
  });

  final String name;
  final String zhName;

  /// 刹车点与挡位。
  final String brake;

  /// 走线描述。
  final String line;

  /// 实战提示（出弯、路肩、超车点等）。
  final String tip;
}

/// 单个游戏的调教建议。
class GameSetupGuide {
  const GameSetupGuide({required this.game, required this.items});

  final String game;
  final List<String> items;
}
