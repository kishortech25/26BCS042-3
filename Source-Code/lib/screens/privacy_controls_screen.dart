import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/privacy_badge.dart';

/// User-controlled privacy, export, backup, and data-deletion screen.
class PrivacyControlsScreen extends StatefulWidget {
  const PrivacyControlsScreen({super.key});

  @override
  State<PrivacyControlsScreen> createState() => _PrivacyControlsScreenState();
}

class _PrivacyControlsScreenState extends State<PrivacyControlsScreen> {
  bool _includePrivateInExport = false;
  DateTime? _lastBackupAt;
  bool _dataCleared = false;

  Future<void> _exportData() async {
    final preview = _includePrivateInExport
        ? 'Export includes fictional internal records (masked by default in UI).'
        : 'Privacy-safe export: donor contact info, applicant contacts, and medical notes excluded.';
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Export App Data (JSON Preview)', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(preview),
            const SizedBox(height: AppSpacing.sm),
            const SelectableText(
              '{\n'
              '  "prototype": "Animal Shelter Manager",\n'
              '  "fictionalDataOnly": true,\n'
              '  "animals": 3,\n'
              '  "donations": 3,\n'
              '  "adoptions": 1\n'
              '}',
              style: TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _backupData() {
    setState(() => _lastBackupAt = DateTime.now());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Local offline backup snapshot created (fictional demo data).')),
    );
  }

  Future<void> _deleteAllData() async {
    final confirmed = await showSensitiveChangeConfirmation(
      context,
      title: 'Delete All Local App Data?',
      message: 'This clears all locally stored fictional demo records from this session. '
          'In production, back up encrypted records before deleting.',
      confirmLabel: 'Delete Data',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _dataCleared = true;
      _lastBackupAt = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Local demo data cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Data Controls')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: PrivacyBadge(label: 'Fictional Demo Data • Local Storage Only'),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            color: scheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Protected Record Categories', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  const Text('• Medical records — vet/staff-supplied only; edit history retained.'),
                  const Text('• Donor records — emails masked in lists; excluded from funder reports.'),
                  const Text('• Adoption applicants — contacts masked; excluded from public listings.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            color: scheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Data Controls', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Include private fields in export'),
                    subtitle: const Text('Off by default for safer sharing'),
                    value: _includePrivateInExport,
                    onChanged: (v) => setState(() => _includePrivateInExport = v),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      FilledButton.icon(
                        onPressed: _exportData,
                        icon: const Icon(Icons.download_outlined, size: 18),
                        label: const Text('Export Data'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _backupData,
                        icon: const Icon(Icons.backup_outlined, size: 18),
                        label: const Text('Back Up'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _deleteAllData,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Delete Data'),
                      ),
                    ],
                  ),
                  if (_lastBackupAt != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Last local backup: ${_lastBackupAt!.toIso8601String().split('T').first}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                  if (_dataCleared) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Local demo data has been cleared for this session.',
                      style: textTheme.bodySmall?.copyWith(color: scheme.error),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            color: scheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Known Privacy Limitations (Prototype)', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    '• This offline prototype uses fictional demo data only.\n'
                    '• Local storage is not encrypted yet; production builds should use '
                    'secure platform storage / encrypted SQLite.\n'
                    '• Role checks are simulated in the UI; real multi-user access requires '
                    'server-enforced authentication and permissions.\n'
                    '• Never commit passwords, API keys, real personal records, or private '
                    'animal photos to Git.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
