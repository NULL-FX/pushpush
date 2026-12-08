import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/reveal.dart';
import '../../data/import/local_import_service.dart';
import '../../domain/entities/garage_entities.dart';
import '../providers/garage_providers.dart';

class GarageListPage extends ConsumerWidget {
  const GarageListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(sessionFilterProvider);
    final sessions = ref.watch(garageSessionsProvider(filter));
    final tracksAsync = ref.watch(garageTracksProvider);
    final tracks = tracksAsync.valueOrNull ?? const <String>[];
    final cars = ref.watch(garageCarsProvider).valueOrNull ?? const <String>[];
    // 首次进入数据页时把游戏成绩文件同步入库，并与历史录制交叉校验去重。
    final sync = ref.watch(localImportSyncProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.navGarage),
        actions: [
          IconButton(
            tooltip: AppStrings.importResult,
            onPressed: () => context.go('/garage/import'),
            icon: const Icon(Icons.upload_file),
          ),
          IconButton(
            tooltip: AppStrings.refresh,
            onPressed: () => invalidateGarage(ref),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/garage/new'),
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async => invalidateGarage(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            _SyncStrip(sync: sync),
            const SizedBox(height: 12),
            _FilterBar(filter: filter, tracks: tracks, cars: cars),
            const SizedBox(height: 8),
            AsyncValueView<List<GameSession>>(
              value: sessions,
              isEmpty: (data) => data.isEmpty,
              emptyBuilder: (context) => EmptyView(
                title: AppStrings.garageEmpty,
                icon: Icons.sports_motorsports_outlined,
                action: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => context.go('/garage/new'),
                      icon: const Icon(Icons.add),
                      label: const Text(AppStrings.add),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/garage/import'),
                      icon: const Icon(Icons.upload_file),
                      label: const Text(AppStrings.garageEmptyAction),
                    ),
                  ],
                ),
              ),
              onRetry: () => invalidateGarage(ref),
              builder: (data) {
                final sorted = data;
                return Column(
                  children: [
                    for (final session in sorted) _SessionTile(session: session),
                    if (sorted.length >= filter.limit)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: OutlinedButton(
                          onPressed: () {
                            final current = ref.read(sessionFilterProvider);
                            ref.read(sessionFilterProvider.notifier).state =
                                current.copyWith(limit: current.limit + 50);
                          },
                          child: const Text(AppStrings.more),
                        ),
                      ),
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

class _FilterBar extends ConsumerWidget {
  const _FilterBar({required this.filter, required this.tracks, required this.cars});

  final SessionFilter filter;
  final List<String> tracks;
  final List<String> cars;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void update(SessionFilter next) => ref.read(sessionFilterProvider.notifier).state = next;
    const games = ['ACC', 'LMU', 'AC', 'OTHER'];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DropdownButton<String?>(
          value: filter.game,
          hint: const Text('全部游戏'),
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('全部游戏')),
            for (final game in games) DropdownMenuItem<String?>(value: game, child: Text(game)),
          ],
          onChanged: (value) => update(
            value == null ? filter.copyWith(clearGame: true) : filter.copyWith(game: value),
          ),
        ),
        DropdownButton<String?>(
          value: tracks.contains(filter.trackName) ? filter.trackName : null,
          hint: const Text('全部赛道'),
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('全部赛道')),
            for (final track in tracks) DropdownMenuItem<String?>(value: track, child: Text(track)),
          ],
          onChanged: (value) => update(
            value == null ? filter.copyWith(clearTrack: true) : filter.copyWith(trackName: value),
          ),
        ),
        DropdownButton<String?>(
          value: cars.contains(filter.carName) ? filter.carName : null,
          hint: const Text('全部车辆'),
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('全部车辆')),
            for (final car in cars)
              DropdownMenuItem<String?>(
                value: car,
                child: Text(car, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (value) => update(
            value == null ? filter.copyWith(clearCar: true) : filter.copyWith(carName: value),
          ),
        ),
        SegmentedButton<GarageSort>(
          segments: const [
            ButtonSegment(value: GarageSort.recent, label: Text('最近')),
            ButtonSegment(value: GarageSort.bestLap, label: Text(AppStrings.bestLap)),
            ButtonSegment(value: GarageSort.position, label: Text(AppStrings.position)),
          ],
          selected: {filter.sort},
          showSelectedIcon: false,
          onSelectionChanged: (selection) => update(filter.copyWith(sort: selection.first)),
        ),
      ],
    );
  }
}

class _SyncStrip extends StatelessWidget {
  const _SyncStrip({required this.sync});

  final AsyncValue<LocalSyncResult> sync;

  @override
  Widget build(BuildContext context) {
    final result = sync.valueOrNull;
    final scanning = sync.isLoading;

    // 未绑定目录且没有结果时完全不占位。
    if (!scanning && (result == null || result.scanned == 0 && result.errors.isEmpty)) {
      return const SizedBox.shrink();
    }

    final String text;
    final IconData icon;
    final Color color;
    if (scanning) {
      text = '正在读取本地成绩文件并与历史录制校验…';
      icon = Icons.sync;
      color = Colors.white.withValues(alpha: 0.45);
    } else if (result!.errors.isNotEmpty && result.scanned == 0) {
      text = '本地成绩读取失败：${result.errors.first}';
      icon = Icons.error_outline;
      color = const Color(0xFFFF8A80);
    } else {
      text = result.summary;
      icon = Icons.verified_outlined;
      color = Colors.white.withValues(alpha: 0.45);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: color, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.session});

  final GameSession session;

  @override
  Widget build(BuildContext context) {
    final isLegacyRecord =
        session.source == 'simhub' || session.source == 'simhub_datastore';
    final color =
        isLegacyRecord ? const Color(0xFF4FC3F7) : const Color(0xFF81C784);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        sourceBadgeOf(session.source),
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: color,
        ),
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});

  final GameSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Reveal(
      index: 0,
      child: Card(
        child: ListTile(
          onTap: () => context.go('/garage/${session.id}'),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  session.trackName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              _SourceBadge(session: session),
            ],
          ),
          subtitle: Text(
            '${session.game} · ${session.carName} · ${session.sessionTypeLabel} · ${fmtDateTime(session.startedAt)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                fmtLap(session.bestLapMs),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                '${fmtLapCount(session.lapCount)} 圈',
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
