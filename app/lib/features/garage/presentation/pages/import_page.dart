import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/providers.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/reveal.dart';
import '../../data/import/local_game_scanner.dart';
import '../../domain/entities/garage_entities.dart';
import '../providers/garage_providers.dart';

class ImportPage extends ConsumerStatefulWidget {
  const ImportPage({super.key});

  @override
  ConsumerState<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends ConsumerState<ImportPage> {
  ImportPreview? _preview;
  ImportResult? _result;
  LocalGameScan? _scan;
  ConflictPolicy _policy = ConflictPolicy.skip;
  String? _fileName;
  bool _busy = false;
  bool _scanning = false;

  Future<void> _scanLocal() async {
    setState(() => _scanning = true);
    try {
      final scan = await ref.read(localGameScannerProvider).scan();
      if (!mounted) return;
      _applyScan(scan, emptyHint: '未在本地默认目录找到可导入的成绩');
    } catch (error) {
      if (!mounted) return;
      _showMessage('扫描失败：$error');
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  /// 选择游戏根目录（如 Steam 安装目录），自动识别游戏并扫描其成绩。
  Future<void> _pickGameFolder() async {
    final path = await FilePicker.platform.getDirectoryPath(
      dialogTitle: '选择游戏根目录',
    );
    if (path == null || path.isEmpty) return;
    setState(() => _scanning = true);
    try {
      final scan = await ref
          .read(localGameScannerProvider)
          .scan(extraDirectories: [path]);
      if (!mounted) return;
      final picked = scan.sources.isEmpty ? null : scan.sources.last;
      final gameLabel = switch (picked?.game) {
        'AC' => 'Assetto Corsa',
        'ACC' => 'Assetto Corsa Competizione',
        'LMU' => 'Le Mans Ultimate',
        _ => null,
      };
      _applyScan(scan, emptyHint: '未识别到游戏成绩，请确认选择的是游戏根目录');
      if (!scan.hasSessions) return;
      _showMessage(
        gameLabel == null
            ? '已读取 ${scan.preview.sessions.length} 条成绩'
            : '已识别 $gameLabel，读取 ${scan.preview.sessions.length} 条成绩',
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage('扫描失败：$error');
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  void _applyScan(LocalGameScan scan, {required String emptyHint}) {
    setState(() {
      _scan = scan;
      _result = null;
      _preview = scan.hasSessions ? scan.preview : null;
      _fileName = scan.hasSessions
          ? '本地扫描 · ${scan.preview.sessions.length} 条'
          : null;
    });
    if (!scan.hasSessions) _showMessage(emptyHint);
  }

  Future<void> _pickFile() async {
    setState(() => _busy = true);
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'xml', 'csv'],
      );
      final file = picked?.files.single;
      if (file == null || file.path == null) return;
      final preview = await ref
          .read(garageRepositoryProvider)
          .previewFile(file.path!);
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _result = null;
        _fileName = file.name;
      });
      if (!preview.canImport) {
        _showMessage(AppStrings.importEmpty);
      }
    } catch (error) {
      if (!mounted) return;
      _showMessage(
        error is AppException ? error.userMessage : '文件读取失败，请确认格式与大小',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final preview = _preview;
    if (preview == null || !preview.canImport) return;
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(garageRepositoryProvider)
          .importSessions(preview.sessions, policy: _policy);
      invalidateGarage(ref);
      if (!mounted) return;
      setState(() {
        _result = result;
        _preview = null;
      });
    } catch (error) {
      if (!mounted) return;
      _showMessage(error is AppException ? error.userMessage : '导入失败，请稍后重试');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.importTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Reveal(
            index: 0,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.pickFileHint,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        FilledButton.icon(
                          onPressed: _busy ? null : _pickFile,
                          icon: const Icon(Icons.folder_open),
                          label: const Text(AppStrings.pickFile),
                        ),
                        if (_busy) ...[
                          const SizedBox(width: 16),
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ],
                      ],
                    ),
                    if (_fileName != null) ...[
                      const SizedBox(height: 8),
                      Text(_fileName!, style: theme.textTheme.labelSmall),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Reveal(
            index: 1,
            child: _LocalScanCard(
              scan: _scan,
              scanning: _scanning,
              onScan: _scanning || _busy ? null : _scanLocal,
              onPickFolder: _scanning || _busy ? null : _pickGameFolder,
            ),
          ),
          const SizedBox(height: 12),
          if (_preview != null) ...[
            Reveal(
              index: 2,
              child: _PreviewCard(
                preview: _preview!,
                policy: _policy,
                onPolicyChanged: (policy) => setState(() => _policy = policy),
                busy: _busy,
                onImport: _import,
                onCancel: () => setState(() {
                  _preview = null;
                  _fileName = null;
                }),
              ),
            ),
          ],
          if (_result != null) ...[
            const SizedBox(height: 12),
            Reveal(
              index: 3,
              child: _ResultCard(
                result: _result!,
                onContinue: () => setState(() {
                  _result = null;
                  _fileName = null;
                }),
                onViewGarage: () => context.go('/garage'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.preview,
    required this.policy,
    required this.onPolicyChanged,
    required this.busy,
    required this.onImport,
    required this.onCancel,
  });

  final ImportPreview preview;
  final ConflictPolicy policy;
  final ValueChanged<ConflictPolicy> onPolicyChanged;
  final bool busy;
  final VoidCallback onImport;
  final VoidCallback onCancel;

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
              children: [
                Expanded(
                  child: Text(
                    AppStrings.preview,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  '${preview.format} · ${preview.sessions.length} 条',
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (preview.warnings.isNotEmpty)
              _IssueList(
                title: AppStrings.importWarnings,
                color: Colors.orange,
                items: preview.warnings,
              ),
            if (preview.errors.isNotEmpty)
              _IssueList(
                title: AppStrings.importErrors,
                color: theme.colorScheme.error,
                items: [
                  for (final issue in preview.errors.take(6)) issue.display,
                ],
              ),
            const SizedBox(height: 8),
            for (final session in preview.sessions.take(20))
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.sports_motorsports_outlined),
                title: Text('${session.trackName} · ${session.carName}'),
                subtitle: Text(
                  '${sessionTypeLabelOf(session.sessionType)} · ${fmtDateTime(session.startedAt)} · ${fmtLapCount(session.lapCount)} 圈 · ${fmtLap(session.effectiveBestLapMs)}',
                ),
              ),
            if (preview.sessions.length > 20)
              Text(
                '仅展示前 20 条，共 ${preview.sessions.length} 条',
                style: theme.textTheme.labelSmall,
              ),
            const SizedBox(height: 12),
            Text(AppStrings.conflictPolicy, style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            SegmentedButton<ConflictPolicy>(
              segments: const [
                ButtonSegment(
                  value: ConflictPolicy.skip,
                  label: Text(AppStrings.policySkip),
                ),
                ButtonSegment(
                  value: ConflictPolicy.overwrite,
                  label: Text(AppStrings.policyOverwrite),
                ),
              ],
              selected: {policy},
              showSelectedIcon: false,
              onSelectionChanged: (selection) =>
                  onPolicyChanged(selection.first),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: busy || !preview.canImport ? null : onImport,
                  icon: const Icon(Icons.download_done),
                  label: const Text(AppStrings.startImport),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: busy ? null : onCancel,
                  child: const Text(AppStrings.cancel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalScanCard extends StatelessWidget {
  const _LocalScanCard({
    required this.scan,
    required this.scanning,
    required this.onScan,
    required this.onPickFolder,
  });

  final LocalGameScan? scan;
  final bool scanning;
  final VoidCallback? onScan;
  final VoidCallback? onPickFolder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.sports_esports_outlined,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('读取本地游戏数据', style: theme.textTheme.titleMedium),
                ),
                if (scanning)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '自动查找 Assetto Corsa / ACC / Le Mans Ultimate 的默认成绩目录；也可直接选择游戏根目录，自动识别游戏并读取成绩。',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onScan,
                  icon: scanning
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.travel_explore, size: 18),
                  label: Text(scanning ? '正在扫描…' : '扫描本地数据'),
                ),
                OutlinedButton.icon(
                  onPressed: onPickFolder,
                  icon: const Icon(Icons.folder_open, size: 18),
                  label: const Text('选择游戏根目录'),
                ),
              ],
            ),
            if (scan != null) ...[
              const SizedBox(height: 12),
              for (final source in scan!.sources)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 42,
                        child: Text(
                          source.game,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              source.label,
                              style: theme.textTheme.labelMedium,
                            ),
                            Text(
                              source.directory == null
                                  ? source.statusText
                                  : '${source.statusText} · ${source.directory}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: muted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        source.fileCount > 0
                            ? Icons.check_circle_outline
                            : Icons.remove_circle_outline,
                        size: 18,
                        color: source.fileCount > 0
                            ? theme.colorScheme.primary
                            : muted,
                      ),
                    ],
                  ),
                ),
              for (final note in scan!.notes)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    note,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.orange,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.result,
    required this.onContinue,
    required this.onViewGarage,
  });

  final ImportResult result;
  final VoidCallback onContinue;
  final VoidCallback onViewGarage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.importDone, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(result.summary),
            if (result.issues.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (final issue in result.issues.take(6))
                Text(
                  issue.display,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: onViewGarage,
                  icon: const Icon(Icons.list_alt),
                  label: const Text('查看数据'),
                ),
                OutlinedButton.icon(
                  onPressed: onContinue,
                  icon: const Icon(Icons.upload_file),
                  label: const Text(AppStrings.importAnother),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IssueList extends StatelessWidget {
  const _IssueList({
    required this.title,
    required this.color,
    required this.items,
  });

  final String title;
  final Color color;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(color: color),
          ),
          for (final item in items.take(6))
            Text(
              '· $item',
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
        ],
      ),
    );
  }
}
