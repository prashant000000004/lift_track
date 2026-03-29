// lib/providers/workout_session_provider.dart

import 'package:flutter/foundation.dart';
import '../models/hive_models.dart';
import '../repositories/workout_repository.dart';
import '../services/hive_service.dart';

class WorkoutSessionProvider extends ChangeNotifier {
  final SessionRepository _sessionRepo = SessionRepository();
  final ExerciseEntryRepository _entryRepo = ExerciseEntryRepository();
  final SetEntryRepository _setRepo = SetEntryRepository();

  WorkoutSessionModel? _activeSession;
  Map<String, List<SetEntryModel>> _sets = {};
  List<ExerciseEntryModel> _entries = [];
  DateTime? _sessionStartTime;

  WorkoutSessionModel? get activeSession => _activeSession;
  List<ExerciseEntryModel> get entries => _entries;
  bool get hasActiveSession => _activeSession != null;
  DateTime? get sessionStartTime => _sessionStartTime;

  List<SetEntryModel> getSetsForEntry(String entryId) => _sets[entryId] ?? [];

  /// Try to restore a previously active session on app start
  Future<bool> tryRestoreSession() async {
    final activeId = HiveService.activeSessionId;
    if (activeId == null) return false;

    final session = _sessionRepo.getById(activeId);
    if (session == null) {
      await HiveService.setActiveSessionId(null);
      await HiveService.setActiveSessionStartTime(null);
      return false;
    }

    _activeSession = session;
    _entries = _entryRepo.getBySession(session.id);
    _sets = {};
    for (final entry in _entries) {
      _sets[entry.id] = _setRepo.getByExerciseEntry(entry.id);
    }

    // Restore start time
    final startIso = HiveService.activeSessionStartTime;
    _sessionStartTime = startIso != null ? DateTime.tryParse(startIso) : session.date;

    notifyListeners();
    return true;
  }

  Future<void> startSession({
    required String userId,
    String? workoutDayTemplateId,
    List<String> exerciseIds = const [],
  }) async {
    _activeSession = await _sessionRepo.create(
      userId: userId,
      workoutDayTemplateId: workoutDayTemplateId,
    );

    _sessionStartTime = DateTime.now();
    _entries = [];
    _sets = {};

    for (int i = 0; i < exerciseIds.length; i++) {
      final entry = await _entryRepo.create(
        _activeSession!.id, exerciseIds[i], i,
      );
      _entries.add(entry);
      _sets[entry.id] = [];
    }

    // Persist active session
    await HiveService.setActiveSessionId(_activeSession!.id);
    await HiveService.setActiveSessionStartTime(_sessionStartTime!.toIso8601String());

    notifyListeners();
  }

  Future<void> autoFillLastSession(String userId, String templateId) async {
    if (_activeSession == null) return;
    final lastSession = _sessionRepo.getLastByTemplate(userId, templateId);
    if (lastSession == null) return;

    final lastEntries = _entryRepo.getBySession(lastSession.id);
    for (final currentEntry in _entries) {
      final lastEntry = lastEntries.firstWhere(
        (e) => e.exerciseId == currentEntry.exerciseId,
        orElse: () => ExerciseEntryModel(
          id: '', workoutSessionId: '', exerciseId: '', orderIndex: 0,
        ),
      );
      if (lastEntry.id.isEmpty) continue;

      final lastSets = _setRepo.getByExerciseEntry(lastEntry.id);
      _sets[currentEntry.id] = lastSets.map((s) => SetEntryModel(
        id: 'suggestion_${s.id}',
        exerciseEntryId: currentEntry.id,
        weight: s.weight, reps: s.reps,
        isDropSet: s.isDropSet, rpe: s.rpe,
        createdAt: DateTime.now(),
      )).toList();
    }
    notifyListeners();
  }

  Future<void> addExerciseToSession(String exerciseId) async {
    if (_activeSession == null) return;
    final entry = await _entryRepo.create(
      _activeSession!.id, exerciseId, _entries.length,
    );
    _entries.add(entry);
    _sets[entry.id] = [];
    notifyListeners();
  }

  Future<void> removeExerciseFromSession(String entryId) async {
    await _entryRepo.delete(entryId);
    _entries.removeWhere((e) => e.id == entryId);
    _sets.remove(entryId);
    notifyListeners();
  }

  Future<SetEntryModel> logSet({
    required String exerciseEntryId,
    required double weight,
    required int reps,
    bool isDropSet = false,
    double? rpe,
  }) async {
    final set = await _setRepo.create(
      exerciseEntryId: exerciseEntryId,
      weight: weight, reps: reps,
      isDropSet: isDropSet, rpe: rpe,
    );
    _sets[exerciseEntryId] = [...(_sets[exerciseEntryId] ?? [])..add(set)];
    // Remove suggestions once real sets are logged
    _sets[exerciseEntryId] =
        _sets[exerciseEntryId]!.where((s) => !s.id.startsWith('suggestion_')).toList();
    notifyListeners();
    return set;
  }

  Future<void> removeSet(String exerciseEntryId, String setId) async {
    await _setRepo.delete(setId);
    _sets[exerciseEntryId] =
        (_sets[exerciseEntryId] ?? []).where((s) => s.id != setId).toList();
    notifyListeners();
  }

  Future<void> updateSet(SetEntryModel set) async {
    await _setRepo.update(set);
    final list = _sets[set.exerciseEntryId] ?? [];
    final idx = list.indexWhere((s) => s.id == set.id);
    if (idx != -1) list[idx] = set;
    notifyListeners();
  }

  Future<void> finishSession({String? notes, int? durationMinutes}) async {
    if (_activeSession == null) return;
    _activeSession!.notes = notes;
    _activeSession!.durationMinutes = durationMinutes;
    await _sessionRepo.update(_activeSession!);
    await _clearActiveSession();
    notifyListeners();
  }

  Future<void> cancelSession() async {
    if (_activeSession == null) return;
    await _sessionRepo.delete(_activeSession!.id);
    await _clearActiveSession();
    notifyListeners();
  }

  Future<void> _clearActiveSession() async {
    _activeSession = null;
    _entries = [];
    _sets = {};
    _sessionStartTime = null;
    await HiveService.setActiveSessionId(null);
    await HiveService.setActiveSessionStartTime(null);
  }

  double getTotalSessionVolume() {
    double total = 0;
    for (final sets in _sets.values) {
      for (final s in sets) {
        if (!s.id.startsWith('suggestion_')) total += s.volume;
      }
    }
    return total;
  }
}
