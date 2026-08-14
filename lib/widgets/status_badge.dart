import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool isLarge;

  const StatusBadge({
    super.key,
    required this.status,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = status.toUpperCase();

    Color bg;
    Color fg;
    IconData icon;

    switch (s) {
      case 'ACTIVE':
      case 'VERIFIED':
        bg = AppColors.primary.withValues(alpha: 0.2);
        fg = AppColors.primary;
        icon = Icons.check_circle;
        break;
      case 'RECALLED':
      case 'DO NOT CONSUME':
        bg = AppColors.danger.withValues(alpha: 0.2);
        fg = AppColors.danger;
        icon = Icons.cancel;
        break;
      case 'SPLIT':
        bg = AppColors.secondary.withValues(alpha: 0.2);
        fg = AppColors.secondary;
        icon = Icons.call_split;
        break;
      case 'PROCESSED':
      case 'MERGED':
        bg = Colors.purple.withValues(alpha: 0.2);
        fg = Colors.purpleAccent;
        icon = Icons.merge_type;
        break;
      case 'EXCURSION':
      case 'WARNING':
        bg = AppColors.warning.withValues(alpha: 0.2);
        fg = AppColors.warning;
        icon = Icons.warning_amber;
        break;
      default:
        bg = AppColors.surfaceLight;
        fg = AppColors.textSecondary;
        icon = Icons.info;
    }

    final padding = isLarge
        ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 4);

    final fontSize = isLarge ? 14.0 : 12.0;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: fontSize + 2, color: fg),
          const SizedBox(width: 6),
          Text(
            s,
            style: TextStyle(
              color: fg,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
