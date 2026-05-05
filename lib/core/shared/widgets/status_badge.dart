import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  static const _labels = {
    'pending': 'قيد الانتظار',
    'reviewing': 'قيد المراجعة',
    'matched': 'تم التوافق',
    'rejected': 'مرفوض',
  };

  static const _colors = {
    'pending': AppColors.pending,
    'reviewing': AppColors.reviewing,
    'matched': AppColors.matched,
    'rejected': AppColors.rejected,
  };

  static const _bgColors = {
    'pending': AppColors.pendingBg,
    'reviewing': AppColors.reviewingBg,
    'matched': AppColors.matchedBg,
    'rejected': AppColors.rejectedBg,
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[status] ?? AppColors.textHint;
    final bg = _bgColors[status] ?? AppColors.surfaceVariant;
    final label = _labels[status] ?? status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.cairo(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
