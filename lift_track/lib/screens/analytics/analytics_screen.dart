// lib/screens/analytics/analytics_screen.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../models/hive_models.dart';
import '../../providers/user_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/settings_provider.dart';
import '../../repositories/workout_repository.dart';
import '../../services/analytics_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final ExerciseRepository _exRepo = ExerciseRepository();
  String? _selectedMuscleGroup;
  ExerciseModel? _selectedExercise;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: mutedColor,
          tabs: const [Tab(text: 'Overview'), Tab(text: 'Exercise')],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _OverviewTab(),
          _ExerciseTab(
            exRepo: _exRepo,
            selectedMG: _selectedMuscleGroup,
            selectedEx: _selectedExercise,
            onMGChanged: (mg) => setState(() { _selectedMuscleGroup = mg; _selectedExercise = null; }),
            onExChanged: (ex) => setState(() => _selectedExercise = ex),
          ),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;

    return Consumer3<AnalyticsProvider, UserProvider, SettingsProvider>(
      builder: (ctx, prov, userProv, settings, _) {
        final stats = prov.weeklyStats;
        if (stats.isEmpty) {
          return const EmptyState(
            icon: Icons.bar_chart,
            title: 'No analytics yet',
            subtitle: 'Complete your first workout to see data here',
          );
        }
        final current = stats.last;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              Expanded(child: StatCard(
                label: 'Weekly Volume', icon: Icons.fitness_center,
                value: '${settings.displayWeight(current.totalVolume).toStringAsFixed(0)} ${settings.weightLabel}',
                valueColor: AppColors.primary,
              )),
              const SizedBox(width: 12),
              Expanded(child: StatCard(
                label: 'Sessions', icon: Icons.calendar_today,
                value: '${current.sessionCount}',
                subtitle: 'this week',
              )),
            ]),
            const SizedBox(height: 20),

            SectionHeader(title: 'Volume Trend'),
            Container(
              height: 220,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
              child: _TrendChart(data: stats, settings: settings),
            ),
            const SizedBox(height: 20),

            SectionHeader(title: 'Muscle Group Breakdown'),
            _MuscleBreakdown(stats: current, settings: settings),
          ],
        );
      },
    );
  }
}

class _TrendChart extends StatelessWidget {
  final List<WeeklyStats> data;
  final SettingsProvider settings;
  const _TrendChart({required this.data, required this.settings});

  @override
  Widget build(BuildContext context) {
    final spots = data.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.totalVolume)).toList();
    return LineChart(LineChartData(
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: const FlTitlesData(
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (spots) => spots.map((s) => LineTooltipItem(
            '${settings.displayWeight(s.y).toStringAsFixed(0)} ${settings.weightLabel}',
            const TextStyle(color: Colors.white, fontSize: 12),
          )).toList(),
        ),
      ),
      lineBarsData: [LineChartBarData(
        spots: spots, isCurved: true, color: AppColors.primary, barWidth: 3,
        isStrokeCapRound: true,
        dotData: FlDotData(show: true, getDotPainter: (_, __, ___, ____) =>
          FlDotCirclePainter(radius: 4, color: AppColors.primary, strokeWidth: 2, strokeColor: Colors.white)),
        belowBarData: BarAreaData(show: true, color: AppColors.primary.withValues(alpha: 0.1)),
      )],
    ));
  }
}

class _MuscleBreakdown extends StatelessWidget {
  final WeeklyStats stats;
  final SettingsProvider settings;
  const _MuscleBreakdown({required this.stats, required this.settings});

  @override
  Widget build(BuildContext context) {
    if (stats.muscleGroupVolumes.isEmpty) {
      return const Center(child: Text('No data', style: TextStyle(color: AppColors.textMuted)));
    }
    final sorted = stats.muscleGroupVolumes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxVol = sorted.first.value;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(children: sorted.map((e) {
      final pct = maxVol > 0 ? e.value / maxVol : 0.0;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          SizedBox(width: 80, child: Text(e.key, style: TextStyle(
            color: isDark ? AppColors.textSecondary : AppColors.lightTextSecondary,
            fontSize: 12, fontWeight: FontWeight.w600))),
          Expanded(child: Stack(children: [
            Container(height: 20, decoration: BoxDecoration(
              color: (isDark ? AppColors.surfaceVariant : AppColors.lightSurfaceVariant),
              borderRadius: BorderRadius.circular(4))),
            FractionallySizedBox(
              widthFactor: pct.clamp(0, 1),
              child: Container(height: 20, decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(4))),
            ),
          ])),
          const SizedBox(width: 8),
          SizedBox(width: 60, child: Text(
            settings.displayWeight(e.value).toStringAsFixed(0),
            style: TextStyle(color: isDark ? AppColors.textMuted : AppColors.lightTextMuted, fontSize: 11),
            textAlign: TextAlign.right)),
        ]),
      );
    }).toList());
  }
}

class _ExerciseTab extends StatelessWidget {
  final ExerciseRepository exRepo;
  final String? selectedMG;
  final ExerciseModel? selectedEx;
  final ValueChanged<String> onMGChanged;
  final ValueChanged<ExerciseModel> onExChanged;

  const _ExerciseTab({
    required this.exRepo, this.selectedMG, this.selectedEx,
    required this.onMGChanged, required this.onExChanged,
  });

  @override
  Widget build(BuildContext context) {
    final muscleGroups = exRepo.getMuscleGroups();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Muscle group chips
        Wrap(spacing: 8, runSpacing: 8, children: muscleGroups.map((mg) =>
          FilterChip(
            label: Text(mg),
            selected: selectedMG == mg,
            selectedColor: AppColors.primary.withValues(alpha: 0.2),
            checkmarkColor: AppColors.primary,
            onSelected: (_) => onMGChanged(mg),
          ),
        ).toList()),
        const SizedBox(height: 16),

        // Exercise list after selecting muscle group
        if (selectedMG != null) ...[
          ...exRepo.getByMuscleGroup(selectedMG!).map((ex) => ListTile(
            dense: true,
            title: Text(ex.name, style: TextStyle(
              color: selectedEx?.id == ex.id ? AppColors.primary
                  : (isDark ? AppColors.textPrimary : AppColors.lightTextPrimary),
              fontWeight: selectedEx?.id == ex.id ? FontWeight.w700 : FontWeight.w400,
            )),
            onTap: () => onExChanged(ex),
          )),
        ],

        // Exercise details
        if (selectedEx != null) ...[
          const SizedBox(height: 16),
          _ExerciseDetails(exercise: selectedEx!),
        ],
      ],
    );
  }
}

class _ExerciseDetails extends StatelessWidget {
  final ExerciseModel exercise;
  const _ExerciseDetails({required this.exercise});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<UserProvider>().activeUserId ?? '';
    final analytics = context.read<AnalyticsProvider>().getExerciseAnalytics(exercise.id, userId);
    final settings = context.read<SettingsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(exercise.name, style: TextStyle(
        color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
        fontSize: 20, fontWeight: FontWeight.w700,
      )),
      MuscleGroupBadge(group: exercise.muscleGroup),
      const SizedBox(height: 16),

      Row(children: [
        Expanded(child: StatCard(
          label: 'Best Weight',
          value: '${settings.displayWeight(analytics.bestWeight).toStringAsFixed(1)} ${settings.weightLabel}',
          valueColor: AppColors.accent,
        )),
        const SizedBox(width: 12),
        Expanded(child: StatCard(
          label: 'Est. 1RM',
          value: analytics.estimated1RM > 0
              ? '${settings.displayWeight(analytics.estimated1RM).toStringAsFixed(1)} ${settings.weightLabel}' : '-',
          valueColor: AppColors.secondary,
        )),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: StatCard(
          label: 'Total Volume',
          value: '${settings.displayWeight(analytics.totalVolume).toStringAsFixed(0)} ${settings.weightLabel}',
        )),
        const SizedBox(width: 12),
        Expanded(child: StatCard(
          label: 'Sessions',
          value: '${analytics.sessionCount}',
        )),
      ]),
      const SizedBox(height: 16),

      if (analytics.volumeHistory.length >= 2) ...[
        SectionHeader(title: 'Volume Trend'),
        Container(
          height: 180,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
          child: LineChart(LineChartData(
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: const FlTitlesData(
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            lineBarsData: [LineChartBarData(
              spots: analytics.volumeHistory.asMap().entries.map((e) =>
                FlSpot(e.key.toDouble(), e.value)).toList(),
              isCurved: true, color: AppColors.primary, barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(show: true, color: AppColors.primary.withValues(alpha: 0.1)),
            )],
          )),
        ),
      ],
    ]);
  }
}
