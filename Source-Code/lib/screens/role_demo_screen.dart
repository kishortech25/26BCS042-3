import 'package:material_ui/material_ui.dart';

import '../models/demo_role.dart';
import '../theme/app_theme.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/status_chip.dart';

/// Role-aware demo screen illustrating Manager, Staff, and Volunteer views.
///
/// Clearly states that roles and sharing are simulated locally and must be
/// server-enforced with authenticated sync in production multi-user deployments.
class RoleDemoScreen extends StatefulWidget {
  const RoleDemoScreen({super.key});

  @override
  State<RoleDemoScreen> createState() => _RoleDemoScreenState();
}

class _RoleDemoScreenState extends State<RoleDemoScreen> {
  DemoRole _selectedRole = DemoRole.manager;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Role-Aware Demo')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: PrivacyBadge(label: 'Simulated Roles • Local Offline Prototype'),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: scheme.errorContainer.withAlpha(110),
              borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.security_outlined, size: 18, color: scheme.onErrorContainer),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Roles and sharing behaviour are simulated locally in this prototype. '
                    'For real multi-user use, permissions must be enforced by the server and '
                    'data must sync through authenticated access — hiding a screen in the app '
                    'is not sufficient security.',
                    style: TextStyle(fontSize: 12, color: scheme.onErrorContainer),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Select Simulated Role', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            children: DemoRole.values.map((role) {
              return ChoiceChip(
                label: Text(role.name[0].toUpperCase() + role.name.substring(1)),
                selected: _selectedRole == role,
                onSelected: (_) => setState(() => _selectedRole = role),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            color: scheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(_selectedRole.label, style: textTheme.titleMedium)),
                      StatusChip.pending('Simulated'),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(_selectedRole.description, style: textTheme.bodyMedium),
                  const Divider(height: AppSpacing.lg),
                  Text('Visible Demo Features', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  ..._selectedRole.visibleFeatures.map(
                    (f) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, size: 16, color: AppTheme.availableColor),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(child: Text(f, style: textTheme.bodySmall)),
                        ],
                      ),
                    ),
                  ),
                  if (_selectedRole.restrictedInRealApp.isNotEmpty) ...[
                    const Divider(height: AppSpacing.lg),
                    Text('Requires Server-Side Restriction', style: textTheme.labelLarge),
                    const SizedBox(height: AppSpacing.xs),
                    ..._selectedRole.restrictedInRealApp.map(
                      (r) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            const Icon(Icons.lock_outline, size: 16, color: AppTheme.warningColor),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(child: Text(r, style: textTheme.bodySmall)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
