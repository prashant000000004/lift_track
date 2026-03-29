// lib/widgets/common_widgets.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── Stat Card ──────────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final IconData? icon;
  final Color? valueColor;

  const StatCard({
    super.key, required this.label, required this.value,
    this.subtitle, this.icon, this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;
    final mutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;
    final primaryText = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            if (icon != null) ...[Icon(icon, size: 16, color: mutedColor), const SizedBox(width: 6)],
            Text(label, style: TextStyle(color: mutedColor, fontSize: 12, fontWeight: FontWeight.w500)),
          ]),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(
            color: valueColor ?? primaryText, fontSize: 24,
            fontWeight: FontWeight.w800, letterSpacing: -0.5,
          )),
          if (subtitle != null) Text(subtitle!, style: TextStyle(color: mutedColor, fontSize: 11)),
        ],
      ),
    );
  }
}

// ── Section Header ─────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final primaryText = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textPrimary : AppColors.lightTextPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.w700)),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// ── Muscle Group Badge ─────────────────────────────────────────────
class MuscleGroupBadge extends StatelessWidget {
  final String group;
  const MuscleGroupBadge({super.key, required this.group});

  static const _colors = {
    'Chest': Color(0xFF1565C0), 'Back': Color(0xFF2E7D32),
    'Shoulders': Color(0xFF6A1B9A), 'Biceps': Color(0xFF00838F),
    'Triceps': Color(0xFF00695C), 'Quads': Color(0xFF558B2F),
    'Hamstrings': Color(0xFF4E342E), 'Glutes': Color(0xFF880E4F),
    'Calves': Color(0xFF37474F), 'Core': Color(0xFF4527A0),
    'Adductors': Color(0xFF795548), 'Abductors': Color(0xFF455A64),
    'Legs': Color(0xFF33691E),
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[group] ?? const Color(0xFF333333);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
      ),
      child: Text(group, style: TextStyle(
        color: Color.alphaBlend(const Color(0x66FFFFFF), color),
        fontSize: 11, fontWeight: FontWeight.w600,
      )),
    );
  }
}

// ── PR Badge ───────────────────────────────────────────────────────
class PRBadge extends StatelessWidget {
  const PRBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA000)]),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.emoji_events, size: 12, color: Colors.black),
        SizedBox(width: 3),
        Text('PR', style: TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

// ── Empty State ────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key, required this.icon, required this.title,
    required this.subtitle, this.actionLabel, this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final mutedColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textMuted : AppColors.lightTextMuted;
    final primaryText = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textPrimary : AppColors.lightTextPrimary;
    return Center(child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 64, color: mutedColor),
        const SizedBox(height: 16),
        Text(title, style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(subtitle, style: TextStyle(color: mutedColor, fontSize: 14), textAlign: TextAlign.center),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 24),
          ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ]),
    ));
  }
}

// ── Numeric Input Field ────────────────────────────────────────────
class NumericField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? suffix;
  final bool allowDecimal;

  const NumericField({
    super.key, required this.controller, required this.label,
    this.suffix, this.allowDecimal = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(
        color: isDark ? AppColors.textSecondary : AppColors.lightTextSecondary,
        fontSize: 12, fontWeight: FontWeight.w500,
      )),
      const SizedBox(height: 4),
      TextField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal, signed: false),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
          fontSize: 22, fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          suffixText: suffix,
          suffixStyle: TextStyle(color: isDark ? AppColors.textMuted : AppColors.lightTextMuted, fontSize: 14),
        ),
      ),
    ]);
  }
}

// ── Loading Overlay ────────────────────────────────────────────────
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );
  }
}

// ── Volume Chip ────────────────────────────────────────────────────
class VolumeChip extends StatelessWidget {
  final double volume;
  final bool showInTons;
  const VolumeChip({super.key, required this.volume, this.showInTons = false});

  @override
  Widget build(BuildContext context) {
    final text = showInTons
        ? '${(volume / 1000).toStringAsFixed(1)}t'
        : '${volume.toStringAsFixed(0)} kg';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: const TextStyle(
        color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600,
      )),
    );
  }
}

// ── Rest Timer Bar ─────────────────────────────────────────────────
class RestTimerBar extends StatelessWidget {
  final String displayTime;
  final double progress;
  final bool finished;
  final VoidCallback onStop;
  final VoidCallback onAdd30;

  const RestTimerBar({
    super.key, required this.displayTime, required this.progress,
    required this.finished, required this.onStop, required this.onAdd30,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: finished ? AppColors.success.withValues(alpha: 0.9) : AppColors.primary.withValues(alpha: 0.9),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 8)],
      ),
      child: Row(children: [
        Icon(finished ? Icons.check_circle : Icons.timer, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Text(
          finished ? 'Rest Complete!' : 'Rest: $displayTime',
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        if (!finished) GestureDetector(
          onTap: onAdd30,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('+30s', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onStop,
          child: const Icon(Icons.close, color: Colors.white, size: 20),
        ),
      ]),
    );
  }
}
