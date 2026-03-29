// lib/screens/profile/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/hive_models.dart';
import '../../providers/user_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final mutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: Consumer2<UserProvider, SettingsProvider>(
        builder: (ctx, userProv, settings, _) {
          final user = userProv.activeUser;
          if (user == null) return const Center(child: Text('No user'));

          final bwHistory = userProv.getBodyWeightHistory(user.id);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // User card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: const TextStyle(color: AppColors.primary, fontSize: 28, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(user.name, style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.w700)),
                    Text('Member since ${DateFormat('MMMM yyyy').format(user.createdAt)}',
                      style: TextStyle(color: mutedColor, fontSize: 12)),
                    if (user.bodyWeight != null)
                      Text('${settings.displayWeight(user.bodyWeight!).toStringAsFixed(1)} ${settings.weightLabel}',
                        style: TextStyle(color: AppColors.secondary, fontSize: 14, fontWeight: FontWeight.w600)),
                  ])),
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: mutedColor),
                    onPressed: () => _editProfile(context, userProv, user),
                  ),
                ]),
              ),
              const SizedBox(height: 24),

              // Body weight chart
              SectionHeader(
                title: 'Body Weight',
                trailing: TextButton(
                  onPressed: () => _logWeight(context, user.id),
                  child: const Text('+ Log'),
                ),
              ),
              if (bwHistory.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
                  child: const EmptyState(
                    icon: Icons.monitor_weight_outlined,
                    title: 'No weight entries',
                    subtitle: 'Start tracking your body weight',
                  ),
                )
              else ...[
                Container(
                  height: 200,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
                  child: _BodyWeightChart(entries: bwHistory.reversed.toList(), settings: settings),
                ),
                const SizedBox(height: 12),
                // Recent entries
                ...bwHistory.take(10).map((e) => ListTile(
                  dense: true,
                  title: Text('${settings.displayWeight(e.weight).toStringAsFixed(1)} ${settings.weightLabel}',
                    style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
                  subtitle: Text(DateFormat('EEE, MMM d yyyy').format(e.date),
                    style: TextStyle(color: mutedColor, fontSize: 12)),
                  trailing: IconButton(
                    icon: Icon(Icons.delete_outline, color: mutedColor, size: 18),
                    onPressed: () => userProv.deleteBodyWeightEntry(e.id),
                  ),
                )),
              ],
            ],
          );
        },
      ),
    );
  }

  void _editProfile(BuildContext context, UserProvider prov, UserModel user) {
    final nameCtrl = TextEditingController(text: user.name);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
        title: const Text('Edit Profile'),
        content: TextField(
          controller: nameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              user.name = nameCtrl.text.trim();
              await prov.updateUser(user);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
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
          decoration: InputDecoration(labelText: 'Weight', suffixText: settings.weightLabel),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final display = double.tryParse(ctrl.text);
              if (display == null || display <= 0) return;
              await context.read<UserProvider>().logBodyWeight(userId, settings.toKg(display));
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _BodyWeightChart extends StatelessWidget {
  final List<BodyWeightEntryModel> entries;
  final SettingsProvider settings;
  const _BodyWeightChart({required this.entries, required this.settings});

  @override
  Widget build(BuildContext context) {
    if (entries.length < 2) {
      return Center(child: Text('Need at least 2 entries',
        style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? AppColors.textMuted : AppColors.lightTextMuted)));
    }

    final spots = entries.asMap().entries.map((e) => FlSpot(
      e.key.toDouble(),
      settings.displayWeight(e.value.weight),
    )).toList();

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
            '${s.y.toStringAsFixed(1)} ${settings.weightLabel}',
            const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          )).toList(),
        ),
      ),
      lineBarsData: [LineChartBarData(
        spots: spots,
        isCurved: true,
        color: AppColors.secondary,
        barWidth: 3,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: false),
        belowBarData: BarAreaData(show: true, color: AppColors.secondary.withValues(alpha: 0.1)),
      )],
    ));
  }
}
