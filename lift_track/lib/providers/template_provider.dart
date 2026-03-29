// lib/providers/template_provider.dart

import 'package:flutter/foundation.dart';
import '../models/hive_models.dart';
import '../repositories/workout_repository.dart';

class TemplateProvider extends ChangeNotifier {
  final SplitRepository _splitRepo = SplitRepository();
  final DayTemplateRepository _dayRepo = DayTemplateRepository();
  final DayExerciseRepository _dayExRepo = DayExerciseRepository();
  final ExerciseRepository _exRepo = ExerciseRepository();

  List<WorkoutSplitModel> _splits = [];
  List<WorkoutSplitModel> get splits => _splits;

  void loadSplits(String userId) {
    _splits = _splitRepo.getByUser(userId);
    notifyListeners();
  }

  Future<WorkoutSplitModel> createSplit(String userId, String name) async {
    final split = await _splitRepo.create(userId, name);
    _splits = _splitRepo.getByUser(userId);
    notifyListeners();
    return split;
  }

  Future<void> updateSplit(WorkoutSplitModel split) async {
    await _splitRepo.update(split);
    final idx = _splits.indexWhere((s) => s.id == split.id);
    if (idx != -1) _splits[idx] = split;
    notifyListeners();
  }

  Future<void> deleteSplit(String splitId, String userId) async {
    await _splitRepo.delete(splitId);
    _splits = _splitRepo.getByUser(userId);
    notifyListeners();
  }

  List<WorkoutDayTemplateModel> getDays(String splitId) =>
      _dayRepo.getBySplit(splitId);

  Future<WorkoutDayTemplateModel> addDay(String splitId, String name, int order) async {
    final day = await _dayRepo.create(splitId, name, order);
    notifyListeners();
    return day;
  }

  Future<void> updateDay(WorkoutDayTemplateModel day) async {
    await _dayRepo.update(day);
    notifyListeners();
  }

  Future<void> deleteDay(String dayId) async {
    await _dayRepo.delete(dayId);
    notifyListeners();
  }

  List<WorkoutDayExerciseModel> getDayExercises(String dayTemplateId) =>
      _dayExRepo.getByDayTemplate(dayTemplateId);

  Future<void> addExerciseToDay(String dayTemplateId, String exerciseId, int order) async {
    await _dayExRepo.add(dayTemplateId, exerciseId, order);
    notifyListeners();
  }

  Future<void> removeExerciseFromDay(String dayExerciseId) async {
    await _dayExRepo.remove(dayExerciseId);
    notifyListeners();
  }

  Future<void> reorderDayExercises(List<WorkoutDayExerciseModel> items) async {
    await _dayExRepo.reorder(items);
    notifyListeners();
  }

  Future<void> replaceExercise(String dayExerciseId, String newExerciseId) async {
    await _dayExRepo.replaceExercise(dayExerciseId, newExerciseId);
    notifyListeners();
  }

  List<ExerciseModel> getAllExercises() => _exRepo.getAll();

  Future<ExerciseModel> createExercise({
    required String name, required String muscleGroup, String? notes,
  }) async {
    final ex = await _exRepo.create(name: name, muscleGroup: muscleGroup, notes: notes);
    notifyListeners();
    return ex;
  }

  Future<void> updateExercise(ExerciseModel exercise) async {
    await _exRepo.update(exercise);
    notifyListeners();
  }

  Future<void> deleteExercise(String id) async {
    await _exRepo.delete(id);
    notifyListeners();
  }
}
