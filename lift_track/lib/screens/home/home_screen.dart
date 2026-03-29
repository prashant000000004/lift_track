// lib/screens/home/home_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/hive_models.dart';
import '../../providers/user_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/workout_session_provider.dart';
import '../../services/analytics_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../workout/start_workout_screen.dart';
import '../workout/active_workout_screen.dart';
import '../history/history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    final uid = context.read<UserProvider>().activeUserId;
    if (uid != null) context.read<AnalyticsProvider>().load(uid);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final mutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;

    return Scaffold(
      body: SafeArea(
        child: Consumer3<UserProvider, AnalyticsProvider, SettingsProvider>(
          builder: (ctx, userProv, analytProv, settings, _) {
            final user = userProv.activeUser;
            if (user == null) return const Center(child: CircularProgressIndicator());

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async => _loadData(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Greeting
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_greeting(), style: TextStyle(color: mutedColor, fontSize: 14)),
                      Text(user.name, style: TextStyle(color: textColor, fontSize: 28, fontWeight: FontWeight.w800)),
                    ])),
                    _StartButton(onTap: () => _startWorkout(context)),
                  ]),
                  const SizedBox(height: 20),

                  // Resume active session banner
                  Consumer<WorkoutSessionProvider>(
                    builder: (_, sessionProv, __) {
                      if (!sessionProv.hasActiveSession) return const SizedBox();
                      return _ResumeSessionBanner(onResume: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ActiveWorkoutScreen()));
                      });
                    },
                  ),

                  // Quick stats
                  Row(children: [
                    Expanded(child: StatCard(
                      label: 'This Week', icon: Icons.fitness_center,
                      value: '${settings.displayWeight(_currentWeekVolume(analytProv)).toStringAsFixed(0)} ${settings.weightLabel}',
                      subtitle: _weekChangeText(analytProv),
                      valueColor: AppColors.primary,
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: StatCard(
                      label: 'Workouts', icon: Icons.calendar_today,
                      value: '${analytProv.consistencyMap.values.where((v) => v > 0).length}',
                      subtitle: 'last 12 weeks',
                    )),
                  ]),
                  const SizedBox(height: 20),

                  // Body weight card
                  _BodyWeightCard(user: user),
                  const SizedBox(height: 20),

                  // Weekly volume chart
                  SectionHeader(title: 'Weekly Volume'),
                  Container(
                    height: 200,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.card : AppColors.lightCard,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: _VolumeChart(data: analytProv.weeklyStats, settings: settings),
                  ),
                  const SizedBox(height: 16),

                  // Consistency heatmap
                  SectionHeader(
                    title: 'Consistency',
                    trailing: TextButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
                      child: const Text('View History'),
                    ),
                  ),
                  _ConsistencyHeatmap(data: analytProv.consistencyMap),
                  const SizedBox(height: 80),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  double _currentWeekVolume(AnalyticsProvider prov) {
    if (prov.weeklyStats.isEmpty) return 0;
    return prov.weeklyStats.last.totalVolume;
  }

  String _weekChangeText(AnalyticsProvider prov) {
    final change = prov.weekOverWeekChange;
    if (change == 0) return 'same as last week';
    final arrow = change > 0 ? '↑' : '↓';
    return '$arrow ${change.abs().toStringAsFixed(0)}% vs last week';
  }

  void _startWorkout(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const StartWorkoutScreen()));
  }
}

class _StartButton extends StatelessWidget {
  final VoidCallback onTap;
  const _StartButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryDark],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.play_arrow, color: Colors.white, size: 20),
          SizedBox(width: 6),
          Text('START', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 1)),
        ]),
      ),
    );
  }
}

class _ResumeSessionBanner extends StatelessWidget {
  final VoidCallback onResume;
  const _ResumeSessionBanner({required this.onResume});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onResume,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary.withValues(alpha: 0.2), AppColors.primary.withValues(alpha: 0.05)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
        ),
        child: Row(children: [
          const Icon(Icons.play_circle_filled, color: AppColors.primary, size: 32),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Active Workout', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16)),
            Text('Tap to resume your session', style: TextStyle(color: AppColors.primary, fontSize: 13)),
          ])),
          const Icon(Icons.chevron_right, color: AppColors.primary),
        ]),
      ),
    );
  }
}

class _BodyWeightCard extends StatelessWidget {
  final UserModel user;
  const _BodyWeightCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.read<SettingsProvider>();
    final userProv = context.read<UserProvider>();
    final latest = userProv.getLatestBodyWeight(user.id);
    final bw = latest?.weight ?? user.bodyWeight;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.card : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        const Icon(Icons.monitor_weight_outlined, color: AppColors.secondary, size: 28),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Body Weight', style: TextStyle(
            color: isDark ? AppColors.textMuted : AppColors.lightTextMuted, fontSize: 12)),
          Text(
            bw != null ? '${settings.displayWeight(bw).toStringAsFixed(1)} ${settings.weightLabel}' : 'Not set',
            style: TextStyle(
              color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
              fontSize: 22, fontWeight: FontWeight.w800),
          ),
          if (latest != null) Text(
            DateFormat('MMM d').format(latest.date),
            style: TextStyle(color: isDark ? AppColors.textMuted : AppColors.lightTextMuted, fontSize: 11),
          ),
        ])),
        IconButton(
          icon: const Icon(Icons.add_circle, color: AppColors.secondary),
          onPressed: () => _logWeight(context, user.id),
        ),
      ]),
    );
  }

  void _logWeight(BuildContext context, String userId) {
    final ctrl = TextEditingController();
    final settings = context.read<SettingsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
        title: const Text('Log Body Weight'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Weight', suffixText: settings.weightLabel,
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final display = double.tryParse(ctrl.text);
              if (display == null || display <= 0) return;
              final kg = settings.toKg(display);
              await context.read<UserProvider>().logBodyWeight(userId, kg);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _VolumeChart extends StatelessWidget {
  final List<WeeklyStats> data;
  final SettingsProvider settings;
  const _VolumeChart({required this.data, required this.settings});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('No data yet', style: TextStyle(color: AppColors.textMuted)));
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BarChart(BarChartData(
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 24,
          getTitlesWidget: (i, _) {
            if (i.toInt() < data.length) {
              return Text('W${i.toInt() + 1}', style: TextStyle(
                color: isDark ? AppColors.textMuted : AppColors.lightTextMuted, fontSize: 10));
            }
            return const SizedBox();
          },
        )),
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipItem: (group, i, rod, j) => BarTooltipItem(
            '${settings.displayWeight(rod.toY).toStringAsFixed(0)} ${settings.weightLabel}',
            const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      barGroups: data.asMap().entries.map((e) => BarChartGroupData(
        x: e.key,
        barRods: [BarChartRodData(
          toY: e.value.totalVolume,
          color: e.key == data.length - 1 ? AppColors.primary : AppColors.primary.withValues(alpha: 0.4),
          width: 20, borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        )],
      )).toList(),
    ));
  }
}

class _ConsistencyHeatmap extends StatelessWidget {
  final Map<DateTime, int> data;
  const _ConsistencyHeatmap({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sorted = data.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    return Wrap(
      spacing: 4, runSpacing: 4,
      children: sorted.map((e) {
        final count = e.value;
        final color = count == 0
            ? (isDark ? AppColors.surfaceVariant : AppColors.lightSurfaceVariant)
            : AppColors.primary.withValues(alpha: 0.3 + (count * 0.2).clamp(0, 0.7));
        return Tooltip(
          message: '${DateFormat('MMM d').format(e.key)}: $count workouts',
          child: Container(width: 18, height: 18, decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(4),
          )),
        );
      }).toList(),
    );
  }
}
