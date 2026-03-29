// lib/services/hive_service.dart

import 'package:hive_flutter/hive_flutter.dart';
import '../models/hive_models.dart';

class HiveService {
  static const String _users = 'users';
  static const String _splits = 'workout_splits';
  static const String _dayTemplates = 'day_templates';
  static const String _exercises = 'exercises';
  static const String _dayExercises = 'day_exercises';
  static const String _sessions = 'workout_sessions';
  static const String _exerciseEntries = 'exercise_entries';
  static const String _setEntries = 'set_entries';
  static const String _bodyWeightEntries = 'body_weight_entries';
  static const String _appSettings = 'app_settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register all adapters
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(WorkoutSplitModelAdapter());
    Hive.registerAdapter(WorkoutDayTemplateModelAdapter());
    Hive.registerAdapter(ExerciseModelAdapter());
    Hive.registerAdapter(WorkoutDayExerciseModelAdapter());
    Hive.registerAdapter(WorkoutSessionModelAdapter());
    Hive.registerAdapter(ExerciseEntryModelAdapter());
    Hive.registerAdapter(SetEntryModelAdapter());
    Hive.registerAdapter(BodyWeightEntryModelAdapter());

    // Open all boxes
    await Future.wait([
      Hive.openBox<UserModel>(_users),
      Hive.openBox<WorkoutSplitModel>(_splits),
      Hive.openBox<WorkoutDayTemplateModel>(_dayTemplates),
      Hive.openBox<ExerciseModel>(_exercises),
      Hive.openBox<WorkoutDayExerciseModel>(_dayExercises),
      Hive.openBox<WorkoutSessionModel>(_sessions),
      Hive.openBox<ExerciseEntryModel>(_exerciseEntries),
      Hive.openBox<SetEntryModel>(_setEntries),
      Hive.openBox<BodyWeightEntryModel>(_bodyWeightEntries),
      Hive.openBox(_appSettings),
    ]);
  }

  // ── Typed box accessors ──────────────────────────────────────────
  static Box<UserModel> get users => Hive.box<UserModel>(_users);
  static Box<WorkoutSplitModel> get splits => Hive.box<WorkoutSplitModel>(_splits);
  static Box<WorkoutDayTemplateModel> get dayTemplates => Hive.box<WorkoutDayTemplateModel>(_dayTemplates);
  static Box<ExerciseModel> get exercises => Hive.box<ExerciseModel>(_exercises);
  static Box<WorkoutDayExerciseModel> get dayExercises => Hive.box<WorkoutDayExerciseModel>(_dayExercises);
  static Box<WorkoutSessionModel> get sessions => Hive.box<WorkoutSessionModel>(_sessions);
  static Box<ExerciseEntryModel> get exerciseEntries => Hive.box<ExerciseEntryModel>(_exerciseEntries);
  static Box<SetEntryModel> get setEntries => Hive.box<SetEntryModel>(_setEntries);
  static Box<BodyWeightEntryModel> get bodyWeightEntries => Hive.box<BodyWeightEntryModel>(_bodyWeightEntries);
  static Box get appSettings => Hive.box(_appSettings);

  // ── Active user ──────────────────────────────────────────────────
  static String? get activeUserId => appSettings.get('activeUserId') as String?;
  static Future<void> setActiveUserId(String id) => appSettings.put('activeUserId', id);

  // ── Active session persistence ───────────────────────────────────
  static String? get activeSessionId => appSettings.get('activeSessionId') as String?;
  static Future<void> setActiveSessionId(String? id) async {
    if (id == null) {
      await appSettings.delete('activeSessionId');
    } else {
      await appSettings.put('activeSessionId', id);
    }
  }
  static String? get activeSessionStartTime => appSettings.get('activeSessionStartTime') as String?;
  static Future<void> setActiveSessionStartTime(String? iso) async {
    if (iso == null) {
      await appSettings.delete('activeSessionStartTime');
    } else {
      await appSettings.put('activeSessionStartTime', iso);
    }
  }

  // ── Settings ─────────────────────────────────────────────────────
  static String get weightUnit => appSettings.get('weightUnit', defaultValue: 'kg') as String;
  static Future<void> setWeightUnit(String unit) => appSettings.put('weightUnit', unit);

  static String get themeMode => appSettings.get('themeMode', defaultValue: 'dark') as String;
  static Future<void> setThemeMode(String mode) => appSettings.put('themeMode', mode);

  static int get restTimerDuration => appSettings.get('restTimerDuration', defaultValue: 90) as int;
  static Future<void> setRestTimerDuration(int seconds) => appSettings.put('restTimerDuration', seconds);

  static bool get onboardingComplete => appSettings.get('onboardingComplete', defaultValue: false) as bool;
  static Future<void> setOnboardingComplete(bool v) => appSettings.put('onboardingComplete', v);

  static bool get autoStartRestTimer => appSettings.get('autoStartRestTimer', defaultValue: true) as bool;
  static Future<void> setAutoStartRestTimer(bool v) => appSettings.put('autoStartRestTimer', v);
}
