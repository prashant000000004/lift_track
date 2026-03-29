// lib/providers/analytics_provider.dart

import 'package:flutter/foundation.dart';
import '../services/analytics_service.dart';

class AnalyticsProvider extends ChangeNotifier {
  final AnalyticsService _service = AnalyticsService();

  List<WeeklyStats> _weeklyStats = [];
  double _weekOverWeekChange = 0;
  Map<DateTime, int> _consistencyMap = {};

  List<WeeklyStats> get weeklyStats => _weeklyStats;
  double get weekOverWeekChange => _weekOverWeekChange;
  Map<DateTime, int> get consistencyMap => _consistencyMap;

  Future<void> load(String userId) async {
    _weeklyStats = _service.getWeeklyVolumeLast(userId, 8);
    _weekOverWeekChange = _service.weekOverWeekChange(userId);
    _consistencyMap = _service.getConsistencyMap(userId, 12);
    notifyListeners();
  }

  ExerciseAnalytics getExerciseAnalytics(String exerciseId, String userId) =>
      _service.getExerciseAnalytics(exerciseId, userId);
}
