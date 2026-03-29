// lib/screens/history/history_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/hive_models.dart';
import '../../providers/user_provider.dart';
import '../../providers/settings_provider.dart';
import '../../repositories/workout_repository.dart';
import '../../theme/app_theme.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final SessionRepository _sessionRepo = SessionRepository();
  final ExerciseEntryRepository _entryRepo = ExerciseEntryRepository();
  final SetEntryRepository _setRepo = SetEntryRepository();
  final ExerciseRepository _exRepo = ExerciseRepository();
  final DayTemplateRepository _dayRepo = DayTemplateRepository();

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    final userId = context.read<UserProvider>().activeUserId ?? '';
    final sessions = _sessionRepo.getByUser(userId);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final mutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;

    // Build event map for calendar
    final Map<DateTime, List<WorkoutSessionModel>> eventMap = {};
    for (final s in sessions) {
      final key = DateTime(s.date.year, s.date.month, s.date.day);
      eventMap.putIfAbsent(key, () => []).add(s);
    }

    // Filter sessions for selected day
    final displaySessions = _selectedDay != null
        ? (eventMap[DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day)] ?? [])
        : sessions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout History'),
        actions: [
          TextButton(
            onPressed: () => setState(() { _selectedDay = null; }),
            child: const Text('All'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Calendar
          TableCalendar(
            firstDay: DateTime(2020),
            lastDay: DateTime.now().add(const Duration(days: 1)),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            onFormatChanged: (f) => setState(() => _calendarFormat = f),
            selectedDayPredicate: (d) => _selectedDay != null && isSameDay(d, _selectedDay),
            onDaySelected: (selected, focused) {
              setState(() { _selectedDay = selected; _focusedDay = focused; });
            },
            onPageChanged: (focused) => _focusedDay = focused,
            eventLoader: (day) {
              final key = DateTime(day.year, day.month, day.day);
              return eventMap[key] ?? [];
            },
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.3), shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: AppColors.primary, shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: AppColors.primary, shape: BoxShape.circle,
              ),
              markerSize: 6,
              markersMaxCount: 3,
              outsideDaysVisible: false,
              defaultTextStyle: TextStyle(color: textColor),
              weekendTextStyle: TextStyle(color: textColor),
              todayTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              titleTextStyle: TextStyle(color: textColor, fontWeight: FontWeight.w600),
              leftChevronIcon: Icon(Icons.chevron_left, color: textColor),
              rightChevronIcon: Icon(Icons.chevron_right, color: textColor),
              formatButtonTextStyle: TextStyle(color: AppColors.primary, fontSize: 12),
              formatButtonDecoration: BoxDecoration(
                border: Border.all(color: AppColors.primary),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: TextStyle(color: mutedColor, fontSize: 12),
              weekendStyle: TextStyle(color: mutedColor, fontSize: 12),
            ),
          ),
          const SizedBox(height: 8),

          // Session list
          Expanded(
            child: displaySessions.isEmpty
                ? Center(child: Text(
                    _selectedDay != null ? 'No workouts on this day' : 'No workout history yet',
                    style: TextStyle(color: mutedColor)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: displaySessions.length,
                    itemBuilder: (ctx, i) => _SessionCard(
                      session: displaySessions[i],
                      entryRepo: _entryRepo,
                      setRepo: _setRepo,
                      exRepo: _exRepo,
                      dayRepo: _dayRepo,
                      cardColor: cardColor,
                      textColor: textColor,
                      mutedColor: mutedColor,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final WorkoutSessionModel session;
  final ExerciseEntryRepository entryRepo;
  final SetEntryRepository setRepo;
  final ExerciseRepository exRepo;
  final DayTemplateRepository dayRepo;
  final Color cardColor, textColor, mutedColor;

  const _SessionCard({
    required this.session, required this.entryRepo, required this.setRepo,
    required this.exRepo, required this.dayRepo,
    required this.cardColor, required this.textColor, required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsProvider>();
    final entries = entryRepo.getBySession(session.id);
    final dayTemplate = session.workoutDayTemplateId != null
        ? dayRepo.getById(session.workoutDayTemplateId!) : null;

    // Calculate total volume
    double totalVolume = 0;
    int totalSets = 0;
    for (final entry in entries) {
      final sets = setRepo.getByExerciseEntry(entry.id);
      totalSets += sets.length;
      for (final s in sets) {
        totalVolume += s.volume;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor, borderRadius: BorderRadius.circular(16),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: const Border(),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(DateFormat('EEE, MMM d').format(session.date),
              style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(width: 8),
            if (session.durationMinutes != null)
              Text('${session.durationMinutes}min',
                style: TextStyle(color: mutedColor, fontSize: 12)),
          ]),
          if (dayTemplate != null)
            Text(dayTemplate.name, style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600)),
        ]),
        subtitle: Row(children: [
          Text('${entries.length} exercises · $totalSets sets · ${settings.displayWeight(totalVolume).toStringAsFixed(0)} ${settings.weightLabel}',
            style: TextStyle(color: mutedColor, fontSize: 12)),
        ]),
        children: entries.map((entry) {
          final exercise = exRepo.getById(entry.exerciseId);
          final sets = setRepo.getByExerciseEntry(entry.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(exercise?.name ?? 'Unknown',
                style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 14)),
              ...sets.map((s) => Padding(
                padding: const EdgeInsets.only(left: 12, top: 2),
                child: Row(children: [
                  if (s.isDropSet) const Icon(Icons.arrow_downward, size: 12, color: AppColors.dropSet)
                  else Text('•', style: TextStyle(color: mutedColor)),
                  const SizedBox(width: 6),
                  Text('${settings.displayWeight(s.weight).toStringAsFixed(1)} ${settings.weightLabel} × ${s.reps}',
                    style: TextStyle(color: mutedColor, fontSize: 13)),
                  if (s.rpe != null) Text(' @ RPE ${s.rpe}',
                    style: TextStyle(color: mutedColor.withValues(alpha: 0.7), fontSize: 12)),
                ]),
              )),
            ]),
          );
        }).toList(),
      ),
    );
  }
}
