// lib/services/analytics_service.dart

import '../models/hive_models.dart';
import '../repositories/workout_repository.dart';
import '../services/hive_service.dart';

class ExerciseAnalytics {
  final String exerciseId;
  final String exerciseName;
  final double totalVolume;
  final double bestWeight;
  final double bestVolumeSingleSet; // weight × reps
  final double estimated1RM;
  final List<SessionVolume> sessionVolumes;

  const ExerciseAnalytics({
    required this.exerciseId,
    required this.exerciseName,
    required this.totalVolume,
    required this.bestWeight,
    required this.bestVolumeSingleSet,
    required this.estimated1RM,
    required this.sessionVolumes,
  });

  int get sessionCount => sessionVolumes.length;
  List<double> get volumeHistory => sessionVolumes.map((s) => s.volume).toList();
}

class SessionVolume {
  final DateTime date;
  final double volume;
  final double bestWeight;
  SessionVolume(this.date, this.volume, this.bestWeight);
}

class WeeklyStats {
  final DateTime weekStart;
  final double totalVolume;
  final int sessionCount;
  final Map<String, double> volumeByMuscleGroup;

  const WeeklyStats({
    required this.weekStart,
    required this.totalVolume,
    required this.sessionCount,
    required this.volumeByMuscleGroup,
  });

  Map<String, double> get muscleGroupVolumes => volumeByMuscleGroup;
}

class AnalyticsService {
  final SetEntryRepository _setRepo = SetEntryRepository();
  final ExerciseEntryRepository _entryRepo = ExerciseEntryRepository();
  final SessionRepository _sessionRepo = SessionRepository();
  final ExerciseRepository _exerciseRepo = ExerciseRepository();

  // ── Exercise-level analytics ──────────────────────────────────────
  ExerciseAnalytics getExerciseAnalytics(String exerciseId, String userId) {
    final exercise = _exerciseRepo.getById(exerciseId);
    final entries = _entryRepo.getByExercise(exerciseId, userId);

    double totalVolume = 0;
    double bestWeight = 0;
    double bestVolumeSingleSet = 0;
    double best1RM = 0;
    final List<SessionVolume> sessionVolumes = [];

    // Group entries by session
    final Map<String, List<ExerciseEntryModel>> bySession = {};
    for (final entry in entries) {
      bySession.putIfAbsent(entry.workoutSessionId, () => []).add(entry);
    }

    // Get session dates
    final sessions = Map.fromEntries(
      HiveService.sessions.values
          .where((s) => bySession.containsKey(s.id))
          .map((s) => MapEntry(s.id, s)),
    );

    final sortedSessionIds = bySession.keys.toList()
      ..sort((a, b) {
        final da = sessions[a]?.date ?? DateTime(2000);
        final db = sessions[b]?.date ?? DateTime(2000);
        return da.compareTo(db);
      });

    for (final sessionId in sortedSessionIds) {
      double sessionVolume = 0;
      double sessionBest = 0;

      for (final entry in bySession[sessionId]!) {
        final sets = _setRepo.getByExerciseEntry(entry.id);
        for (final set in sets) {
          final vol = set.volume;
          sessionVolume += vol;
          totalVolume += vol;

          if (set.weight > bestWeight) bestWeight = set.weight;
          if (set.weight > sessionBest) sessionBest = set.weight;
          if (vol > bestVolumeSingleSet) bestVolumeSingleSet = vol;

          final est1rm = set.estimated1RM;
          if (est1rm > best1RM) best1RM = est1rm;
        }
      }

      final session = sessions[sessionId];
      if (session != null) {
        sessionVolumes.add(SessionVolume(session.date, sessionVolume, sessionBest));
      }
    }

    return ExerciseAnalytics(
      exerciseId: exerciseId,
      exerciseName: exercise?.name ?? 'Unknown',
      totalVolume: totalVolume,
      bestWeight: bestWeight,
      bestVolumeSingleSet: bestVolumeSingleSet,
      estimated1RM: best1RM,
      sessionVolumes: sessionVolumes,
    );
  }

  // ── Weekly stats ───────────────────────────────────────────────────
  WeeklyStats getWeeklyStats(String userId, DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 7));
    final sessions = _sessionRepo.getByUserInRange(userId, weekStart, weekEnd);

    double totalVolume = 0;
    final Map<String, double> volumeByMuscle = {};

    for (final session in sessions) {
      final entries = _entryRepo.getBySession(session.id);
      for (final entry in entries) {
        final exercise = _exerciseRepo.getById(entry.exerciseId);
        final muscle = exercise?.muscleGroup ?? 'Other';
        final sets = _setRepo.getByExerciseEntry(entry.id);

        for (final set in sets) {
          totalVolume += set.volume;
          volumeByMuscle[muscle] = (volumeByMuscle[muscle] ?? 0) + set.volume;
        }
      }
    }

    return WeeklyStats(
      weekStart: weekStart,
      totalVolume: totalVolume,
      sessionCount: sessions.length,
      volumeByMuscleGroup: volumeByMuscle,
    );
  }

  // ── Last N weeks volume ────────────────────────────────────────────
  List<WeeklyStats> getWeeklyVolumeLast(String userId, int weeks) {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeek = DateTime(monday.year, monday.month, monday.day);

    return List.generate(weeks, (i) {
      final weekStart = startOfWeek.subtract(Duration(days: 7 * i));
      return getWeeklyStats(userId, weekStart);
    }).reversed.toList();
  }

  // ── Week-over-week volume change % ────────────────────────────────
  double weekOverWeekChange(String userId) {
    final stats = getWeeklyVolumeLast(userId, 2);
    if (stats.length < 2) return 0;
    final prev = stats[0].totalVolume;
    final curr = stats[1].totalVolume;
    if (prev == 0) return curr > 0 ? 100 : 0;
    return ((curr - prev) / prev) * 100;
  }

  // ── Monthly volume ────────────────────────────────────────────────
  double getMonthlyVolume(String userId, DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0, 23, 59, 59);
    final sessions = _sessionRepo.getByUserInRange(userId, start, end);

    double total = 0;
    for (final session in sessions) {
      final entries = _entryRepo.getBySession(session.id);
      for (final entry in entries) {
        final sets = _setRepo.getByExerciseEntry(entry.id);
        for (final s in sets) {
          total += s.volume;
        }
      }
    }
    return total;
  }

  // ── Workout consistency (days trained per week) ───────────────────
  Map<DateTime, int> getConsistencyMap(String userId, int weeks) {
    final sessions = _sessionRepo.getByUser(userId);
    final Map<DateTime, int> map = {};
    for (final session in sessions) {
      final d = DateTime(session.date.year, session.date.month, session.date.day);
      map[d] = (map[d] ?? 0) + 1;
    }
    return map;
  }

  // ── Last session sets for a given exercise (for auto-fill) ────────
  List<SetEntryModel> getLastSetsForExercise(
      String exerciseId, String userId, String templateId) {
    final lastSession = SessionRepository().getLastByTemplate(userId, templateId);
    if (lastSession == null) return [];

    final entries = _entryRepo.getBySession(lastSession.id);
    final entry = entries.firstWhere(
      (e) => e.exerciseId == exerciseId,
      orElse: () => ExerciseEntryModel(
        id: '', workoutSessionId: '', exerciseId: '', orderIndex: 0),
    );
    if (entry.id.isEmpty) return [];
    return _setRepo.getByExerciseEntry(entry.id);
  }

  // ── PR detection ──────────────────────────────────────────────────
  bool isNewPR(String exerciseId, String userId, SetEntryModel newSet) {
    final analytics = getExerciseAnalytics(exerciseId, userId);
    return newSet.weight > analytics.bestWeight ||
        newSet.volume > analytics.bestVolumeSingleSet;
  }
}
