import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../garage/domain/entities/garage_entities.dart';
import '../../../garage/presentation/providers/garage_providers.dart';
import '../../data/track_guides.dart';
import '../../data/track_profiles.dart';
import '../../domain/entities/track_guide.dart';
import '../../domain/entities/track_profile.dart';

class TrackDetailPage extends ConsumerWidget {
  const TrackDetailPage({super.key, required this.trackName});

  final String trackName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = findTrackProfile(trackName);
    final guide = findTrackGuide(trackName);
    final filter = SessionFilter(trackName: profile?.name ?? guide?.name ?? trackName, limit: 20);
    final sessions = ref.watch(garageSessionsProvider(filter));
    final theme = Theme.of(context);

    final title = profile?.zhName ?? guide?.zhName;
    return Scaffold(
      appBar: AppBar(title: Text(title == null ? '赛道资料' : '$title · 赛道资料')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (profile != null)
            Reveal(index: 0, child: _TrackProfileHero(profile: profile, guide: guide))
          else if (guide != null)
            Reveal(index: 0, child: _TrackHero(guide: guide))
          else
            Reveal(
              index: 0,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trackName, style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Text(
                        '该赛道暂无内置资料。资料库已收录 ${trackProfiles.length} 条主流赛道的赛道图与规格，'
                        '并整理了蒙扎、勒芒、银石、斯帕四条赛道的逐弯攻略。',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (guide != null) ...[
            const SizedBox(height: 16),
            Text('刹车点与走线', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            for (var index = 0; index < guide.corners.length; index++)
              Reveal(
                index: 1,
                child: _CornerCard(number: index + 1, corner: guide.corners[index]),
              ),
            const SizedBox(height: 16),
            Text('各游戏调教建议', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final setup in guide.setups)
              Reveal(index: 2, child: _SetupCard(setup: setup)),
            const SizedBox(height: 16),
          ] else if (profile != null) ...[
            const SizedBox(height: 16),
            Reveal(
              index: 1,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome_motion, color: theme.colorScheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '赛道图与规格数据已收录，逐弯刹车点与调教攻略仍在整理中。',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(AppStrings.garageAtTrack, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          AsyncValueView<List<GameSession>>(
            value: sessions,
            isEmpty: (items) => items.isEmpty,
            emptyBuilder: (context) => const EmptyView(
              title: '本赛道还没有比赛记录',
              icon: Icons.sports_motorsports_outlined,
            ),
            onRetry: () => ref.invalidate(garageSessionsProvider(filter)),
            builder: (items) => Column(
              children: [
                for (final session in items)
                  Reveal(
                    index: 3,
                    child: Card(
                      child: ListTile(
                        onTap: () => context.go('/garage/${session.id}'),
                        title: Text('${session.trackName} · ${session.carName}'),
                        subtitle: Text(
                          '${session.game} · ${session.sessionTypeLabel} · ${fmtDateTime(session.startedAt)}',
                        ),
                        trailing: Text(fmtLap(session.bestLapMs)),
                      ),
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

/// 赛道图鉴头图：高清赛道图 + 规格 + 简介。
class _TrackProfileHero extends StatelessWidget {
  const _TrackProfileHero({required this.profile, this.guide});

  final TrackProfile profile;
  final TrackGuide? guide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    profile.zhName,
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    profile.name,
                    style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.all(8),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(
                    profile.mapAsset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.map_outlined, size: 48),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatChip(label: '赛道长度', value: fmtTrackLength(profile.lengthM)),
                _StatChip(label: '弯道', value: '${profile.turns}'),
                _StatChip(label: '落差', value: fmtElevation(profile.elevationM)),
                _StatChip(label: 'FIA 等级', value: profile.fiaGrade),
                if (guide != null) ...[
                  _StatChip(label: '比赛', value: guide!.raceFormat),
                  _StatChip(label: '圈速纪录', value: guide!.lapRecord),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(
              guide?.character ?? profile.intro,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.place_outlined, size: 14, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    profile.location,
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '赛道图与规格来源：51GT3 赛道数据库',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackHero extends StatelessWidget {
  const _TrackHero({required this.guide});

  final TrackGuide guide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(guide.zhName, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    guide.name,
                    style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatChip(label: '赛道长度', value: fmtTrackLength(guide.lengthM)),
                _StatChip(label: '弯道', value: '${guide.turns}'),
                _StatChip(label: '比赛', value: guide.raceFormat),
                _StatChip(label: '圈速纪录', value: guide.lapRecord),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              guide.character,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _CornerCard extends StatelessWidget {
  const _CornerCard({required this.number, required this.corner});

  final int number;
  final CornerGuide corner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    '$number',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    corner.zhName,
                    style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  corner.name,
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _GuideLine(icon: Icons.speed, label: '刹车', value: corner.brake),
            _GuideLine(icon: Icons.route_outlined, label: '走线', value: corner.line),
            _GuideLine(icon: Icons.lightbulb_outline, label: '提示', value: corner.tip),
          ],
        ),
      ),
    );
  }
}

class _GuideLine extends StatelessWidget {
  const _GuideLine({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 13, color: theme.colorScheme.primary.withValues(alpha: 0.8)),
          const SizedBox(width: 6),
          SizedBox(
            width: 30,
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _SetupCard extends StatelessWidget {
  const _SetupCard({required this.setup});

  final GameSetupGuide setup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tune, size: 15, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  setup.game,
                  style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final item in setup.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.7),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(item, style: theme.textTheme.bodySmall?.copyWith(height: 1.5)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

