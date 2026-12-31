import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Accessible status chip that always pairs an icon and text label with color.
/// Never communicates urgent or medical status through color alone.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  factory StatusChip.urgent(String label) => StatusChip(
        label: label,
        icon: Icons.priority_high_rounded,
        color: AppTheme.urgentColor,
      );

  factory StatusChip.medical(String label) => StatusChip(
        label: label,
        icon: Icons.medical_services_outlined,
        color: AppTheme.medicalColor,
      );

  factory StatusChip.available(String label) => StatusChip(
        label: label,
        icon: Icons.check_circle_outline,
        color: AppTheme.availableColor,
      );

  factory StatusChip.pending(String label) => StatusChip(
        label: label,
        icon: Icons.schedule_outlined,
        color: AppTheme.warningColor,
      );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          border: Border.all(color: color.withValues(alpha: 0.45)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
