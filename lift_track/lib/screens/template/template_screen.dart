// lib/screens/template/template_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/hive_models.dart';
import '../../providers/user_provider.dart';
import '../../providers/template_provider.dart';
import '../../repositories/workout_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../exercises/exercise_picker_screen.dart';

class TemplateScreen extends StatefulWidget {
  const TemplateScreen({super.key});

  @override
  State<TemplateScreen> createState() => _TemplateScreenState();
}

class _TemplateScreenState extends State<TemplateScreen> {
  final ExerciseRepository _exRepo = ExerciseRepository();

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

    return Scaffold(
      appBar: AppBar(title: const Text('Templates')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createSplit(context),
        child: const Icon(Icons.add),
      ),
      body: Consumer2<UserProvider, TemplateProvider>(
        builder: (ctx, userProv, templateProv, _) {
          final splits = templateProv.splits;
          if (splits.isEmpty) {
            return const EmptyState(
              icon: Icons.library_books_outlined,
              title: 'No workout splits',
              subtitle: 'Create a split to organize your workouts',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: splits.length,
            itemBuilder: (ctx, i) => _SplitCard(
              split: splits[i],
              exRepo: _exRepo,
            ),
          );
        },
      ),
    );
  }

  void _createSplit(BuildContext context) {
    final ctrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
        title: const Text('New Workout Split'),
        content: TextField(
          controller: ctrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g., Push Pull Legs'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              final uid = context.read<UserProvider>().activeUserId;
              if (uid != null) {
                await context.read<TemplateProvider>().createSplit(uid, ctrl.text.trim());
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class _SplitCard extends StatelessWidget {
  final WorkoutSplitModel split;
  final ExerciseRepository exRepo;
  const _SplitCard({required this.split, required this.exRepo});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final mutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;

    return Consumer<TemplateProvider>(
      builder: (ctx, templateProv, _) {
        final days = templateProv.getDays(split.id);
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
              child: Row(children: [
                Expanded(child: Text(split.name, style: TextStyle(
                  color: textColor, fontSize: 18, fontWeight: FontWeight.w700))),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: mutedColor),
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'rename', child: Text('Rename')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.error))),
                  ],
                  onSelected: (action) {
                    if (action == 'rename') _renameSplit(context, templateProv, split);
                    if (action == 'delete') _deleteSplit(context, templateProv, split);
                  },
                ),
              ]),
            ),
            // Days
            ...days.map((day) => _DayTile(
              day: day, exRepo: exRepo,
              templateProv: templateProv,
            )),
            // Add day button
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextButton.icon(
                onPressed: () => _addDay(context, templateProv),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Day'),
              ),
            ),
          ]),
        );
      },
    );
  }

  void _renameSplit(BuildContext context, TemplateProvider prov, WorkoutSplitModel split) {
    final ctrl = TextEditingController(text: split.name);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
        title: const Text('Rename Split'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              split.name = ctrl.text.trim();
              await prov.updateSplit(split);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteSplit(BuildContext context, TemplateProvider prov, WorkoutSplitModel split) {
    final uid = context.read<UserProvider>().activeUserId;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Split?'),
        content: Text('Delete "${split.name}" and all its days?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              if (uid != null) await prov.deleteSplit(split.id, uid);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _addDay(BuildContext context, TemplateProvider prov) {
    final ctrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
        title: const Text('Add Day'),
        content: TextField(
          controller: ctrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Day Name', hintText: 'e.g., Push Day'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              final days = prov.getDays(split.id);
              await prov.addDay(split.id, ctrl.text.trim(), days.length);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  final WorkoutDayTemplateModel day;
  final ExerciseRepository exRepo;
  final TemplateProvider templateProv;

  const _DayTile({required this.day, required this.exRepo, required this.templateProv});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final mutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;
    final exercises = templateProv.getDayExercises(day.id);

    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      title: Text(day.name, style: TextStyle(
        color: textColor, fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: Text('${exercises.length} exercises', style: TextStyle(
        color: mutedColor, fontSize: 12)),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
          icon: Icon(Icons.add_circle_outline, color: AppColors.primary, size: 20),
          onPressed: () => _addExercise(context),
        ),
        IconButton(
          icon: Icon(Icons.delete_outline, color: AppColors.error.withValues(alpha: 0.5), size: 20),
          onPressed: () async {
            await templateProv.deleteDay(day.id);
          },
        ),
      ]),
      children: exercises.map((de) {
        final ex = exRepo.getById(de.exerciseId);
        return ListTile(
          dense: true,
          leading: const Icon(Icons.fitness_center, size: 16, color: AppColors.primary),
          title: Text(ex?.name ?? 'Unknown', style: TextStyle(color: textColor, fontSize: 14)),
          trailing: IconButton(
            icon: Icon(Icons.close, size: 16, color: mutedColor),
            onPressed: () => templateProv.removeExerciseFromDay(de.id),
          ),
        );
      }).toList(),
    );
  }

  void _addExercise(BuildContext context) async {
    final exerciseId = await Navigator.push<String>(
      context, MaterialPageRoute(builder: (_) => const ExercisePickerScreen()),
    );
    if (exerciseId != null && context.mounted) {
      final exercises = templateProv.getDayExercises(day.id);
      await templateProv.addExerciseToDay(day.id, exerciseId, exercises.length);
    }
  }
}
