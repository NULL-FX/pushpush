/// 统一文案。页面中不直接写中文常量，便于后续接入多语言。
class AppStrings {
  const AppStrings._();

  static const String appName = 'pushpush';
  static const String appTagline = '竞速数据 · 一屏掌握';

  // 导航
  static const String navHome = '首页';
  static const String navGarage = '数据';
  static const String navTelemetry = '遥测';
  static const String navLibrary = '资料库';
  static const String navSettings = '设置';
  static const String navHelp = '教程';

  // 通用
  static const String retry = '重试';
  static const String refresh = '刷新';
  static const String save = '保存';
  static const String cancel = '取消';
  static const String delete = '删除';
  static const String edit = '编辑';
  static const String import = '导入';
  static const String add = '新增记录';
  static const String loading = '加载中…';
  static const String loadFailed = '加载失败';
  static const String noData = '暂无数据';
  static const String all = '全部';
  static const String more = '加载更多';
  static const String confirm = '确认';

  // 首页
  static const String myGarage = '我的数据';
  static const String quickActions = '快捷入口';
  static const String importResult = '导入成绩文件';
  static const String openSettings = '设置';

  // 战绩
  static const String position = '名次';
  static const String laps = '圈数';
  static const String garageEmpty = '还没有比赛记录，手动添加或导入成绩文件';
  static const String garageEmptyAction = '导入成绩文件';
  static const String bestLap = '最快圈';
  static const String averageLap = '平均圈';
  static const String totalTime = '总时长';
  static const String sessionType = '类型';
  static const String track = '赛道';
  static const String car = '车型';
  static const String date = '日期';
  static const String notes = '备注';
  static const String source = '来源';
  static const String lapTimes = '圈速明细';
  static const String lapTrend = '圈速趋势';
  static const String noLapDetail = '没有圈速明细';
  static const String sectorTable = '分段时间与速度';
  static const String driverReference = '车手参考';
  static const String theoreticalLap = '理论最快圈';
  static const String maxSpeed = '最高速度';
  static const String averageSpeed = '平均速度';
  static const String sectorTableHint = '本场没有分段数据。历史录制会在计圈时按赛道分段采样，ACC 成绩文件包含每段耗时。';
  static const String averageSpeedHint = '平均速度 = 赛道长度 ÷ 圈速；无采样速度时按赛道长度换算，供参考。';
  static const String deleteConfirmTitle = '删除这条记录？';
  static const String deleteConfirmBody = '删除后可在备份中恢复，操作不可撤销。';
  static const String saved = '已保存';
  static const String deleted = '已删除';
  static const String invalidLap = '无效圈';

  // 表单
  static const String newSession = '新增比赛记录';
  static const String editSession = '编辑比赛记录';
  static const String game = '游戏';
  static const String startedAt = '开始时间';
  static const String pickDate = '选择日期';
  static const String pickTime = '选择时间';
  static const String lapCount = '圈数';
  static const String lapTimeHelp = '支持 1:48.432 或 108432（毫秒）';
  static const String lapTimesHelp = '每行一圈，格式同最快圈';
  static const String optional = '选填';
  static const String required = '必填';
  static const String formInvalid = '请检查必填项与数值范围';

  // 导入
  static const String importTitle = '导入成绩';
  static const String pickFile = '选择文件';
  static const String pickFileHint = '支持 AC / ACC JSON、LMU/rF2 XML、CSV；也可选择游戏根目录，自动识别并读取成绩';
  static const String preview = '导入预览';
  static const String conflictPolicy = '重复记录处理';
  static const String policySkip = '跳过重复';
  static const String policyOverwrite = '覆盖重复';
  static const String startImport = '开始导入';
  static const String importDone = '导入完成';
  static const String importEmpty = '没有可导入的记录';
  static const String importWarnings = '提示';
  static const String importErrors = '错误';
  static const String importAnother = '继续导入';

  // 资料库
  static const String librarySearch = '搜索赛道';
  static const String libraryDrivers = '车手';
  static const String libraryTeams = '车队';
  static const String libraryTracks = '赛道';
  static const String number = '号码';
  static const String shortName = '简称';
  static const String country = '国家';
  static const String circuitType = '赛道类型';
  static const String trackLength = '长度';
  static const String garageAtTrack = '我的该赛道记录';
  static const String libraryEmpty = '暂无赛道资料，首次进入会自动补全';

  // 设置
  static const String settingsAppearance = '外观';
  static const String themeMode = '主题';
  static const String themeSystem = '跟随系统';
  static const String themeDark = '深色';
  static const String themeLight = '浅色';
  static const String settingsTelemetry = '遥测';
  static const String telemetryStatus = '状态';
  static const String telemetryAutoSave = '自动保存遥测';
  static const String telemetryAutoSaveHint = '实时遥测在本局结束时自动保存为一个文件；可在遥测页回放历史';
  static const String telemetrySample = '示例';
  static const String telemetryOpen = '打开遥测页';
  static const String telemetryTutorial = '使用教程';
  static const String settingsData = '本地数据';
  static const String exportBackup = '导出备份';
  static const String restoreBackup = '恢复备份';
  static const String clearGarage = '清空本地数据';
  static const String clearGarageConfirm = '此操作会删除全部数据与圈速，请输入 DELETE 确认';
  static const String settingsAbout = '关于';
  static const String aboutText = 'pushpush 是非官方个人项目，与 Kunos Simulazioni 无关联。';
}
