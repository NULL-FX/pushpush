import '../domain/entities/track_guide.dart';

/// 内置赛道攻略：蒙扎、勒芒、银石、斯帕。
///
/// 刹车点为干地、满油、GT3/Hypercar 级别的参考值；
/// 调教建议以「方向 + 范围」给出，实际以车手习惯与赛道温度微调。
const List<TrackGuide> trackGuides = [
  TrackGuide(
    id: 'monza',
    name: 'Monza',
    zhName: '蒙扎',
    country: '意大利',
    lengthM: 5793,
    turns: 11,
    raceFormat: '53 圈 · 306.7 km',
    lapRecord: '1:21.046 · R. Barrichello（2004）',
    character: '全年最低下压力的一条赛道：三条长直道 + 三个重刹车减速弯。圈速来自直线速度和刹车稳定性，机械抓地力与出弯牵引力比空气下压力更重要。',
    aliases: ['monza', '蒙扎'],
    corners: [
      CornerGuide(
        name: 'Variante del Rettifilo',
        zhName: '1-2 号弯 · 第一减速弯',
        brake: '约 330 m 处由 340 km/h 刹至 70 km/h，2 挡。',
        line: '贴左侧进入，第一弯吃满内侧路肩，第二弯延迟入弯、早开油，让车自然甩向外侧。',
        tip: '最容易锁死左前轮的位置。刹车踏板先重后轻，第二弯不要贪内线，出弯速度决定整条直道。',
      ),
      CornerGuide(
        name: 'Curva Grande',
        zhName: '3 号弯 · 大弯',
        brake: '全油门，6 挡。',
        line: '从赛道左侧起弯，保持方向平顺，让车在中段自然回到赛道中间。',
        tip: '低下压力设定下这里会有轻微侧滑，不要突然补油，方向修正越小越好。',
      ),
      CornerGuide(
        name: 'Variante della Roggia',
        zhName: '4-5 号弯 · 罗吉亚减速弯',
        brake: '约 150 m 处由 300 km/h 刹至 110 km/h，3 挡。',
        line: '沿右侧路肩进弯，切过两个弯的内侧路肩，第二弯提前回正方向准备出弯。',
        tip: '内侧“香肠路肩”会弹起车身，尽量只压平路肩；出弯牵引力影响 Lesmo 前的速度。',
      ),
      CornerGuide(
        name: 'Lesmo 1',
        zhName: '6 号弯 · 第一莱斯科',
        brake: '约 120 m 处由 280 km/h 刹至 140 km/h，4 挡。',
        line: '晚入弯、贴内侧，弯心后让车向外漂，为 Lesmo 2 留出赛道宽度。',
        tip: '不要过早切内，出弯若被推向草地会损失整段。',
      ),
      CornerGuide(
        name: 'Lesmo 2',
        zhName: '7 号弯 · 第二莱斯科',
        brake: '约 80 m 处轻刹，4 挡。',
        line: '中速右弯，弯心后立即开油，利用外侧路肩出弯。',
        tip: '出弯路肩可以吃，但不要在路肩上开油，容易失去牵引力。',
      ),
      CornerGuide(
        name: 'Ascari',
        zhName: '8-10 号弯 · 阿斯卡里',
        brake: '约 120 m 处由 320 km/h 刹至 150 km/h，4 挡。',
        line: '第一弯晚入弯，第二弯吃路肩，第三弯提前开油冲上后方大直道。',
        tip: '连续三个弯要“舍第一弯换第三弯”，最后一段的出弯速度直接决定直道末速。',
      ),
      CornerGuide(
        name: 'Parabolica',
        zhName: '11 号弯 · 抛物线弯',
        brake: '约 180 m 处由 330 km/h 刹至 160 km/h，5 挡。',
        line: '提前入弯，保持稳定油门，弯心后逐步加深油门，最终用尽外侧路肩出弯。',
        tip: '最常见的失误是入弯太晚导致出弯无路肩可用。跟车时这里是最好的超车点之一。',
      ),
    ],
    setups: [
      GameSetupGuide(
        game: 'ACC',
        items: [
          '空气动力：前后翼最低（1-2 档），牺牲弯中抓地换直线速度。',
          '刹车：前刹车盘 4-5 档散热，刹车平衡 56%-57%，避免第一弯锁死左前。',
          '悬挂：前弹簧偏硬、后弹簧偏软，帮助重刹稳定与出弯牵引。',
          '差速器：预载低，出弯更顺；TC 1-2 档，防止减速弯出弯打滑。',
          '胎压：干地热胎 27.5-28.0 psi，路肩较多可略低 0.2。',
        ],
      ),
      GameSetupGuide(
        game: 'Assetto Corsa',
        items: [
          '使用低阻套件，翼片角度接近最小值，齿比按尾速拉长。',
          '刹车平衡略偏前，ABS 介入不要太积极，保留重刹时的转向。',
          '防倾杆前硬后软，减速弯中车头响应更快。',
        ],
      ),
      GameSetupGuide(
        game: 'Le Mans Ultimate',
        items: [
          'Hypercar/LMP2 均使用最低阻力套件，尾翼角度最小。',
          '刹车导管开大，三个重刹区温度压力很大。',
          '能量部署优先出弯与两条长直道，不要在 Ascari 中段浪费。',
        ],
      ),
      GameSetupGuide(
        game: 'iRacing',
        items: [
          'GT3：最低下压力、软前簧，刹车偏前 1%-2%。',
          '注意第一弯冷胎锁死，出场圈先做两次重刹预热。',
        ],
      ),
    ],
  ),
  TrackGuide(
    id: 'lemans',
    name: 'Le Mans',
    zhName: '勒芒',
    country: '法国',
    lengthM: 13626,
    turns: 38,
    raceFormat: '24 小时耐力赛 · 单圈 13.626 km',
    lapRecord: '3:17.297 · 小林可梦伟（2017）',
    character: '世界最长的封闭赛道之一，单圈近 70% 是全油门。穆尔桑直道要求极低阻力，减速弯和保时捷弯又要求稳定与路肩容忍度。夜晚与交通是勒芒独有的难点。',
    aliases: ['lemans', 'le mans', 'lasarthe', 'sarthe', '勒芒'],
    corners: [
      CornerGuide(
        name: 'Dunlop Chicane',
        zhName: '邓禄普减速弯',
        brake: '约 120 m 处由 300 km/h 刹至 90 km/h，2 挡。',
        line: '右侧晚入弯，切过第一弯内侧，第二弯早开油进入 Esses。',
        tip: '开场第一脚重刹，冷胎冷刹车最容易冲出去，出场圈先建立刹车温度。',
      ),
      CornerGuide(
        name: 'Esses / Tertre Rouge',
        zhName: 'S 弯至红土弯',
        brake: 'S 弯基本全油门；Tertre Rouge 约 100 m 处刹至 130 km/h，4 挡。',
        line: 'S 弯保持方向平顺，Tertre Rouge 晚入弯，出弯立刻贴右侧进入穆尔桑直道。',
        tip: 'Tertre Rouge 出弯决定穆尔桑直道初速，宁可慢入也要保证出弯线路。',
      ),
      CornerGuide(
        name: 'Mulsanne Chicanes',
        zhName: '穆尔桑直道减速弯',
        brake: '约 320 km/h 刹至 90 km/h，2 挡。',
        line: '直道末端贴右，第一弯切内，第二弯延迟入弯、早开油。',
        tip: '两处减速弯路肩高且硬，压路肩会弹车；夜间刹车点参照物更少，提前 5-10 m 更稳。',
      ),
      CornerGuide(
        name: 'Mulsanne Corner',
        zhName: '穆尔桑弯',
        brake: '约 200 m 处由 330 km/h 刹至 80 km/h，2 挡。',
        line: '贴左侧重刹，晚入弯、早出弯，右侧路肩可用。',
        tip: '最容易刹车爆死的低速弯之一，ABS/刹车平衡要保守。',
      ),
      CornerGuide(
        name: 'Indianapolis / Arnage',
        zhName: '印第安纳波利斯 / 阿纳日',
        brake: 'Indianapolis 约 150 m 处刹至 110 km/h，3 挡；Arnage 刹至 70 km/h，1 挡。',
        line: 'Indianapolis 右-左手连弯，吃内线路肩；Arnage 是全圈最慢弯，耐心等车头。',
        tip: 'Arnage 出弯后是短直道，出弯牵引力比入弯速度更值钱。',
      ),
      CornerGuide(
        name: 'Porsche Curves',
        zhName: '保时捷弯群',
        brake: '中高速连续右-左-右，5-4 挡，多数只需松油。',
        line: '保持平顺，第一弯贴右侧，连续弯中不要过度切内，出弯贴左侧准备 Ford 减速弯。',
        tip: '低速赛车会让这里的线路变形，超越前先确认对方出弯速度。',
      ),
      CornerGuide(
        name: 'Ford Chicane',
        zhName: '福特减速弯',
        brake: '约 100 m 处刹至 90 km/h，2 挡。',
        line: '右侧入弯，吃两个内侧路肩，出弯贴近维修区墙完成计圈。',
        tip: '计时线就在出弯处，最后一脚油门决定整圈成绩。',
      ),
    ],
    setups: [
      GameSetupGuide(
        game: 'Le Mans Ultimate',
        items: [
          '空气动力：最低阻力套件，尾翼角度最小，穆尔桑直道尾速优先。',
          '齿比：按最高尾速拉长，减速弯用 2 挡，避免 1 挡打滑。',
          '悬挂：前后防倾杆偏硬，保证 300 km/h 以上的高速稳定性。',
          '刹车：导管开大，刹车平衡略偏前；夜间前后温度差更明显。',
          '能量：穆尔桑直道与保时捷弯前出弯优先部署。',
        ],
      ),
      GameSetupGuide(
        game: 'ACC / Assetto Corsa',
        items: [
          '勒芒为 MOD/特殊赛事时同样遵循“最低阻力 + 长齿比”原则。',
          '减速弯路肩较高，弹簧不要过软，避免底板托底。',
          '夜间比赛提高大灯亮度与刹车参考点记忆，减少临场找点。',
        ],
      ),
      GameSetupGuide(
        game: 'iRacing',
        items: [
          '关闭过多 TC，长直道需要干净的出弯牵引。',
          '耐力赛注意燃油与刹车磨损，刹车导管比短距离赛开大 1 档。',
        ],
      ),
    ],
  ),
  TrackGuide(
    id: 'silverstone',
    name: 'Silverstone',
    zhName: '银石',
    country: '英国',
    lengthM: 5891,
    turns: 18,
    raceFormat: '52 圈 · 306.3 km',
    lapRecord: '1:27.097 · M. Verstappen（2020）',
    character: '高速流畅的弯群赛道，玛格特斯-贝克特斯-查佩尔连续弯需要稳定的中高下压力与平顺的转向输入。天气变化快，干湿两种设定都很重要。',
    aliases: ['silverstone', '银石'],
    corners: [
      CornerGuide(
        name: 'Abbey / Farm Curve',
        zhName: '修道院弯 / 农场弯',
        brake: '全油门，6-7 挡，湿地轻抬油门。',
        line: '从右侧进入 Abbey 左弯，利用整个赛道宽度，Farm 弯保持左侧。',
        tip: '起步第一圈轮胎未热时不要勉强全油，轻抬即可。',
      ),
      CornerGuide(
        name: 'Village / The Loop',
        zhName: '村庄弯 / 环路弯',
        brake: '约 150 m 处由 300 km/h 刹至 90 km/h，2 挡。',
        line: '右弯晚入弯，紧接着 1 挡左 hairpin，弯心后立即回正。',
        tip: 'The Loop 全圈最慢，出弯牵引力决定惠灵顿直道，别贪入弯。',
      ),
      CornerGuide(
        name: 'Aintree / Brooklands / Luffield',
        zhName: '安特里 / 布鲁克兰 / 拉菲尔德',
        brake: 'Brooklands 约 120 m 处刹至 110 km/h，3 挡；Luffield 2 挡。',
        line: 'Aintree 全油过渡，Brooklands 长左弯晚入弯，Luffield 贴内等待出弯。',
        tip: '这一组弯要“慢进快出”，为 Woodcote 与整条直道储备速度。',
      ),
      CornerGuide(
        name: 'Copse',
        zhName: '科普斯弯',
        brake: '约 100 m 处由 300 km/h 刹至 160 km/h，5 挡。',
        line: '右侧快速入弯，弯心轻贴内侧，出弯直接吃到外侧路肩。',
        tip: '看似简单但非常考验入弯精度，早 5 m 刹车就会损失大量出弯速度。',
      ),
      CornerGuide(
        name: 'Maggotts / Becketts / Chapel',
        zhName: '玛格特斯-贝克特斯-查佩尔',
        brake: 'Maggotts 松油，5-6 挡；Becketts 降到 4 挡；Chapel 全油。',
        line: '连续左右改变方向，第一段贴右侧，第二段切内，最后一段自然放向外侧。',
        tip: '全圈技术含量最高的一段：方向越少越快，压路肩要果断但不吃“香肠”。',
      ),
      CornerGuide(
        name: 'Stowe / Vale / Club',
        zhName: '斯托 / 谷弯 / 俱乐部弯',
        brake: 'Stowe 约 120 m 处刹至 140 km/h，4 挡；Vale 重刹至 90 km/h，2 挡。',
        line: 'Stowe 晚入弯，Vale 贴右侧重刹，Club 右-左连续弯出弯贴外侧。',
        tip: 'Club 出弯就是计时线，最后一脚油门要干净，避免出弯推头。',
      ),
    ],
    setups: [
      GameSetupGuide(
        game: 'ACC',
        items: [
          '空气动力：中高下压力（尾翼 6-8），连续弯群需要前轴信心。',
          '悬挂：前后偏软以吸收路肩，防倾杆中等，保持方向变化响应。',
          '刹车：平衡 55%-56%，Copse 与 Stowe 需要稳定的入弯姿态。',
          '胎压：27.8-28.2 psi，长距离注意左前胎温。',
        ],
      ),
      GameSetupGuide(
        game: 'Assetto Corsa',
        items: [
          '中高下压力，前翼略大以改善 Maggotts 入弯。',
          '湿地设定提高下压力并软化悬挂，银石雨天抓地变化非常快。',
        ],
      ),
      GameSetupGuide(
        game: 'iRacing',
        items: [
          'GT3 使用中高下压力套件，TC 适中，出 Club 不要急开油。',
          '长距离注意左前轮磨损，刹车平衡可后移 0.5% 分担前轴。',
        ],
      ),
    ],
  ),
  TrackGuide(
    id: 'spa',
    name: 'Spa-Francorchamps',
    zhName: '斯帕-弗朗科尔尚',
    country: '比利时',
    lengthM: 7004,
    turns: 19,
    raceFormat: '44 圈 · 308.2 km',
    lapRecord: '1:46.286 · V. Bottas（2018）',
    character: '高低落差与高速弯结合，中低下压力是主流选择。Eau Rouge 到 Raidillon 的上坡、Pouhon 的双左弯和 Blanchimont 的高速弯最考验信心；山区天气经常一半干一半湿。',
    aliases: ['spa', 'spafrancorchamps', 'francorchamps', '斯帕'],
    corners: [
      CornerGuide(
        name: 'La Source',
        zhName: '拉索斯弯',
        brake: '约 150 m 处由 300 km/h 刹至 70 km/h，1-2 挡。',
        line: '右侧重刹，贴内侧路肩，出弯立即向外放，为 Eau Rouge 摆正车身。',
        tip: '发车与第一圈最容易追尾的位置，出弯路肩湿滑时不要压。',
      ),
      CornerGuide(
        name: 'Eau Rouge / Raidillon',
        zhName: '红水河 / 雷迪永',
        brake: '干地全油门，7-8 挡；湿地轻抬或降一挡。',
        line: '从左侧入弯，压过 Eau Rouge 内侧路肩，沿上坡自然回到右侧，Raidillon 顶端贴右。',
        tip: '低下压力设定下要相信下压力；如果车身在坡中弹跳，先检查悬挂高度与弹簧。',
      ),
      CornerGuide(
        name: 'Les Combes',
        zhName: '莱孔布弯',
        brake: '约 120 m 处由 320 km/h 刹至 140 km/h，3 挡。',
        line: '右侧入弯，第一段晚入弯，第二段左弯提前开油出弯进入 Malmedy。',
        tip: '最好的超车点之一：晚刹车 + 交叉线，但注意出弯不要被挤到草地。',
      ),
      CornerGuide(
        name: 'Rivage',
        zhName: '里瓦日弯',
        brake: '约 120 m 处由 280 km/h 刹至 100 km/h，2 挡。',
        line: '长下坡右弯，晚入弯、贴内侧，弯心后耐心等车头指向出口。',
        tip: '下坡容易锁前轮，刹车平衡可略后移，避免入弯推头。',
      ),
      CornerGuide(
        name: 'Pouhon',
        zhName: '普洪弯',
        brake: '干地松油即可，6 挡；湿地轻刹。',
        line: '双左弯，第一段贴右侧，第二段切内，出弯用尽外侧。',
        tip: '不要在第一段过度切内，否则第二段没有赛道宽度；这里的中段速度决定后半圈节奏。',
      ),
      CornerGuide(
        name: 'Fagnes / Stavelot',
        zhName: '法涅 / 斯塔沃洛',
        brake: 'Fagnes 5 挡松油；Stavelot 4 挡轻刹。',
        line: 'Fagnes 快速左右过渡，Stavelot 双右弯保持平顺，出弯贴左侧进入 Blanchimont。',
        tip: '连续弯中保持油门稳定，频繁收油会让车头失去下压力。',
      ),
      CornerGuide(
        name: 'Blanchimont / Bus Stop',
        zhName: '布朗希蒙 / 公交站弯',
        brake: 'Blanchimont 全油门，7 挡；Bus Stop 约 150 m 处刹至 80 km/h，2 挡。',
        line: 'Blanchimont 贴右全油，随后重刹进入 Bus Stop，切两个内侧路肩，出弯贴右侧完成计圈。',
        tip: 'Bus Stop 出弯是计时前最后一脚油，路肩高，湿滑时改走平路肩。',
      ),
    ],
    setups: [
      GameSetupGuide(
        game: 'ACC',
        items: [
          '空气动力：中低下压力（尾翼 3-5），兼顾 Blanchimont 稳定性与两条直道尾速。',
          '悬挂：偏软设定吸收路肩与高低差，防倾杆中等偏软。',
          '刹车：平衡 55%-56%，Rivage 下坡可后移 0.5% 减少锁死。',
          '胎压：27.5-28.0 psi，注意山区赛道温度变化。',
          '雨战：提高下压力 2 档，TC/ABS 调高，Eau Rouge 与 Pouhon 提前松油。',
        ],
      ),
      GameSetupGuide(
        game: 'Assetto Corsa',
        items: [
          '中低阻套件，前翼略大保证 Eau Rouge 与 Pouhon 的转向。',
          '齿比按 Blanchimont 尾速拉长，Bus Stop 用 2 挡。',
        ],
      ),
      GameSetupGuide(
        game: 'Le Mans Ultimate',
        items: [
          '中低阻力，尾翼略大于勒芒设定；Eau Rouge 需要稳定的底板高度。',
          '能量优先部署在 Les Combes 与 Blanchimont 出弯。',
          '雨战提高车身高度，避免底板在 Eau Rouge 触地。',
        ],
      ),
      GameSetupGuide(
        game: 'iRacing',
        items: [
          'GT3 中低下压力，TC 适中；Eau Rouge 全油前先确认轮胎温度。',
          '长距离注意两侧轮胎温差，斯帕左右弯比例不均。',
        ],
      ),
    ],
  ),
];

/// 归一化赛道名，用于匹配成绩文件与路由参数。
String normalizeTrackKey(String value) {
  return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\u4e00-\u9fa5]'), '');
}

/// 按名称/别名查找内置攻略。
TrackGuide? findTrackGuide(String name) {
  final key = normalizeTrackKey(name);
  if (key.isEmpty) return null;
  for (final guide in trackGuides) {
    if (_trackKeyMatches(normalizeTrackKey(guide.name), key) ||
        _trackKeyMatches(normalizeTrackKey(guide.zhName), key)) {
      return guide;
    }
    for (final alias in guide.aliases) {
      if (_trackKeyMatches(normalizeTrackKey(alias), key)) return guide;
    }
  }
  return null;
}

bool _trackKeyMatches(String left, String right) {
  if (left == right) return true;
  // 过短的键（如 "spa"）只做精确匹配，避免误命中其他赛道。
  if (left.length < 4 || right.length < 4) return false;
  return left.contains(right) || right.contains(left);
}
