/// 遥测卡片的可自定义布局：顺序、显隐与列数。
class TelemetryLayout {
  const TelemetryLayout({
    this.order = defaultOrder,
    this.hidden = const <String>{},
    this.columns = 0,
  });

  static const String sessionCard = 'session';
  static const String trackCard = 'track';
  static const String lapCard = 'lap';
  static const String rpmCard = 'rpm';
  static const String pedalsCard = 'pedals';
  static const String steeringCard = 'steering';
  static const String gforceCard = 'gforce';
  static const String tyrePressureCard = 'tyrePressure';
  static const String tyreTempCard = 'tyreTemp';
  static const String tyreWearCard = 'tyreWear';
  static const String fuelCard = 'fuel';

  /// 默认卡片顺序；也是所有合法卡片 ID 的清单。
  static const List<String> defaultOrder = <String>[
    sessionCard,
    trackCard,
    lapCard,
    rpmCard,
    pedalsCard,
    steeringCard,
    gforceCard,
    tyrePressureCard,
    tyreTempCard,
    tyreWearCard,
    fuelCard,
  ];

  /// 卡片标题，供布局编辑器展示。
  static const Map<String, String> titles = <String, String>{
    sessionCard: '场次信息',
    trackCard: '赛道位置',
    lapCard: '圈速',
    rpmCard: '转速',
    pedalsCard: '踏板',
    steeringCard: '方向盘',
    gforceCard: 'G 值',
    tyrePressureCard: '胎压',
    tyreTempCard: '胎温',
    tyreWearCard: '磨损与刹车温度',
    fuelCard: '油量',
  };

  static const TelemetryLayout defaults = TelemetryLayout();

  /// 卡片顺序。
  final List<String> order;

  /// 被隐藏的卡片 ID。
  final Set<String> hidden;

  /// 列数：0 = 按宽度自动，1 = 单列，2 = 双列。
  final int columns;

  /// 清洗持久化数据：去掉未知/重复 ID，并把缺失的卡片补到末尾。
  factory TelemetryLayout.resolve({
    List<String>? order,
    Iterable<String>? hidden,
    int columns = 0,
  }) {
    final resolved = <String>[];
    for (final id in order ?? const <String>[]) {
      if (defaultOrder.contains(id) && !resolved.contains(id)) {
        resolved.add(id);
      }
    }
    for (final id in defaultOrder) {
      if (!resolved.contains(id)) resolved.add(id);
    }
    final hiddenSet = <String>{
      for (final id in hidden ?? const <String>[])
        if (defaultOrder.contains(id)) id,
    };
    return TelemetryLayout(
      order: List<String>.unmodifiable(resolved),
      hidden: Set<String>.unmodifiable(hiddenSet),
      columns: columns < 0 ? 0 : (columns > 2 ? 2 : columns),
    );
  }

  List<String> get visibleCards => <String>[
    for (final id in order)
      if (!hidden.contains(id)) id,
  ];

  bool get hasVisibleCards => visibleCards.isNotEmpty;
}
