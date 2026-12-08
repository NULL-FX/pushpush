/// 赛道图鉴数据：来自 51GT3 赛道数据库的规格与高清赛道图。
///
/// 与 [TrackGuide] 的区别：TrackGuide 侧重逐弯刹车点与调教建议，
/// TrackProfile 侧重赛道本身的规格、位置与赛道图，覆盖范围更广。
class TrackProfile {
  const TrackProfile({
    required this.id,
    required this.name,
    required this.zhName,
    required this.country,
    required this.fiaGrade,
    required this.lengthM,
    required this.elevationM,
    required this.turns,
    required this.location,
    required this.intro,
    required this.mapAsset,
    required this.aliases,
    required this.sourceUrl,
  });

  final String id;

  /// 英文名，例如 Circuit de Spa-Francorchamps。
  final String name;
  final String zhName;
  final String country;

  /// FIA 赛道等级，例如 FIA-1、FIA-2。
  final String fiaGrade;
  final int lengthM;

  /// 赛道落差（米）。
  final double elevationM;
  final int turns;

  /// 赛道所在地。
  final String location;

  /// 简介。
  final String intro;

  /// 本地高清赛道图资源。
  final String mapAsset;

  /// 用于匹配成绩文件与路由参数。
  final List<String> aliases;

  /// 数据来源页面。
  final String sourceUrl;
}
