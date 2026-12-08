import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/providers.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/garage_entities.dart';
import '../providers/garage_providers.dart';

class SessionFormPage extends ConsumerStatefulWidget {
  const SessionFormPage({super.key, this.initial});

  /// 传入时为编辑模式。
  final GameSessionDetail? initial;

  @override
  ConsumerState<SessionFormPage> createState() => _SessionFormPageState();
}

class _SessionFormPageState extends ConsumerState<SessionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _trackController = TextEditingController();
  final _carController = TextEditingController();
  final _lapCountController = TextEditingController();
  final _bestLapController = TextEditingController();
  final _averageLapController = TextEditingController();
  final _positionController = TextEditingController();
  final _totalTimeController = TextEditingController();
  final _notesController = TextEditingController();
  final _lapsController = TextEditingController();

  String _game = 'ACC';
  String _sessionType = 'practice';
  late DateTime _startedAt = DateTime.now();
  bool _saving = false;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final detail = widget.initial;
    if (detail == null) return;
    final session = detail.session;
    _game = session.game;
    _sessionType = session.sessionType;
    _startedAt = session.startedAt.toLocal();
    _trackController.text = session.trackName;
    _carController.text = session.carName;
    _lapCountController.text = session.lapCount?.toString() ?? '';
    _bestLapController.text = session.bestLapMs == null ? '' : fmtLap(session.bestLapMs);
    _averageLapController.text = session.averageLapMs == null ? '' : fmtLap(session.averageLapMs);
    _positionController.text = session.position?.toString() ?? '';
    _totalTimeController.text = session.totalTimeMs == null ? '' : fmtRaceDuration(session.totalTimeMs);
    _notesController.text = session.notes ?? '';
    _lapsController.text = detail.laps.map((lap) => fmtLap(lap.lapTimeMs)).join('\n');
  }

  @override
  void dispose() {
    _trackController.dispose();
    _carController.dispose();
    _lapCountController.dispose();
    _bestLapController.dispose();
    _averageLapController.dispose();
    _positionController.dispose();
    _totalTimeController.dispose();
    _notesController.dispose();
    _lapsController.dispose();
    super.dispose();
  }

  Future<void> _pickStartedAt() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startedAt),
    );
    if (time == null || !mounted) return;
    setState(() {
      _startedAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      _showMessage(AppStrings.formInvalid);
      return;
    }
    if (_startedAt.isAfter(DateTime.now().add(const Duration(minutes: 5)))) {
      _showMessage('开始时间不能晚于当前时间');
      return;
    }

    final lapTimes = _lapsController.text
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final laps = <GameLapDraft>[];
    for (var index = 0; index < lapTimes.length; index++) {
      final ms = parseLapInput(lapTimes[index]);
      if (ms == null) {
        _showMessage('第 ${index + 1} 圈圈速格式不正确');
        return;
      }
      laps.add(GameLapDraft(lapNumber: index + 1, lapTimeMs: ms));
    }

    final lapCount = _lapCountController.text.trim().isEmpty
        ? null
        : int.tryParse(_lapCountController.text.trim());
    final position = _positionController.text.trim().isEmpty
        ? null
        : int.tryParse(_positionController.text.trim());

    final draft = GameSessionDraft(
      game: _game,
      trackName: _trackController.text,
      carName: _carController.text,
      sessionType: _sessionType,
      startedAt: _startedAt.toUtc(),
      lapCount: lapCount,
      bestLapMs: parseLapInput(_bestLapController.text),
      averageLapMs: parseLapInput(_averageLapController.text),
      position: position,
      totalTimeMs: parseLapInput(_totalTimeController.text),
      notes: _notesController.text,
      source: widget.initial?.session.source ?? 'manual',
      laps: laps,
    );

    setState(() => _saving = true);
    try {
      await ref.read(garageRepositoryProvider).saveDraft(
            draft,
            id: widget.initial?.session.id,
          );
      invalidateGarage(ref);
      if (!mounted) return;
      _showMessage(AppStrings.saved);
      if (_isEditing) {
        Navigator.of(context).pop(true);
      } else {
        context.go('/garage');
      }
    } catch (error) {
      if (!mounted) return;
      _showMessage(error is AppException ? error.userMessage : '保存失败，请稍后重试');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final tracks = ref.watch(garageTracksProvider).valueOrNull ?? const <String>[];
    final games = <String>{'ACC', 'LMU', 'AC', 'OTHER', _game}.toList();
    const sessionTypes = ['practice', 'qualifying', 'race', 'other'];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? AppStrings.editSession : AppStrings.newSession),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _game,
              decoration: const InputDecoration(labelText: AppStrings.game, border: OutlineInputBorder()),
              items: [
                for (final game in games)
                  DropdownMenuItem(value: game, child: Text(game)),
              ],
              onChanged: (value) => setState(() => _game = value ?? _game),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _trackController,
              decoration: const InputDecoration(
                labelText: '${AppStrings.track} *',
                border: OutlineInputBorder(),
                helperText: '1-60 个字符',
              ),
              maxLength: 60,
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return '请填写赛道';
                if (text.length > 60) return '赛道名称过长';
                return null;
              },
            ),
            if (tracks.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final track in tracks.take(8))
                    ActionChip(
                      label: Text(track),
                      onPressed: () => _trackController.text = track,
                    ),
                ],
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _carController,
              decoration: const InputDecoration(
                labelText: '${AppStrings.car} *',
                border: OutlineInputBorder(),
              ),
              maxLength: 60,
              validator: (value) => (value?.trim().isEmpty ?? true) ? '请填写车型' : null,
            ),
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              initialValue: _sessionType,
              decoration: const InputDecoration(labelText: AppStrings.sessionType, border: OutlineInputBorder()),
              items: [
                for (final type in sessionTypes)
                  DropdownMenuItem(value: type, child: Text(sessionTypeLabelOf(type))),
              ],
              onChanged: (value) => setState(() => _sessionType = value ?? _sessionType),
            ),
            const SizedBox(height: 12),
            InputDecorator(
              decoration: const InputDecoration(
                labelText: AppStrings.startedAt,
                border: OutlineInputBorder(),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(fmtDateTime(_startedAt.toUtc()))),
                  TextButton.icon(
                    onPressed: _pickStartedAt,
                    icon: const Icon(Icons.event, size: 18),
                    label: const Text('修改'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _lapCountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: AppStrings.lapCount, border: OutlineInputBorder()),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return null;
                      final number = int.tryParse(text);
                      if (number == null || number < 1 || number > 9999) return '1-9999';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _positionController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: '${AppStrings.position}（${AppStrings.optional}）',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return null;
                      final number = int.tryParse(text);
                      if (number == null || number < 1 || number > 99) return '1-99';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _bestLapController,
              decoration: const InputDecoration(
                labelText: '${AppStrings.bestLap}（${AppStrings.optional}）',
                helperText: AppStrings.lapTimeHelp,
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return null;
                return parseLapInput(text) == null ? '格式不正确' : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _averageLapController,
              decoration: const InputDecoration(
                labelText: '${AppStrings.averageLap}（${AppStrings.optional}）',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return null;
                return parseLapInput(text) == null ? '格式不正确' : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _totalTimeController,
              decoration: const InputDecoration(
                labelText: '${AppStrings.totalTime}（${AppStrings.optional}）',
                helperText: '例：1:23:45.678',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return null;
                return parseLapInput(text) == null ? '格式不正确' : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lapsController,
              minLines: 3,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: '${AppStrings.lapTimes}（${AppStrings.optional}）',
                helperText: AppStrings.lapTimesHelp,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              minLines: 2,
              maxLines: 4,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: '${AppStrings.notes}（${AppStrings.optional}）',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: const Text(AppStrings.save),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
