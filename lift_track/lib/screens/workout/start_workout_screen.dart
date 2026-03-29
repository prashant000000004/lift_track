// lib/screens/workout/start_workout_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/hive_models.dart';
import '../../providers/user_provider.dart';
import '../../providers/template_provider.dart';
import '../../providers/workout_session_provider.dart';
import '../../theme/app_theme.dart';
import 'active_workout_screen.dart';

class StartWorkoutScreen extends StatefulWidget {
  const StartWorkoutScreen({super.key});

  @override
  State<StartWorkoutScreen> createState() => _StartWorkoutScreenState();
}

class _StartWorkoutScreenState extends State<StartWorkoutScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<UserProvider>().activeUserId;
      if (uid != null) context.read<TemplateProvider>().loadSplits(uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;

    return Scaffold(
      appBar: AppBar(title: const Text('Start Workout')),
      body: Consumer2<UserProvider, TemplateProvider>(
        builder: (ctx, userProv, templateProv, _) {
          final splits = templateProv.splits;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _QuickStartCard(onTap: () => _startEmpty(context, userProv)),
              const SizedBox(height: 16),
              Text('FROM TEMPLATE', style: TextStyle(
                color: mutedColor, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5,
              )),
              const SizedBox(height: 12),
              if (splits.isEmpty)
                Center(child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text('No templates yet.\nCreate one in the Templates tab.',
                    style: TextStyle(color: mutedColor), textAlign: TextAlign.center),
                ))
              else
                ...splits.map((split) => _SplitSection(
                  split: split, templateProv: templateProv, userId: userProv.activeUserId!,
                )),
            ],
          );
        },
      ),
    );
  }

  void _startEmpty(BuildContext context, UserProvider userProv) async {
    final userId = userProv.activeUserId;
    if (userId == null) return;
    await context.read<WorkoutSessionProvider>().startSession(userId: userId);
    if (!context.mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ActiveWorkoutScreen()));
  }
}

class _QuickStartCard extends StatelessWidget {
  final VoidCallback onTap;
  const _QuickStartCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.card : AppColors.lightCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.5),
        ),
        child: Row(children: [
          const Icon(Icons.add_circle, color: AppColors.primary, size: 32),
          const SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Quick Start', style: TextStyle(
              color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
              fontSize: 16, fontWeight: FontWeight.w700)),
            Text('Start empty session', style: TextStyle(
              color: isDark ? AppColors.textMuted : AppColors.lightTextMuted, fontSize: 13)),
          ]),
        ]),
      ),
    );
  }
}

class _SplitSection extends StatelessWidget {
  final WorkoutSplitModel split;
  final TemplateProvider templateProv;
  final String userId;
  const _SplitSection({required this.split, required this.templateProv, required this.userId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final days = templateProv.getDays(split.id);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(split.name, style: TextStyle(
          color: isDark ? AppColors.textSecondary : AppColors.lightTextSecondary,
          fontSize: 14, fontWeight: FontWeight.w600,
        )),
      ),
      ...days.map((day) {
        final dayExercises = templateProv.getDayExercises(day.id);
        return _DayCard(
          day: day, exerciseCount: dayExercises.length,
          onTap: () => _startFromTemplate(context, day, dayExercises),
        );
      }),
      const SizedBox(height: 8),
    ]);
  }

  void _startFromTemplate(BuildContext context, WorkoutDayTemplateModel day,
      List<WorkoutDayExerciseModel> dayExercises) async {
    final sessionProv = context.read<WorkoutSessionProvider>();
    final exerciseIds = dayExercises.map((de) => de.exerciseId).toList();
    await sessionProv.startSession(userId: userId, workoutDayTemplateId: day.id, exerciseIds: exerciseIds);
    await sessionProv.autoFillLastSession(userId, day.id);
    if (!context.mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ActiveWorkoutScreen()));
  }
}

class _DayCard extends StatelessWidget {
  final WorkoutDayTemplateModel day;
  final int exerciseCount;
  final VoidCallback onTap;
  const _DayCard({required this.day, required this.exerciseCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.card : AppColors.lightCard,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.fitness_center, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(day.name, style: TextStyle(
              color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
              fontSize: 16, fontWeight: FontWeight.w600)),
            Text('$exerciseCount exercises', style: TextStyle(
              color: isDark ? AppColors.textMuted : AppColors.lightTextMuted, fontSize: 13)),
          ])),
          Icon(Icons.chevron_right, color: isDark ? AppColors.textMuted : AppColors.lightTextMuted),
        ]),
      ),
    );
  }
}
