// lib/services/export_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../models/hive_models.dart';
import 'hive_service.dart';

class ExportService {
  /// Export all data as JSON and share
  static Future<void> exportAndShare() async {
    final json = _buildExportJson();
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/lift_track_backup.json');
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(json));
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'LiftTrack Backup',
      text: 'LiftTrack workout data backup',
    );
  }

  /// Export as JSON string (for clipboard)
  static String exportToJsonString() {
    final json = _buildExportJson();
    return const JsonEncoder.withIndent('  ').convert(json);
  }

  /// Import from JSON string — returns number of records imported
  static Future<int> importFromJsonString(String jsonStr) async {
    try {
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      int count = 0;

      // Import users
      if (data['users'] is List) {
        for (final u in data['users']) {
          final user = UserModel(
            id: u['id'],
            name: u['name'],
            bodyWeight: (u['bodyWeight'] as num?)?.toDouble(),
            createdAt: DateTime.parse(u['createdAt']),
          );
          await HiveService.users.put(user.id, user);
          count++;
        }
      }

      // Import exercises (custom only)
      if (data['exercises'] is List) {
        for (final e in data['exercises']) {
          if (e['isCustom'] == true) {
            final ex = ExerciseModel(
              id: e['id'],
              name: e['name'],
              muscleGroup: e['muscleGroup'],
              isCustom: true,
              notes: e['notes'],
            );
            await HiveService.exercises.put(ex.id, ex);
            count++;
          }
        }
      }

      // Import splits
      if (data['splits'] is List) {
        for (final s in data['splits']) {
          final split = WorkoutSplitModel(
            id: s['id'],
            userId: s['userId'],
            name: s['name'],
            createdAt: DateTime.parse(s['createdAt']),
            isActive: s['isActive'] ?? true,
          );
          await HiveService.splits.put(split.id, split);
          count++;
        }
      }

      // Import day templates
      if (data['dayTemplates'] is List) {
        for (final d in data['dayTemplates']) {
          final day = WorkoutDayTemplateModel(
            id: d['id'],
            splitId: d['splitId'],
            name: d['name'],
            orderIndex: d['orderIndex'],
          );
          await HiveService.dayTemplates.put(day.id, day);
          count++;
        }
      }

      // Import day exercises
      if (data['dayExercises'] is List) {
        for (final de in data['dayExercises']) {
          final dex = WorkoutDayExerciseModel(
            id: de['id'],
            workoutDayTemplateId: de['workoutDayTemplateId'],
            exerciseId: de['exerciseId'],
            orderIndex: de['orderIndex'],
          );
          await HiveService.dayExercises.put(dex.id, dex);
          count++;
        }
      }

      // Import sessions
      if (data['sessions'] is List) {
        for (final s in data['sessions']) {
          final session = WorkoutSessionModel(
            id: s['id'],
            userId: s['userId'],
            workoutDayTemplateId: s['workoutDayTemplateId'],
            date: DateTime.parse(s['date']),
            notes: s['notes'],
            durationMinutes: s['durationMinutes'],
            isDeload: s['isDeload'] ?? false,
          );
          await HiveService.sessions.put(session.id, session);
          count++;
        }
      }

      // Import exercise entries
      if (data['exerciseEntries'] is List) {
        for (final e in data['exerciseEntries']) {
          final entry = ExerciseEntryModel(
            id: e['id'],
            workoutSessionId: e['workoutSessionId'],
            exerciseId: e['exerciseId'],
            orderIndex: e['orderIndex'],
          );
          await HiveService.exerciseEntries.put(entry.id, entry);
          count++;
        }
      }

      // Import set entries
      if (data['setEntries'] is List) {
        for (final s in data['setEntries']) {
          final set = SetEntryModel(
            id: s['id'],
            exerciseEntryId: s['exerciseEntryId'],
            weight: (s['weight'] as num).toDouble(),
            reps: s['reps'],
            isDropSet: s['isDropSet'] ?? false,
            rpe: (s['rpe'] as num?)?.toDouble(),
            createdAt: DateTime.parse(s['createdAt']),
          );
          await HiveService.setEntries.put(set.id, set);
          count++;
        }
      }

      // Import body weight entries
      if (data['bodyWeightEntries'] is List) {
        for (final b in data['bodyWeightEntries']) {
          final bw = BodyWeightEntryModel(
            id: b['id'],
            userId: b['userId'],
            weight: (b['weight'] as num).toDouble(),
            date: DateTime.parse(b['date']),
            notes: b['notes'],
          );
          await HiveService.bodyWeightEntries.put(bw.id, bw);
          count++;
        }
      }

      return count;
    } catch (e) {
      throw Exception('Import failed: $e');
    }
  }

  static Map<String, dynamic> _buildExportJson() {
    return {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'users':
          HiveService.users.values
              .map(
                (u) => {
                  'id': u.id,
                  'name': u.name,
                  'bodyWeight': u.bodyWeight,
                  'createdAt': u.createdAt.toIso8601String(),
                },
              )
              .toList(),
      'exercises':
          HiveService.exercises.values
              .where((e) => e.isCustom)
              .map(
                (e) => {
                  'id': e.id,
                  'name': e.name,
                  'muscleGroup': e.muscleGroup,
                  'isCustom': e.isCustom,
                  'notes': e.notes,
                },
              )
              .toList(),
      'splits':
          HiveService.splits.values
              .map(
                (s) => {
                  'id': s.id,
                  'userId': s.userId,
                  'name': s.name,
                  'createdAt': s.createdAt.toIso8601String(),
                  'isActive': s.isActive,
                },
              )
              .toList(),
      'dayTemplates':
          HiveService.dayTemplates.values
              .map(
                (d) => {
                  'id': d.id,
                  'splitId': d.splitId,
                  'name': d.name,
                  'orderIndex': d.orderIndex,
                },
              )
              .toList(),
      'dayExercises':
          HiveService.dayExercises.values
              .map(
                (de) => {
                  'id': de.id,
                  'workoutDayTemplateId': de.workoutDayTemplateId,
                  'exerciseId': de.exerciseId,
                  'orderIndex': de.orderIndex,
                },
              )
              .toList(),
      'sessions':
          HiveService.sessions.values
              .map(
                (s) => {
                  'id': s.id,
                  'userId': s.userId,
                  'workoutDayTemplateId': s.workoutDayTemplateId,
                  'date': s.date.toIso8601String(),
                  'notes': s.notes,
                  'durationMinutes': s.durationMinutes,
                  'isDeload': s.isDeload,
                },
              )
              .toList(),
      'exerciseEntries':
          HiveService.exerciseEntries.values
              .map(
                (e) => {
                  'id': e.id,
                  'workoutSessionId': e.workoutSessionId,
                  'exerciseId': e.exerciseId,
                  'orderIndex': e.orderIndex,
                },
              )
              .toList(),
      'setEntries':
          HiveService.setEntries.values
              .map(
                (s) => {
                  'id': s.id,
                  'exerciseEntryId': s.exerciseEntryId,
                  'weight': s.weight,
                  'reps': s.reps,
                  'isDropSet': s.isDropSet,
                  'rpe': s.rpe,
                  'createdAt': s.createdAt.toIso8601String(),
                },
              )
              .toList(),
      'bodyWeightEntries':
          HiveService.bodyWeightEntries.values
              .map(
                (b) => {
                  'id': b.id,
                  'userId': b.userId,
                  'weight': b.weight,
                  'date': b.date.toIso8601String(),
                  'notes': b.notes,
                },
              )
              .toList(),
    };
  }
}
