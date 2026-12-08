import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_kit.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../../../core/widgets/racing_background.dart';
import '../../../../core/widgets/reveal.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../../garage/data/import/car_media_reader.dart';
import '../../garage/data/import/local_game_scanner.dart';
import 'car_brand_catalog.dart';
import '../../garage/domain/entities/garage_entities.dart';
import '../../garage/presentation/providers/garage_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;

    // 进入应用即触发本地成绩与历史录制同步，避免里程卡片在屏幕外时懒加载不执行。
    ref.watch(localImportSyncProvider);

    return Scaffold(
      appBar: AppBar(
        title: isDesktop
            ? const Text('驾驶舱')
            : const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BrandLogo(size: 26, glow: false),
                  SizedBox(width: 10),
                  BrandWordmark(fontSize: 16),
                ],
              ),
        actions: [
          IconButton(
            tooltip: AppStrings.refresh,
            onPressed: () {
              invalidateGarage(ref);
            },
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: AppStrings.navHelp,
            onPressed: () => context.go('/help'),
            icon: const Icon(Icons.school_outlined),
          ),
          IconButton(
            tooltip: AppStrings.openSettings,
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          invalidateGarage(ref);
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final twoColumn = constraints.maxWidth >= 1040;
            return ListView(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 32),
              children: [
                const _HeroBoard(),
                const SizedBox(height: AppTheme.gap),
                const _SummaryPanel(),
                const SizedBox(height: AppTheme.gap),
                if (twoColumn)
                  const IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _TrackMileageCard()),
                        SizedBox(width: AppTheme.gap),
                        Expanded(child: _CarMileageCard()),
                      ],
                    ),
                  )
                else ...[
                  const _TrackMileageCard(),
                  const SizedBox(height: AppTheme.gap),
                  const _CarMileageCard(),
                ],
                const SizedBox(height: AppTheme.gap),
                const _QuickActions(),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Hero：左侧一句话价值主张 + 主操作，右侧最近一节与账号。
class _HeroBoard extends ConsumerWidget {
  const _HeroBoard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.sizeOf(context).width >= 980;
    final summary = ref.watch(garageSummaryProvider).valueOrNull;
    final recent = summary?.recent;
    final auth = ref.watch(authProvider);
    final signedIn = auth.status == AuthStatus.signedIn;

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppTheme.accent.withValues(alpha: 0.30),
                ),
              ),
              child: Text(
                'RACE CONTROL',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.accent,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'v3.0 · ACC / AC 原生遥测',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          '把每一圈，\n读成数据。',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: wide ? 44 : 34,
                height: 1.1,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            AppStrings.appTagline,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.6,
                ),
          ),
        ),
        const SizedBox(height: 18),
        const SectorStrip(width: 128, height: 3),
        const SizedBox(height: 22),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: () => context.go('/telemetry'),
              icon: const Icon(Icons.speed, size: 18),
              label: const Text('进入遥测'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.go('/garage/new'),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('新建场次'),
            ),
          ],
        ),
      ],
    );

    final aside = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTile(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '最近一节',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          letterSpacing: 1.4,
                        ),
                  ),
                  const Spacer(),
                  const LiveDot(color: AppTheme.accent, size: 6),
                  const SizedBox(width: 6),
                  Text(
                    '本机数据',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (recent != null) ...[
                Text(
                  recent.trackName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${recent.carName} · ${fmtDateTime(recent.startedAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ] else ...[
                Text(
                  '还没有场次',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '新建一场练习，或导入游戏成绩文件。',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
              const SizedBox(height: 16),
              Divider(color: Theme.of(context).colorScheme.outlineVariant),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _AsideStat(
                      label: '最佳圈',
                      value: fmtLap(summary?.bestLapMs),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 34,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _AsideStat(
                      label: '场次',
                      value: summary == null ? '—' : '${summary.sessionCount}',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (signedIn)
          OutlinedButton.icon(
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.account_circle_outlined, size: 18),
            label: Text(
              auth.account?.displayName ?? auth.account?.email ?? '已登录',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          )
        else
          FilledButton.icon(
            onPressed: () => context.go('/login'),
            icon: const Icon(Icons.login, size: 18),
            label: const Text('登录 / 注册'),
          ),
      ],
    );

    return AppBoard(
      padding: EdgeInsets.all(wide ? 32 : 22),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: copy),
                const SizedBox(width: 36),
                Expanded(flex: 4, child: aside),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                copy,
                const SizedBox(height: 24),
                aside,
              ],
            ),
    );
  }
}

class _AsideStat extends StatelessWidget {
  const _AsideStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontFamily: 'Bahnschrift',
            fontFamilyFallback: const ['Segoe UI', 'Microsoft YaHei'],
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// 车库概览：三块读数 + 最近场次。
class _SummaryPanel extends ConsumerWidget {
  const _SummaryPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final summary = ref.watch(garageSummaryProvider);
    final carCount = ref.watch(garageCarMileageProvider).valueOrNull?.length;
    return Reveal(
      index: 0,
      child: AppPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              eyebrow: 'SESSION LOG',
              title: '车库概览',
              trailing: IconButton(
                tooltip: '刷新车库',
                visualDensity: VisualDensity.compact,
                onPressed: () => invalidateGarage(ref),
                icon: const Icon(Icons.refresh, size: 18),
              ),
            ),
            const SizedBox(height: 16),
            AsyncValueView<GarageSummary>(
              value: summary,
              onRetry: () => ref.invalidate(garageSummaryProvider),
              builder: (data) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: MetricReadout(
                            label: 'SESSIONS',
                            value: '${data.sessionCount}',
                            caption: '场次',
                          ),
                        ),
                        const _ReadoutDivider(),
                        Expanded(
                          child: MetricReadout(
                            label: 'LAPS',
                            value: '${data.lapCount}',
                            caption: '总圈数',
                          ),
                        ),
                        const _ReadoutDivider(),
                        Expanded(
                          child: MetricReadout(
                            label: 'CARS',
                            value: carCount == null ? '—' : '$carCount',
                            caption: '车型',
                          ),
                        ),
                      ],
                    ),
                    if (data.recent != null) ...[
                      const SizedBox(height: 14),
                      Divider(color: theme.colorScheme.outlineVariant),
                      const SizedBox(height: 10),
                      Text(
                        '最近：${data.recent!.trackName} · ${data.recent!.carName} · ${fmtDateTime(data.recent!.startedAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (data.sessionCount == 0) ...[
                      const SizedBox(height: 10),
                      Text(
                        AppStrings.garageEmpty,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadoutDivider extends StatelessWidget {
  const _ReadoutDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 46,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

/// 首页「里程赛道表」：按游戏展示里程、圈数与赛道分布。
class _TrackMileageCard extends ConsumerWidget {
  const _TrackMileageCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(garageMileageProvider);
    return Reveal(
      index: 1,
      child: AppPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              eyebrow: 'TRACK MILEAGE',
              title: '赛道里程',
              subtitle: '按游戏汇总场次、圈数与里程',
              trailing: IconButton(
                tooltip: '重新读取',
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  ref.invalidate(localImportSyncProvider);
                  ref.invalidate(garageMileageProvider);
                },
                icon: const Icon(Icons.refresh, size: 18),
              ),
            ),
            const SizedBox(height: 16),
            reportsAsync.when(
              loading: () => const _MileageLoading(),
              error: (error, _) => _MileageEmpty(
                message: '读取游戏数据失败：$error',
                actionLabel: '重试',
                onAction: () {
                  ref.invalidate(localImportSyncProvider);
                  ref.invalidate(garageMileageProvider);
                },
              ),
              data: (reports) => _MileageBody(reports: reports),
            ),
          ],
        ),
      ),
    );
  }
}

/// 首页「车型里程」：合并不同游戏中的同一车型，里程较少的车型默认折叠。
class _CarMileageCard extends ConsumerStatefulWidget {
  const _CarMileageCard();

  @override
  ConsumerState<_CarMileageCard> createState() => _CarMileageCardState();
}

class _CarMileageCardState extends ConsumerState<_CarMileageCard> {
  static const _collapsedCount = 4;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final carsAsync = ref.watch(garageCarMileageProvider);
    return Reveal(
      index: 2,
      child: AppPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              eyebrow: 'CAR LOG',
              title: '车型里程',
              subtitle: '已合并不同游戏中的相同车型，里程较少的车型默认折叠',
              trailing: IconButton(
                tooltip: '重新读取',
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  ref.invalidate(localImportSyncProvider);
                  ref.invalidate(garageMileageProvider);
                },
                icon: const Icon(Icons.refresh, size: 18),
              ),
            ),
            const SizedBox(height: 16),
            carsAsync.when(
              loading: () => const _MileageLoading(),
              error: (error, _) => _MileageEmpty(
                message: '读取车型里程失败：$error',
                actionLabel: '重试',
                onAction: () {
                  ref.invalidate(localImportSyncProvider);
                  ref.invalidate(garageMileageProvider);
                },
              ),
              data: (cars) {
                if (cars.isEmpty) {
                  return const _MileageEmpty(
                    message: '还没有车型数据：跑完一场比赛或同步成绩文件后自动汇总。',
                  );
                }
                final podium = cars.take(3).toList();
                final rest = cars.skip(3).toList();
                final visible =
                    _expanded ? rest : rest.take(_collapsedCount).toList();
                final maxKm =
                    cars.map((car) => car.distanceKm).fold<double>(0, math.max);
                CarMedia? mediaOf(CarMileage car) {
                  final key = _carMediaKey(car);
                  if (key == null) return null;
                  return ref.watch(carMediaProvider(key)).valueOrNull;
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (podium.isNotEmpty)
                      _CarPodium(
                        cars: podium,
                        media: [for (final car in podium) mediaOf(car)],
                      ),
                    for (var index = 0; index < visible.length; index++)
                      _CarMileageRow(
                        rank: index + 4,
                        car: visible[index],
                        maxKm: maxKm,
                        media: mediaOf(visible[index]),
                      ),
                    if (rest.length > _collapsedCount) ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () =>
                              setState(() => _expanded = !_expanded),
                          icon: Icon(
                            _expanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            size: 18,
                          ),
                          label: Text(
                            _expanded
                                ? '收起车型'
                                : '展开剩余 ${rest.length - _collapsedCount} 个车型',
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
            if (carsAsync.hasValue) ...[
              const SizedBox(height: 12),
              Text(
                '里程按赛道长度 × 圈数估算，仅统计本机已读取的数据。',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 车型里程前三名：2 - 1 - 3 领奖台，带车辆缩览图与奖牌色底座。
class _CarPodium extends StatelessWidget {
  const _CarPodium({required this.cars, required this.media});

  final List<CarMileage> cars;
  final List<CarMedia?> media;

  @override
  Widget build(BuildContext context) {
    final second = cars.length > 1 ? cars[1] : null;
    final third = cars.length > 2 ? cars[2] : null;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _PodiumPlace(
              car: second,
              media: media.length > 1 ? media[1] : null,
              place: 2,
              barHeight: 54,
            ),
          ),
          Expanded(
            child: _PodiumPlace(
              car: cars[0],
              media: media.isNotEmpty ? media[0] : null,
              place: 1,
              barHeight: 74,
            ),
          ),
          Expanded(
            child: _PodiumPlace(
              car: third,
              media: media.length > 2 ? media[2] : null,
              place: 3,
              barHeight: 44,
            ),
          ),
        ],
      ),
    );
  }
}

class _PodiumPlace extends StatelessWidget {
  const _PodiumPlace({
    required this.car,
    required this.media,
    required this.place,
    required this.barHeight,
  });

  final CarMileage? car;
  final CarMedia? media;
  final int place;
  final double barHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final medal = _medalColor(place);
    final item = car;
    if (item == null) {
      return const SizedBox.shrink();
    }
    final preview = media?.preview;
    final logoSize = place == 1 ? 50.0 : 42.0;
    final imageHeight = place == 1 ? 76.0 : 64.0;
    final Widget fallbackLogo = _BrandLogo(
      carName: item.name,
      size: logoSize,
      ringColor: medal,
      imagePath: media?.brandLogo,
    );
    final Widget visual;
    if (preview != null) {
      visual = Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppTheme.tileRadius),
          border: Border.all(color: medal.withValues(alpha: 0.35)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(preview),
            height: imageHeight,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => fallbackLogo,
          ),
        ),
      );
    } else {
      visual = _PlaceholderThumb(
        carName: item.name,
        height: imageHeight,
        ringColor: medal,
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        visual,
        const SizedBox(height: 6),
        Text(
          item.name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 3),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          runSpacing: 2,
          children: [for (final game in item.games) _GameTag(game: game)],
        ),
        const SizedBox(height: 4),
        Text(
          item.distanceKm > 0 ? '${item.distanceKm.toStringAsFixed(1)} km' : '—',
          style: theme.textTheme.labelMedium?.copyWith(
            color: medal,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          '${item.sessions} 场',
          style: theme.textTheme.labelSmall?.copyWith(color: muted),
        ),
        const SizedBox(height: 6),
        Container(
          height: barHeight,
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                medal.withValues(alpha: 0.28),
                medal.withValues(alpha: 0.06),
              ],
            ),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTheme.tileRadius),
            ),
            border: Border.all(color: medal.withValues(alpha: 0.30)),
          ),
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '$place',
            style: theme.textTheme.titleLarge?.copyWith(
              color: medal,
              fontWeight: FontWeight.w700,
              fontFamily: 'Bahnschrift',
            ),
          ),
        ),
      ],
    );
  }
}

Color _medalColor(int place) => switch (place) {
      1 => const Color(0xFFFFC93C),
      2 => const Color(0xFFC9D2DF),
      _ => const Color(0xFFD08A4E),
    };

/// 无独立缩览图文件时的占位缩略图：品牌色卡片 + 品牌 logo。
class _PlaceholderThumb extends StatelessWidget {
  const _PlaceholderThumb({
    required this.carName,
    required this.height,
    required this.ringColor,
  });

  final String carName;
  final double height;
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    final brand = brandOfCar(carName);
    return Container(
      height: height,
      width: height * 1.5,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            brand.color.withValues(alpha: 0.30),
            Colors.white.withValues(alpha: 0.02),
          ],
        ),
        border: Border.all(color: ringColor.withValues(alpha: 0.32)),
      ),
      child: _BrandLogo(carName: carName, size: height * 0.5),
    );
  }
}

/// 品牌徽标：内置品牌 logo 资源，无资源时回退游戏文件 logo 或缩写。
class _BrandLogo extends StatelessWidget {
  const _BrandLogo({
    required this.carName,
    required this.size,
    this.ringColor,
    this.imagePath,
  });

  final String carName;
  final double size;
  final Color? ringColor;

  /// 本地品牌 logo 图片路径（AC `ui\badge.png` / `logo.png`）。
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final brand = brandOfCar(carName);
    final monogram = Text(
      brand.code,
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: size * 0.36,
        letterSpacing: 0.2,
        height: 1,
      ),
    );
    Widget content;
    final asset = brand.asset;
    final path = imagePath;
    if (asset != null) {
      content = Image.asset(
        asset,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => monogram,
      );
    } else if (path != null && path.isNotEmpty) {
      content = Image.file(
        File(path),
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => monogram,
      );
    } else {
      content = monogram;
    }
    return Tooltip(
      message: brand.name,
      child: Container(
        height: size,
        width: size * 1.6,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: size * 0.14,
          vertical: size * 0.16,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.tileRadius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(brand.color, Colors.white, 0.12)!,
              brand.color,
              Color.lerp(brand.color, Colors.black, 0.4)!,
            ],
          ),
          border: Border.all(
            color: ringColor ?? Colors.white.withValues(alpha: 0.16),
            width: ringColor == null ? 1 : 1.5,
          ),
        ),
        child: content,
      ),
    );
  }
}

class _CarMileageRow extends StatelessWidget {
  const _CarMileageRow({
    required this.rank,
    required this.car,
    required this.maxKm,
    this.media,
  });

  final int rank;
  final CarMileage car;
  final double maxKm;
  final CarMedia? media;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final color = _gameColor(context, car.games.isEmpty ? null : car.games.first);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 18,
            child: Text(
              '$rank',
              style: theme.textTheme.labelSmall?.copyWith(
                color: muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _BrandLogo(
            carName: car.name,
            size: 28,
            imagePath: media?.brandLogo,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        car.name,
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    for (final game in car.games)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: _GameTag(game: game),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                _AnimatedBar(
                  value: maxKm <= 0 ? 0 : car.distanceKm / maxKm,
                  color: color,
                  height: 4,
                ),
                const SizedBox(height: 3),
                Text(
                  '${car.sessions} 场 · ${car.laps} 圈',
                  style: theme.textTheme.labelSmall?.copyWith(color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            car.distanceKm > 0 ? '${car.distanceKm.toStringAsFixed(1)} km' : '—',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _GameTag extends StatelessWidget {
  const _GameTag({required this.game});

  final String game;

  @override
  Widget build(BuildContext context) {
    final color = _gameColor(context, game);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Text(
        game,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontSize: 9,
              letterSpacing: 0.4,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _MileageBody extends StatelessWidget {
  const _MileageBody({required this.reports});

  final List<GameRootReport> reports;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (reports.isEmpty) {
      return _MileageEmpty(
        message: '还没有里程数据：在设置绑定游戏根目录，或导入历史录制后，这里会自动汇总。',
        actionLabel: '前往设置绑定',
        onAction: () => context.go('/settings'),
      );
    }

    final active = reports.where((report) => report.hasData).toList();
    if (active.isEmpty) {
      return const _MileageEmpty(
        message: '还没有读取到场次数据。跑完一场比赛或同步成绩文件后点击刷新即可。',
      );
    }

    final totalKm = active.fold<double>(0, (sum, item) => sum + item.distanceKm);
    final totalLaps = active.fold<int>(0, (sum, item) => sum + item.totalLaps);
    final totalSessions =
        active.fold<int>(0, (sum, item) => sum + item.sessionCount);
    final maxKm = active.map((item) => item.distanceKm).reduce(math.max);
    final unknownCount = active.fold<int>(
      0,
      (sum, item) => sum + item.unknownTracks.length,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _CountUp(
              value: totalKm,
              decimals: 1,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                'km 总里程',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const Spacer(),
            Text(
              '$totalSessions 场 · $totalLaps 圈',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final report in active)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _GameMileageTile(
              report: report,
              totalKm: totalKm,
              maxKm: maxKm,
            ),
          ),
        if (unknownCount > 0)
          Text(
            '有 $unknownCount 条赛道缺少长度数据，未计入里程。',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _GameMileageTile extends StatelessWidget {
  const _GameMileageTile({
    required this.report,
    required this.totalKm,
    required this.maxKm,
  });

  final GameRootReport report;
  final double totalKm;
  final double maxKm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _gameColor(context, report.game);
    final share = totalKm <= 0 ? 0.0 : report.distanceKm / totalKm;
    final tracks = report.trackStats.take(4).toList();
    final maxTrackKm =
        tracks.isEmpty ? 0.0 : tracks.map((item) => item.distanceKm).reduce(math.max);

    return AppTile(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MileageRing(
                value: share,
                color: color,
                label: '${(share * 100).round()}%',
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.gameLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        report.playerName,
                        '${report.sessionCount} 场',
                        '${report.totalLaps} 圈',
                        if (report.simhubSessions > 0)
                          '历史录制 ${report.simhubSessions} 场',
                        if (report.cmSessions > 0) 'CM 统计 ${report.cmSessions} 场',
                        if (report.fileSessions > 0)
                          '成绩文件 ${report.fileSessions} 场',
                      ].whereType<String>().join(' · '),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _CountUp(
                    value: report.distanceKm,
                    decimals: 1,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  Text(
                    'km',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          _AnimatedBar(
            value: maxKm <= 0 ? 0 : report.distanceKm / maxKm,
            color: color,
          ),
          if (tracks.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final track in tracks)
              _TrackMileageRow(track: track, maxKm: maxTrackKm, color: color),
          ],
        ],
      ),
    );
  }
}

class _TrackMileageRow extends StatelessWidget {
  const _TrackMileageRow({
    required this.track,
    required this.maxKm,
    required this.color,
  });

  final TrackUsage track;
  final double maxKm;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  track.track,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${track.distanceKm.toStringAsFixed(1)} km',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${track.laps} 圈',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          _AnimatedBar(
            value: maxKm <= 0 ? 0 : track.distanceKm / maxKm,
            color: color,
            height: 4,
          ),
        ],
      ),
    );
  }
}

class _MileageRing extends StatelessWidget {
  const _MileageRing({
    required this.value,
    required this.color,
    required this.label,
  });

  final double value;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = value.isNaN ? 0.0 : value.clamp(0.0, 1.0).toDouble();
    Widget ring(double animated) {
      return CustomPaint(
        painter: _RingPainter(value: animated, color: color),
        child: Center(
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: 48,
      height: 48,
      child: MediaQuery.maybeDisableAnimationsOf(context) ?? false
          ? ring(target)
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: target),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, animated, _) => ring(animated),
            ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 4.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppTheme.line;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, base);
    if (value <= 0) return;
    final active = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = color;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, active);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

class _AnimatedBar extends StatelessWidget {
  const _AnimatedBar({
    required this.value,
    required this.color,
    this.height = 6,
  });

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final target = value.isNaN ? 0.0 : value.clamp(0.0, 1.0).toDouble();
    Widget bar(double animated) {
      return Stack(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .outlineVariant
                  .withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(height),
            ),
            child: const SizedBox.expand(),
          ),
          FractionallySizedBox(
            widthFactor: animated,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(height),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      );
    }

    return SizedBox(
      height: height,
      child: MediaQuery.maybeDisableAnimationsOf(context) ?? false
          ? bar(target)
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: target),
              duration: const Duration(milliseconds: 620),
              curve: Curves.easeOutCubic,
              builder: (context, animated, _) => bar(animated),
            ),
    );
  }
}

class _CountUp extends StatelessWidget {
  const _CountUp({
    required this.value,
    required this.style,
    this.decimals = 0,
  });

  final double value;
  final TextStyle? style;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final target = value.isFinite ? value : 0.0;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return Text(target.toStringAsFixed(decimals), style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 780),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) =>
          Text(animated.toStringAsFixed(decimals), style: style),
    );
  }
}

class _MileageLoading extends StatelessWidget {
  const _MileageLoading();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text(
            '正在读取游戏数据…',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _MileageEmpty extends StatelessWidget {
  const _MileageEmpty({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.settings_outlined, size: 16),
            label: Text(actionLabel!),
          ),
        ],
      ],
    );
  }
}

/// 取车型在本地的媒体资源 key（`游戏|车型ID`），优先有资源记录的游戏。
String? _carMediaKey(CarMileage car) {
  for (final game in car.games) {
    final carId = car.carIds[game];
    if (carId != null && carId.isNotEmpty) return '$game|$carId';
  }
  return null;
}

Color _gameColor(BuildContext context, String? game) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return switch (game) {
    'AC' => isDark ? AppTheme.info : const Color(0xFF0A63D6),
    'ACC' => Theme.of(context).colorScheme.primary,
    'LMU' => isDark ? const Color(0xFFD9DEE5) : const Color(0xFF3A4048),
    _ => Theme.of(context).colorScheme.onSurfaceVariant,
  };
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Reveal(
      index: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'SHORTCUTS',
            title: AppStrings.quickActions,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1000
                  ? 5
                  : constraints.maxWidth >= 720
                      ? 3
                      : constraints.maxWidth >= 460
                          ? 2
                          : 1;
              final width =
                  (constraints.maxWidth - 10 * (columns - 1)) / columns;
              final tiles = <Widget>[
                _QuickActionTile(
                  icon: Icons.add,
                  label: AppStrings.add,
                  micro: 'NEW SESSION',
                  primary: true,
                  onTap: () => context.go('/garage/new'),
                ),
                _QuickActionTile(
                  icon: Icons.upload_file,
                  label: AppStrings.importResult,
                  micro: 'IMPORT',
                  onTap: () => context.go('/garage/import'),
                ),
                _QuickActionTile(
                  icon: Icons.sports_motorsports_outlined,
                  label: AppStrings.navGarage,
                  micro: 'GARAGE',
                  onTap: () => context.go('/garage'),
                ),
                _QuickActionTile(
                  icon: Icons.speed,
                  label: AppStrings.navTelemetry,
                  micro: 'TELEMETRY',
                  onTap: () => context.go('/telemetry'),
                ),
                _QuickActionTile(
                  icon: Icons.school_outlined,
                  label: AppStrings.navHelp,
                  micro: 'GUIDE',
                  onTap: () => context.go('/help'),
                ),
              ];
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final tile in tiles)
                    SizedBox(width: width, child: tile),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// 快捷入口：图标方块 + 微标签 + 名称；主入口用琥珀描边强调。
class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.micro,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final String micro;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = scheme.primary;
    final background =
        primary ? accent.withValues(alpha: 0.08) : scheme.surface;
    final border = primary ? accent.withValues(alpha: 0.38) : scheme.outline;

    return SizedBox(
      height: 74,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.tileRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.tileRadius),
          hoverColor: accent.withValues(alpha: 0.06),
          focusColor: accent.withValues(alpha: 0.16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.tileRadius),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: primary
                        ? accent.withValues(alpha: 0.16)
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: primary ? accent : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        micro,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: primary ? accent : scheme.onSurfaceVariant,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
