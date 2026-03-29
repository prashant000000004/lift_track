// lib/screens/workout/active_workout_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/hive_models.dart';
import '../../providers/workout_session_provider.dart';
import '../../providers/template_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/rest_timer_provider.dart';
import '../../repositories/workout_repository.dart';
import '../../services/analytics_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../exercises/exercise_picker_screen.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  late Timer _timer;
  Duration _elapsed = Duration.zero;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Compute elapsed from session start time
    final sessionProv = context.read<WorkoutSessionProvider>();
    final startTime = sessionProv.sessionStartTime;
    if (startTime != null) {
      _elapsed = DateTime.now().difference(startTime);
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _notesController.dispose();
    super.dispose();
  }

  String get _timerText {
    final h = _elapsed.inHours;
    final m = _elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = _elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showExitOptions(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_timerText, style: const TextStyle(
            color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: 1,
          )),
          leading: IconButton(icon: const Icon(Icons.close), onPressed: () => _showExitOptions(context)),
          actions: [
            Consumer<WorkoutSessionProvider>(
              builder: (_, prov, __) => Container(
                margin: const EdgeInsets.only(right: 8),
                child: Center(child: VolumeChip(volume: prov.getTotalSessionVolume(), showInTons: true)),
              ),
            ),
            TextButton(
              onPressed: () => _finishWorkout(context),
              child: const Text('Finish', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ],
        ),
        body: Consumer2<WorkoutSessionProvider, TemplateProvider>(
          builder: (ctx, sessionProv, templateProv, _) {
            final entries = sessionProv.entries;
            return Column(
              children: [
                // Rest timer bar
                Consumer<RestTimerProvider>(
                  builder: (_, restProv, __) {
                    if (!restProv.isRunning && !restProv.finished) return const SizedBox();
                    return RestTimerBar(
                      displayTime: restProv.displayTime,
                      progress: restProv.progress,
                      finished: restProv.finished,
                      onStop: restProv.stop,
                      onAdd30: () => restProv.addTime(30),
                    );
                  },
                ),
                Expanded(
                  child: entries.isEmpty
                      ? EmptyState(
                          icon: Icons.add_circle_outline,
                          title: 'No exercises yet',
                          subtitle: 'Tap "Add Exercise" to get started',
                          actionLabel: 'Add Exercise',
                          onAction: () => _addExercise(context, sessionProv),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: entries.length + 2, // +1 for add button, +1 for discard
                          itemBuilder: (ctx, i) {
                            if (i == entries.length) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: OutlinedButton.icon(
                                  onPressed: () => _addExercise(context, sessionProv),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add Exercise'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: const BorderSide(color: AppColors.primary),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              );
                            }
                            if (i == entries.length + 1) {
                              // Prominent discard button
                              return Padding(
                                padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
                                child: TextButton.icon(
                                  onPressed: () => _confirmCancel(context),
                                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                  label: const Text('Discard Workout', style: TextStyle(color: AppColors.error)),
                                ),
                              );
                            }
                            return _ExerciseCard(entry: entries[i]);
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showExitOptions(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 8),
        Container(width: 40, height: 4, decoration: BoxDecoration(
          color: Colors.grey, borderRadius: BorderRadius.circular(2),
        )),
        const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.check_circle, color: AppColors.success),
          title: const Text('Finish Workout', style: TextStyle(fontWeight: FontWeight.w600)),
          subtitle: const Text('Save and complete this session'),
          onTap: () { Navigator.pop(context); _finishWorkout(context); },
        ),
        ListTile(
          leading: const Icon(Icons.pause_circle_outline, color: AppColors.accent),
          title: const Text('Keep Going', style: TextStyle(fontWeight: FontWeight.w600)),
          subtitle: const Text('Continue your workout'),
          onTap: () => Navigator.pop(context),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.delete_forever, color: AppColors.error),
          title: const Text('Discard Workout', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
          subtitle: const Text('All logged sets will be deleted'),
          onTap: () { Navigator.pop(context); _confirmCancel(context); },
        ),
        const SizedBox(height: 16),
      ])),
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? AppColors.surface : AppColors.lightSurface,
        title: const Text('Discard Workout?'),
        content: const Text('All logged sets will be permanently deleted. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep Going')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (result == true && context.mounted) {
      final restProv = context.read<RestTimerProvider>();
      restProv.stop();
      await context.read<WorkoutSessionProvider>().cancelSession();
      if (context.mounted) Navigator.pop(context);
    }
  }

  void _addExercise(BuildContext context, WorkoutSessionProvider sessionProv) async {
    final exerciseId = await Navigator.push<String>(
      context, MaterialPageRoute(builder: (_) => const ExercisePickerScreen()),
    );
    if (exerciseId != null && context.mounted) {
      await sessionProv.addExerciseToSession(exerciseId);
    }
  }

  void _finishWorkout(BuildContext context) async {
    // Show notes dialog before finishing
    final notes = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? AppColors.surface : AppColors.lightSurface,
        title: const Text('Workout Notes'),
        content: TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'How did it go? (optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, ''), child: const Text('Skip')),
          ElevatedButton(onPressed: () => Navigator.pop(context, _notesController.text), child: const Text('Save')),
        ],
      ),
    );

    if (!context.mounted) return;
    final prov = context.read<WorkoutSessionProvider>();
    final analyticsProv = context.read<AnalyticsProvider>();
    final userId = context.read<UserProvider>().activeUserId;
    final restProv = context.read<RestTimerProvider>();
    restProv.stop();

    await prov.finishSession(
      durationMinutes: _elapsed.inMinutes,
      notes: (notes?.isNotEmpty == true) ? notes : null,
    );

    if (userId != null && context.mounted) {
      await analyticsProv.load(userId);
    }
    if (context.mounted) Navigator.pop(context);
  }
}

class _ExerciseCard extends StatefulWidget {
  final ExerciseEntryModel entry;
  const _ExerciseCard({required this.entry});

  @override
  State<_ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<_ExerciseCard> {
  final ExerciseRepository _exRepo = ExerciseRepository();
  final AnalyticsService _analyticsService = AnalyticsService();
  ExerciseModel? _exercise;
  final _weightCtrl = TextEditingController();
  final _repsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _exercise = _exRepo.getById(widget.entry.exerciseId);
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _repsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;
    final settings = context.read<SettingsProvider>();

    return Consumer<WorkoutSessionProvider>(
      builder: (ctx, sessionProv, _) {
        final sets = sessionProv.getSetsForEntry(widget.entry.id);
        final isSuggestions = sets.isNotEmpty && sets.first.id.startsWith('suggestion_');

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_exercise?.name ?? 'Unknown', style: TextStyle(
                    color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
                    fontSize: 17, fontWeight: FontWeight.w700,
                  )),
                  if (_exercise != null) MuscleGroupBadge(group: _exercise!.muscleGroup),
                ])),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: AppColors.error.withValues(alpha: 0.7), size: 20),
                  onPressed: () => sessionProv.removeExerciseFromSession(widget.entry.id),
                ),
              ]),
            ),
            // Column headers
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                const SizedBox(width: 32, child: Text('SET', style: _headerStyle)),
                const SizedBox(width: 8),
                Expanded(child: Text('WEIGHT (${settings.weightLabel})', style: _headerStyle, textAlign: TextAlign.center)),
                const SizedBox(width: 8),
                const Expanded(child: Text('REPS', style: _headerStyle, textAlign: TextAlign.center)),
                const SizedBox(width: 40),
              ]),
            ),
            const SizedBox(height: 4),
            if (isSuggestions)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text('↑ Last session (tap to confirm)',
                  style: TextStyle(color: AppColors.accent.withValues(alpha: 0.7), fontSize: 11)),
              ),
            ...sets.asMap().entries.map((e) => _SetRow(
              setNum: e.key + 1, set: e.value,
              entryId: widget.entry.id, exerciseId: widget.entry.exerciseId,
              isSuggestion: e.value.id.startsWith('suggestion_'),
            )),
            // Add set buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(children: [
                Expanded(child: _AddSetButton(label: '+ SET', color: AppColors.primary,
                  onTap: () => _showLogSetSheet(context, isDropSet: false))),
                const SizedBox(width: 8),
                Expanded(child: _AddSetButton(label: '+ DROP', color: AppColors.dropSet,
                  onTap: () => _showLogSetSheet(context, isDropSet: true))),
              ]),
            ),
          ]),
        );
      },
    );
  }

  static const _headerStyle = TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1);

  void _showLogSetSheet(BuildContext context, {required bool isDropSet}) {
    final sessionProv = context.read<WorkoutSessionProvider>();
    final settings = context.read<SettingsProvider>();
    final sets = sessionProv.getSetsForEntry(widget.entry.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final lastReal = sets.lastWhere(
      (s) => !s.id.startsWith('suggestion_'),
      orElse: () {
        final sugg = sets.lastWhere((_) => true, orElse: () => _emptySet());
        return sugg;
      },
    );

    _weightCtrl.text = lastReal.weight > 0 ? settings.displayWeight(lastReal.weight).toStringAsFixed(1) : '';
    _repsCtrl.text = lastReal.reps > 0 ? lastReal.reps.toString() : '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
          Row(children: [
            Text(isDropSet ? 'Log Drop Set' : 'Log Set', style: TextStyle(
              color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
              fontSize: 18, fontWeight: FontWeight.w700,
            )),
            if (isDropSet) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.dropSet.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(6)),
                child: const Text('DROP SET', style: TextStyle(color: AppColors.dropSet, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ]),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: NumericField(controller: _weightCtrl, label: 'Weight', suffix: settings.weightLabel, allowDecimal: true)),
            const SizedBox(width: 16),
            Expanded(child: NumericField(controller: _repsCtrl, label: 'Reps')),
          ]),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: isDropSet ? AppColors.dropSet : AppColors.primary),
              onPressed: () => _logSet(context, isDropSet),
              child: Text(isDropSet ? 'LOG DROP SET' : 'LOG SET'),
            ),
          ),
        ]),
      ),
    );
  }

  void _logSet(BuildContext context, bool isDropSet) async {
    final settings = context.read<SettingsProvider>();
    final displayWeight = double.tryParse(_weightCtrl.text) ?? 0;
    final weight = settings.toKg(displayWeight);
    final reps = int.tryParse(_repsCtrl.text) ?? 0;

    if (weight <= 0 || reps <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid weight and reps'), backgroundColor: AppColors.error),
      );
      return;
    }

    final sessionProv = context.read<WorkoutSessionProvider>();
    final userId = context.read<UserProvider>().activeUserId ?? '';

    // Check for PR before logging
    final preBestWeight = _analyticsService.getExerciseAnalytics(widget.entry.exerciseId, userId).bestWeight;
    final preBestVolume = _analyticsService.getExerciseAnalytics(widget.entry.exerciseId, userId).bestVolumeSingleSet;

    await sessionProv.logSet(
      exerciseEntryId: widget.entry.id,
      weight: weight, reps: reps, isDropSet: isDropSet,
    );

    if (context.mounted) Navigator.pop(context);

    // PR check
    if (weight > preBestWeight || (weight * reps) > preBestVolume) {
      if (context.mounted) {
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Row(children: [
            Icon(Icons.emoji_events, color: Colors.black, size: 20),
            SizedBox(width: 8),
            Text('🎉 NEW PERSONAL RECORD!', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
          ]),
          backgroundColor: const Color(0xFFFFD700),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 3),
        ));
      }
    }

    // Auto-start rest timer
    if (context.mounted) {
      final settingsProv = context.read<SettingsProvider>();
      final restProv = context.read<RestTimerProvider>();
      if (settingsProv.autoStartRestTimer) {
        restProv.setDuration(settingsProv.restTimerDuration);
        restProv.start();
      }
    }
  }

  SetEntryModel _emptySet() => SetEntryModel(
    id: '', exerciseEntryId: '', weight: 0, reps: 0, createdAt: DateTime.now(),
  );
}

class _SetRow extends StatelessWidget {
  final int setNum;
  final SetEntryModel set;
  final String entryId;
  final String exerciseId;
  final bool isSuggestion;

  const _SetRow({
    required this.setNum, required this.set, required this.entryId,
    required this.exerciseId, required this.isSuggestion,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.read<SettingsProvider>();

    return GestureDetector(
      onTap: isSuggestion ? () => _confirmSuggestion(context) : null,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: isSuggestion ? AppColors.accent.withValues(alpha: 0.05)
              : set.isDropSet ? AppColors.dropSet.withValues(alpha: 0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isSuggestion ? Border.all(color: AppColors.accent.withValues(alpha: 0.2)) : null,
        ),
        child: Row(children: [
          SizedBox(width: 32, child: set.isDropSet
              ? const Icon(Icons.arrow_downward, size: 14, color: AppColors.dropSet)
              : Text('$setNum', style: TextStyle(
                  color: isDark ? AppColors.textMuted : AppColors.lightTextMuted, fontWeight: FontWeight.w600))),
          const SizedBox(width: 8),
          Expanded(child: Text(
            set.weight > 0 ? settings.displayWeight(set.weight).toStringAsFixed(1) : '-',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSuggestion ? AppColors.accent : (isDark ? AppColors.textPrimary : AppColors.lightTextPrimary),
              fontSize: 17, fontWeight: FontWeight.w600,
            ),
          )),
          const SizedBox(width: 8),
          Expanded(child: Text(
            set.reps > 0 ? set.reps.toString() : '-',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSuggestion ? AppColors.accent : (isDark ? AppColors.textPrimary : AppColors.lightTextPrimary),
              fontSize: 17, fontWeight: FontWeight.w600,
            ),
          )),
          SizedBox(width: 40, child: isSuggestion
              ? const Icon(Icons.check_circle_outline, size: 18, color: AppColors.accent)
              : IconButton(
                  icon: Icon(Icons.close, size: 16, color: isDark ? AppColors.textMuted : AppColors.lightTextMuted),
                  onPressed: () => context.read<WorkoutSessionProvider>().removeSet(entryId, set.id),
                  padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                )),
        ]),
      ),
    );
  }

  void _confirmSuggestion(BuildContext context) async {
    final prov = context.read<WorkoutSessionProvider>();
    await prov.logSet(
      exerciseEntryId: entryId,
      weight: set.weight, reps: set.reps,
      isDropSet: set.isDropSet, rpe: set.rpe,
    );

    if (context.mounted) {
      final settingsProv = context.read<SettingsProvider>();
      final restProv = context.read<RestTimerProvider>();
      if (settingsProv.autoStartRestTimer) {
        restProv.setDuration(settingsProv.restTimerDuration);
        restProv.start();
      }
    }
  }
}

class _AddSetButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _AddSetButton({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(
          color: color, fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: 0.5,
        )),
      ),
    );
  }
}
