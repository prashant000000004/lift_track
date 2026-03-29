// lib/repositories/workout_repository.dart

import 'package:uuid/uuid.dart';
import '../models/hive_models.dart';
import '../services/hive_service.dart';

const _uuid = Uuid();

class UserRepository {
  List<UserModel> getAll() => HiveService.users.values.toList();
  UserModel? getById(String id) => HiveService.users.get(id);

  Future<UserModel> create(String name, {double? bodyWeight}) async {
    final user = UserModel(
      id: _uuid.v4(), name: name, bodyWeight: bodyWeight,
      createdAt: DateTime.now(),
    );
    await HiveService.users.put(user.id, user);
    return user;
  }

  Future<void> update(UserModel user) => HiveService.users.put(user.id, user);
  Future<void> delete(String id) => HiveService.users.delete(id);
}

class SplitRepository {
  List<WorkoutSplitModel> getByUser(String userId) =>
      HiveService.splits.values.where((s) => s.userId == userId).toList();
  WorkoutSplitModel? getById(String id) => HiveService.splits.get(id);

  Future<WorkoutSplitModel> create(String userId, String name) async {
    final split = WorkoutSplitModel(
      id: _uuid.v4(), userId: userId, name: name, createdAt: DateTime.now(),
    );
    await HiveService.splits.put(split.id, split);
    return split;
  }

  Future<void> update(WorkoutSplitModel split) =>
      HiveService.splits.put(split.id, split);

  Future<void> delete(String id) async {
    final days = DayTemplateRepository().getBySplit(id);
    final dayRepo = DayTemplateRepository();
    for (final day in days) {
      await dayRepo.delete(day.id);
    }
    await HiveService.splits.delete(id);
  }
}

class DayTemplateRepository {
  List<WorkoutDayTemplateModel> getBySplit(String splitId) {
    return HiveService.dayTemplates.values
        .where((d) => d.splitId == splitId).toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  }

  WorkoutDayTemplateModel? getById(String id) => HiveService.dayTemplates.get(id);

  Future<WorkoutDayTemplateModel> create(String splitId, String name, int order) async {
    final day = WorkoutDayTemplateModel(
      id: _uuid.v4(), splitId: splitId, name: name, orderIndex: order,
    );
    await HiveService.dayTemplates.put(day.id, day);
    return day;
  }

  Future<void> update(WorkoutDayTemplateModel day) =>
      HiveService.dayTemplates.put(day.id, day);

  Future<void> delete(String id) async {
    final assignments = DayExerciseRepository().getByDayTemplate(id);
    for (final a in assignments) {
      await HiveService.dayExercises.delete(a.id);
    }
    await HiveService.dayTemplates.delete(id);
  }
}

class ExerciseRepository {
  List<ExerciseModel> getAll() {
    return HiveService.exercises.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<ExerciseModel> getByMuscleGroup(String group) =>
      HiveService.exercises.values.where((e) => e.muscleGroup == group).toList();

  List<String> getMuscleGroups() =>
      HiveService.exercises.values.map((e) => e.muscleGroup).toSet().toList()..sort();

  ExerciseModel? getById(String id) => HiveService.exercises.get(id);

  Future<ExerciseModel> create({
    required String name, required String muscleGroup, String? notes,
  }) async {
    final exercise = ExerciseModel(
      id: _uuid.v4(), name: name, muscleGroup: muscleGroup,
      isCustom: true, notes: notes,
    );
    await HiveService.exercises.put(exercise.id, exercise);
    return exercise;
  }

  Future<void> update(ExerciseModel exercise) =>
      HiveService.exercises.put(exercise.id, exercise);
  Future<void> delete(String id) => HiveService.exercises.delete(id);
}

class DayExerciseRepository {
  List<WorkoutDayExerciseModel> getByDayTemplate(String dayTemplateId) {
    return HiveService.dayExercises.values
        .where((de) => de.workoutDayTemplateId == dayTemplateId).toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  }

  Future<WorkoutDayExerciseModel> add(String dayTemplateId, String exerciseId, int order) async {
    final dex = WorkoutDayExerciseModel(
      id: _uuid.v4(), workoutDayTemplateId: dayTemplateId,
      exerciseId: exerciseId, orderIndex: order,
    );
    await HiveService.dayExercises.put(dex.id, dex);
    return dex;
  }

  Future<void> remove(String id) => HiveService.dayExercises.delete(id);

  Future<void> reorder(List<WorkoutDayExerciseModel> items) async {
    for (int i = 0; i < items.length; i++) {
      items[i].orderIndex = i;
      await HiveService.dayExercises.put(items[i].id, items[i]);
    }
  }

  Future<void> replaceExercise(String dayExerciseId, String newExerciseId) async {
    final item = HiveService.dayExercises.get(dayExerciseId);
    if (item == null) return;
    item.exerciseId = newExerciseId;
    await HiveService.dayExercises.put(dayExerciseId, item);
  }
}

class SessionRepository {
  List<WorkoutSessionModel> getByUser(String userId) {
    return HiveService.sessions.values.where((s) => s.userId == userId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<WorkoutSessionModel> getByUserInRange(String userId, DateTime start, DateTime end) {
    return HiveService.sessions.values
        .where((s) => s.userId == userId && !s.date.isBefore(start) && !s.date.isAfter(end))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  WorkoutSessionModel? getLastByTemplate(String userId, String templateId) {
    final matching = HiveService.sessions.values
        .where((s) => s.userId == userId && s.workoutDayTemplateId == templateId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return matching.isEmpty ? null : matching.first;
  }

  WorkoutSessionModel? getById(String id) => HiveService.sessions.get(id);

  Future<WorkoutSessionModel> create({
    required String userId, String? workoutDayTemplateId,
    DateTime? date, String? notes,
  }) async {
    final session = WorkoutSessionModel(
      id: _uuid.v4(), userId: userId,
      workoutDayTemplateId: workoutDayTemplateId,
      date: date ?? DateTime.now(), notes: notes,
    );
    await HiveService.sessions.put(session.id, session);
    return session;
  }

  Future<void> update(WorkoutSessionModel session) =>
      HiveService.sessions.put(session.id, session);

  Future<void> delete(String id) async {
    final entries = ExerciseEntryRepository().getBySession(id);
    for (final entry in entries) {
      await ExerciseEntryRepository().delete(entry.id);
    }
    await HiveService.sessions.delete(id);
  }
}

class ExerciseEntryRepository {
  List<ExerciseEntryModel> getBySession(String sessionId) {
    return HiveService.exerciseEntries.values
        .where((e) => e.workoutSessionId == sessionId).toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  }

  ExerciseEntryModel? getById(String id) => HiveService.exerciseEntries.get(id);

  List<ExerciseEntryModel> getByExercise(String exerciseId, String userId) {
    final sessionIds = HiveService.sessions.values
        .where((s) => s.userId == userId).map((s) => s.id).toSet();
    return HiveService.exerciseEntries.values
        .where((e) => e.exerciseId == exerciseId && sessionIds.contains(e.workoutSessionId))
        .toList();
  }

  Future<ExerciseEntryModel> create(String sessionId, String exerciseId, int order) async {
    final entry = ExerciseEntryModel(
      id: _uuid.v4(), workoutSessionId: sessionId,
      exerciseId: exerciseId, orderIndex: order,
    );
    await HiveService.exerciseEntries.put(entry.id, entry);
    return entry;
  }

  Future<void> delete(String id) async {
    final sets = SetEntryRepository().getByExerciseEntry(id);
    for (final s in sets) {
      await HiveService.setEntries.delete(s.id);
    }
    await HiveService.exerciseEntries.delete(id);
  }
}

class SetEntryRepository {
  List<SetEntryModel> getByExerciseEntry(String exerciseEntryId) {
    return HiveService.setEntries.values
        .where((s) => s.exerciseEntryId == exerciseEntryId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  SetEntryModel? getById(String id) => HiveService.setEntries.get(id);

  Future<SetEntryModel> create({
    required String exerciseEntryId, required double weight,
    required int reps, bool isDropSet = false, double? rpe,
  }) async {
    final set = SetEntryModel(
      id: _uuid.v4(), exerciseEntryId: exerciseEntryId,
      weight: weight, reps: reps, isDropSet: isDropSet,
      rpe: rpe, createdAt: DateTime.now(),
    );
    await HiveService.setEntries.put(set.id, set);
    return set;
  }

  Future<void> update(SetEntryModel set) =>
      HiveService.setEntries.put(set.id, set);
  Future<void> delete(String id) => HiveService.setEntries.delete(id);
}

class BodyWeightRepository {
  List<BodyWeightEntryModel> getByUser(String userId) {
    return HiveService.bodyWeightEntries.values
        .where((b) => b.userId == userId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  BodyWeightEntryModel? getLatest(String userId) {
    final entries = getByUser(userId);
    return entries.isEmpty ? null : entries.first;
  }

  Future<BodyWeightEntryModel> create({
    required String userId, required double weight,
    DateTime? date, String? notes,
  }) async {
    final entry = BodyWeightEntryModel(
      id: _uuid.v4(), userId: userId, weight: weight,
      date: date ?? DateTime.now(), notes: notes,
    );
    await HiveService.bodyWeightEntries.put(entry.id, entry);
    return entry;
  }

  Future<void> delete(String id) => HiveService.bodyWeightEntries.delete(id);
}
