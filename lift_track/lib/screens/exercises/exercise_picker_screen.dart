// lib/screens/exercises/exercise_picker_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/hive_models.dart';
import '../../providers/template_provider.dart';
import '../../theme/app_theme.dart';

class ExercisePickerScreen extends StatefulWidget {
  const ExercisePickerScreen({super.key});

  @override
  State<ExercisePickerScreen> createState() => _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends State<ExercisePickerScreen> {
  String _search = '';
  String? _selectedMG;
  List<String> _muscleGroups = [];
  List<ExerciseModel> _allExercises = [];

  @override
  void initState() {
    super.initState();
    final prov = context.read<TemplateProvider>();
    _allExercises = prov.getAllExercises();
    _muscleGroups = _allExercises.map((e) => e.muscleGroup).toSet().toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final mutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;

    final filtered = _allExercises.where((e) {
      final matchSearch = _search.isEmpty || e.name.toLowerCase().contains(_search.toLowerCase());
      final matchMG = _selectedMG == null || e.muscleGroup == _selectedMG;
      return matchSearch && matchMG;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Exercise'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Custom'),
            onPressed: () => _addCustom(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Search exercises...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => _search = ''))
                    : null,
              ),
            ),
          ),
          // Muscle group chips
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _selectedMG == null,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    checkmarkColor: AppColors.primary,
                    onSelected: (_) => setState(() => _selectedMG = null),
                  ),
                ),
                ..._muscleGroups.map((mg) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(mg),
                    selected: _selectedMG == mg,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    checkmarkColor: AppColors.primary,
                    onSelected: (_) => setState(() => _selectedMG = mg == _selectedMG ? null : mg),
                  ),
                )),
              ],
            ),
          ),
          // Results
          Expanded(
            child: filtered.isEmpty
                ? Center(child: Text('No exercises found', style: TextStyle(color: mutedColor)))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final ex = filtered[i];
                      return ListTile(
                        title: Text(ex.name, style: TextStyle(
                          color: textColor, fontWeight: FontWeight.w500)),
                        subtitle: Text(ex.muscleGroup, style: TextStyle(
                          color: mutedColor, fontSize: 12)),
                        trailing: ex.isCustom
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4)),
                                child: const Text('CUSTOM', style: TextStyle(
                                  color: AppColors.secondary, fontSize: 10, fontWeight: FontWeight.w700)),
                              )
                            : null,
                        onTap: () => Navigator.pop(context, ex.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _addCustom(BuildContext context) async {
    final nameCtrl = TextEditingController();
    String mg = _muscleGroups.isNotEmpty ? _muscleGroups.first : 'Other';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final result = await showDialog<String>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
          title: const Text('Add Custom Exercise'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Exercise Name'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: mg,
              decoration: const InputDecoration(labelText: 'Muscle Group'),
              items: _muscleGroups.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setDialogState(() => mg = v ?? mg),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final templateProv = context.read<TemplateProvider>();
                final ex = await templateProv.createExercise(
                  name: nameCtrl.text.trim(), muscleGroup: mg,
                );
                setState(() {
                  _allExercises = templateProv.getAllExercises();
                });
                if (context.mounted) Navigator.pop(context, ex.id);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (result is String && context.mounted) {
      Navigator.pop(context, result);
    }
  }
}
