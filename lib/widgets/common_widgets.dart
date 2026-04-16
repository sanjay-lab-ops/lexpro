import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/case_model.dart';

class StatusBadge extends StatelessWidget {
  final CaseStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final colors = {
      CaseStatus.active: (AppColors.info, const Color(0xFFEFF6FF)),
      CaseStatus.hearing: (AppColors.warning, const Color(0xFFFFFBEB)),
      CaseStatus.adjourned: (AppColors.textSecondary, const Color(0xFFF9FAFB)),
      CaseStatus.disposed: (AppColors.success, const Color(0xFFECFDF5)),
      CaseStatus.won: (AppColors.success, const Color(0xFFECFDF5)),
      CaseStatus.lost: (AppColors.error, const Color(0xFFFEF2F2)),
    };

    final (textColor, bgColor) = colors[status]!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withOpacity(0.3)),
      ),
      child: Text(
        status.label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class CaseTypeBadge extends StatelessWidget {
  final CaseType caseType;

  const CaseTypeBadge({super.key, required this.caseType});

  Color get _color {
    switch (caseType) {
      case CaseType.civil: return const Color(0xFF8B5CF6);
      case CaseType.criminal: return const Color(0xFFEF4444);
      case CaseType.family: return const Color(0xFFEC4899);
      case CaseType.property: return const Color(0xFF10B981);
      case CaseType.labour: return const Color(0xFF3B82F6);
      case CaseType.consumer: return const Color(0xFFF59E0B);
      case CaseType.constitutional: return const Color(0xFF0D1B2A);
      case CaseType.revenue: return const Color(0xFF6366F1);
      case CaseType.other: return const Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        caseType.label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}

class PriorityIndicator extends StatelessWidget {
  final TaskPriority priority;

  const PriorityIndicator({super.key, required this.priority});

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (priority) {
      TaskPriority.low => (AppColors.success, 'Low'),
      TaskPriority.medium => (AppColors.info, 'Medium'),
      TaskPriority.high => (AppColors.warning, 'High'),
      TaskPriority.urgent => (AppColors.error, 'Urgent'),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              action!,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.gold,
              ),
            ),
          ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButton;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.buttonText,
    this.onButton,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (buttonText != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(onPressed: onButton, child: Text(buttonText!)),
            ],
          ],
        ),
      ),
    );
  }
}

class HearingCountdown extends StatelessWidget {
  final DateTime hearingDate;

  const HearingCountdown({super.key, required this.hearingDate});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diff = hearingDate.difference(now);
    final days = diff.inDays;

    Color color;
    String text;

    if (days < 0) {
      color = AppColors.textSecondary;
      text = 'Passed';
    } else if (days == 0) {
      color = AppColors.error;
      text = 'TODAY';
    } else if (days == 1) {
      color = AppColors.error;
      text = 'Tomorrow';
    } else if (days <= 3) {
      color = AppColors.warning;
      text = 'In $days days';
    } else if (days <= 7) {
      color = AppColors.info;
      text = 'In $days days';
    } else {
      color = AppColors.success;
      text = DateFormat('dd MMM').format(hearingDate);
    }

    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }
}
