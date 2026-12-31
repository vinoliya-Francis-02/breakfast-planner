import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.backgroundColor,
    this.icon,
  });

  factory StatusBadge.prepared({String label = 'Prepared'}) {
    return StatusBadge(
      label: label,
      color: AppTheme.sageGreen,
      backgroundColor: AppTheme.softSage,
      icon: Icons.check_circle_rounded,
    );
  }

  factory StatusBadge.pending({String label = 'Pending'}) {
    return StatusBadge(
      label: label,
      color: const Color(0xFFB45309),
      backgroundColor: AppTheme.softOrangeTint,
      icon: Icons.schedule_rounded,
    );
  }

  final String label;
  final Color color;
  final Color? backgroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
