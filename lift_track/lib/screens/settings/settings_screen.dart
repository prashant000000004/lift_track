// lib/screens/settings/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../providers/settings_provider.dart';
import '../../services/export_service.dart';
import '../../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;
    final textColor = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final mutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<SettingsProvider>(
        builder: (ctx, settings, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Theme ────────────────────────
            _SectionTitle(title: 'Appearance', color: textColor),
            Container(
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                _ThemeTile(label: 'Dark', icon: Icons.dark_mode, selected: settings.themeMode == ThemeMode.dark,
                  onTap: () => settings.setThemeMode(ThemeMode.dark)),
                Divider(height: 1, color: isDark ? AppColors.divider : AppColors.lightDivider),
                _ThemeTile(label: 'Light', icon: Icons.light_mode, selected: settings.themeMode == ThemeMode.light,
                  onTap: () => settings.setThemeMode(ThemeMode.light)),
                Divider(height: 1, color: isDark ? AppColors.divider : AppColors.lightDivider),
                _ThemeTile(label: 'System', icon: Icons.settings_brightness, selected: settings.themeMode == ThemeMode.system,
                  onTap: () => settings.setThemeMode(ThemeMode.system)),
              ]),
            ),
            const SizedBox(height: 24),

            // ── Units ────────────────────────
            _SectionTitle(title: 'Units', color: textColor),
            Container(
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                _OptionTile(label: 'Kilograms (kg)', selected: settings.weightUnit == 'kg',
                  onTap: () => settings.setWeightUnit('kg')),
                Divider(height: 1, color: isDark ? AppColors.divider : AppColors.lightDivider),
                _OptionTile(label: 'Pounds (lbs)', selected: settings.weightUnit == 'lbs',
                  onTap: () => settings.setWeightUnit('lbs')),
              ]),
            ),
            const SizedBox(height: 24),

            // ── Rest Timer ────────────────────
            _SectionTitle(title: 'Rest Timer', color: textColor),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Auto-start after logging set', style: TextStyle(color: textColor)),
                  Switch(
                    value: settings.autoStartRestTimer,
                    activeColor: AppColors.primary,
                    onChanged: (v) => settings.setAutoStartRestTimer(v),
                  ),
                ]),
                const SizedBox(height: 12),
                Text('Default Duration: ${settings.restTimerDuration}s', style: TextStyle(color: mutedColor, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: [30, 60, 90, 120, 180, 300].map((s) =>
                  ChoiceChip(
                    label: Text(_formatDuration(s)),
                    selected: settings.restTimerDuration == s,
                    selectedColor: AppColors.primary,
                    onSelected: (_) => settings.setRestTimerDuration(s),
                    labelStyle: TextStyle(
                      color: settings.restTimerDuration == s ? Colors.white : mutedColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ).toList()),
              ]),
            ),
            const SizedBox(height: 24),

            // ── Data ────────────────────────
            _SectionTitle(title: 'Data', color: textColor),
            Container(
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.upload, color: AppColors.primary),
                  title: Text('Export Data', style: TextStyle(color: textColor)),
                  subtitle: Text('Share backup file', style: TextStyle(color: mutedColor, fontSize: 12)),
                  onTap: () => _export(context),
                ),
                Divider(height: 1, color: isDark ? AppColors.divider : AppColors.lightDivider),
                ListTile(
                  leading: const Icon(Icons.download, color: AppColors.primary),
                  title: Text('Import Data', style: TextStyle(color: textColor)),
                  subtitle: Text('Restore from backup', style: TextStyle(color: mutedColor, fontSize: 12)),
                  onTap: () => _import(context),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    if (seconds >= 60) return '${seconds ~/ 60}m';
    return '${seconds}s';
  }

  void _export(BuildContext context) async {
    try {
      await ExportService.exportAndShare();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _import(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) return;

      final file = File(result.files.single.path!);
      final jsonStr = await file.readAsString();
      final count = await ExportService.importFromJsonString(jsonStr);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imported $count records successfully!'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final Color color;
  const _SectionTitle({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w700)),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _ThemeTile({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: selected ? AppColors.primary : Colors.grey),
      title: Text(label, style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? AppColors.textPrimary : AppColors.lightTextPrimary)),
      trailing: selected ? const Icon(Icons.check_circle, color: AppColors.primary, size: 20) : null,
      onTap: onTap,
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _OptionTile({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label, style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? AppColors.textPrimary : AppColors.lightTextPrimary)),
      trailing: selected ? const Icon(Icons.check_circle, color: AppColors.primary, size: 20) : null,
      onTap: onTap,
    );
  }
}
