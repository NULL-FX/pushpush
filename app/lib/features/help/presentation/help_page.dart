import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/reveal.dart';
import '../../telemetry/domain/entities/telemetry_status.dart';
import '../../telemetry/presentation/providers/telemetry_providers.dart';
import '../../telemetry/presentation/widgets/telemetry_status_chip.dart';

/// 遥测教程：原生读取 ACC / AC 共享内存，无需安装任何插件。
class HelpPage extends ConsumerWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final telemetry = ref.watch(telemetryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.navHelp)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _StatusCard(status: telemetry.status, recording: telemetry.recording),
          const SizedBox(height: 12),
          const _SectionCard(
            title: '数据是怎么来的',
            icon: Icons.account_tree_outlined,
            children: [
              _Step(
                index: '1',
                title: '游戏',
                body: 'ACC 或 AC 运行时，会把车速、挡位、油门刹车、胎温胎压、圈速等遥测写入本机共享内存。',
              ),
              _Step(
                index: '2',
                title: 'pushpush 原生读取',
                body: '软件每 10 毫秒（100 Hz）读取一次共享内存并解码，帧时间戳精度为 1 毫秒，不依赖任何第三方插件或桥接服务。',
              ),
              _Step(
                index: '3',
                title: '遥测页',
                body: '「实时遥测」页查看踏板输入、车速/挡位/方向盘、本圈均速与最高速、赛道地图与最近约 30 秒曲线，卡片可长按拖动排序；「历史数据」页可回放录制，或将同游戏、同赛道、同车型的两次数据叠加对比。',
              ),
              _Step(
                index: '4',
                title: '自动保存',
                body: '检测到实时数据后开始缓存，本局结束时自动保存为一个 JSONL 文件；离开游戏、切换赛道或场次都会收尾，随后可在历史录制中回放。',
                last: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _SectionCard(
            title: '快速开始',
            icon: Icons.play_circle_outline,
            children: [
              _Paragraph('1. 启动 ACC 或 AC，并进入练习、排位或比赛（停在主菜单时没有遥测）。'),
              _Paragraph('2. 打开「遥测」页，状态显示「已连接」后即可看到实时数据。'),
              _Paragraph('3. 若显示「未检测到游戏」，确认游戏已进入赛道，再点击页面里的「重试检测」。'),
              _PathBox(text: '顶部导航：遥测（手机端为底部第 4 个入口）'),
              _Paragraph('软件只读取 ACC / AC 的共享内存，不需要安装任何插件或额外服务。'),
            ],
          ),
          const SizedBox(height: 12),
          const _SectionCard(
            title: '仪表与曲线',
            icon: Icons.show_chart,
            children: [
              _Paragraph(
                '折线图只绘制油门（琥珀）与刹车（红），保留 3 位小数时间轴；车速在图表上方显示，右侧同时给出本圈均速与本圈最高速。',
              ),
              _Paragraph(
                '回放时时间条置顶，每圈开始处有竖线与圈号标记；折线图默认放大为近 15 秒窗口，点击「总览」可查看当前圈完整曲线。',
              ),
              _Paragraph('胎压、胎温（内 / 中 / 外三列与台面示意）、磨损剩余与刹车温度分别成卡，温度越高数值越偏红。'),
              _Paragraph(
                '「赛道位置」根据记录的车辆世界坐标（carCoordinates）整合赛道轮廓，仅在轮廓上叠加实时位置与圈进度（normalizedCarPosition），不绘制行驶轨迹；不依赖资料库赛道图，资料库未收录的赛道同样可用；一键回 P、进维修区或位置跳变处会断开轮廓，不会画出穿越赛道的连线；历史回放使用当前圈的位置采样生成。位置采样不足时会显示“采集实时位置中…”。',
              ),
              _Paragraph(
                'ACC 不提供胎面磨损数据，因此磨损一栏显示「—（ACC 不提供）」；AC 与示例数据会正常显示磨损剩余。',
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _SectionCard(
            title: '录制与回放',
            icon: Icons.fiber_manual_record,
            children: [
              _Paragraph(
                '默认开启「自动保存遥测」：实时帧先写入临时文件，卡片显示红点与本局已录时长；本局结束（离开游戏、切赛道或场次）时合并保存为一个 JSONL 文件，录制期间不会出现在历史列表。',
              ),
              _Paragraph('可在 设置 → 遥测 关闭自动保存，此时遥测页会显示开始 / 停止录制按钮，按需手动保存。'),
              _Paragraph(
                '录制文件为 JSONL 格式，每帧一行；本局结束时补上结束标记并生成正式文件，随后按开始时间倒序列在「历史录制」中。',
              ),
              _Paragraph(
                '点击回放可拖动微秒精度时间轴、播放 / 暂停，并切换 0.5x / 1x / 2x 倍速；时间显示为 mm:ss.SSS（超过 1 小时为 h:mm:ss.SSS）。',
              ),
              _Paragraph(
                '首次访问历史列表会自动生成一条约 2 分钟、2 圈的示例录制（文件名以 sample- 开头），标题旁标有「示例」徽标，方便无游戏时浏览回放。',
              ),
              _PathBox(
                text: r'<应用支持目录>\telemetry\records\telemetry-yyyyMMdd-HHmmss.jsonl',
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _SectionCard(
            title: '常见问题',
            icon: Icons.help_outline,
            children: [
              _Faq(
                question: '一直显示「未检测到游戏」',
                answer: '遥测只在真正进入赛道后才有数据。请确认游戏正在练习/排位/正赛，而不是停在主菜单、回放或观看 AI；然后点击「重试检测」。',
              ),
              _Faq(
                question: '遥测页有数据，但「数据」页没有新场次',
                answer:
                    '遥测录制独立保存，不会自动写成比赛记录。比赛记录来自游戏成绩文件或手动录入；可在「数据 → 导入」读取成绩文件。',
              ),
              _Faq(
                question: '录制列表为空',
                answer: '自动保存开启时需要先检测到实时数据；若从未连接游戏，可先查看下方自动生成的示例录制。本局结束（或手动停止）后才会生成历史文件；异常退出留下的临时文件会在下次开局录制前清理。',
              ),
              _Faq(
                question: '为什么 ACC 的磨损显示「—（ACC 不提供）」',
                answer: 'ACC 的共享内存不提供胎面磨损字段，软件不会伪造数值；AC 与示例数据会正常显示磨损剩余百分比。',
              ),
              _Faq(
                question: '自动保存会占用很多空间吗',
                answer: '实时遥测按 100 Hz 缓存，本局结束时保存为一个文件；切换赛道或场次会分别成局。长时间驾驶可在 设置 → 遥测 关闭自动保存，或定期删除不需要的历史录制。',
              ),
              _Faq(
                question: '支持哪些游戏',
                answer:
                    '当前支持 ACC（神力科莎 竞速版）与 AC（神力科莎）的共享内存遥测。iRacing、LMU 等游戏暂不支持。',
              ),
              _Faq(
                question: '需要安装额外插件吗',
                answer: '不需要。遥测由软件原生读取，安装包内也不再包含任何桥接插件。',
              ),
              _Faq(
                question: '换一台电脑怎么办',
                answer: '录制文件保存在本机应用支持目录。把 telemetry/records 下的 JSONL 文件复制到新电脑的同一目录即可继续回放。',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status, required this.recording});

  final TelemetryStatus status;
  final bool recording;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Reveal(
      index: 0,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '原生遥测教程',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TelemetryStatusChip(status: status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '无需插件：进入赛道后自动读取 ACC / AC 的实时遥测。',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (recording) ...[
                const SizedBox(height: 8),
                Text(
                  '正在录制遥测数据。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () => context.go('/telemetry'),
                    icon: const Icon(Icons.speed),
                    label: const Text('打开遥测页'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/settings?section=telemetry'),
                    icon: const Icon(Icons.settings_outlined),
                    label: const Text('打开设置'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Reveal(
      index: 0,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          height: 1.5,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _PathBox extends StatelessWidget {
  const _PathBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: SelectableText(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          fontFamily: 'Consolas',
          height: 1.4,
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.index,
    required this.title,
    required this.body,
    this.last = false,
  });

  final String index;
  final String title;
  final String body;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              index,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.labelLarge),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: theme.textTheme.bodySmall?.copyWith(
                    height: 1.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Faq extends StatelessWidget {
  const _Faq({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      title: Text(question, style: Theme.of(context).textTheme.bodyMedium),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            answer,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5),
          ),
        ),
      ],
    );
  }
}
