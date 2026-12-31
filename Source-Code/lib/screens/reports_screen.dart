import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/state_views.dart';

/// Privacy-safe aggregated funder reports screen (no personal contact details).
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Column(
        children: [
          const OfflineNoticeBanner(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text('Funder Reports', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: PrivacyBadge(label: 'Aggregated Only • No Private Contact Info'),
                ),
                const SizedBox(height: AppSpacing.lg),
                Card(
                  color: scheme.surfaceContainerLow,
                  child: const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Shelter Summary (Fictional Demo Data)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        SizedBox(height: AppSpacing.sm),
                        Text('• Animals currently in care: 24 (14 dogs, 8 cats, 2 rabbits)'),
                        Text('• Completed adoptions (YTD): 7'),
                        Text('• Volunteer shifts completed: 42'),
                        Text('• Total donations (All Time): \$14,920'),
                        SizedBox(height: AppSpacing.md),
                        Text(
                          'All figures are generated from offline fictional demo records. '
                          'Personal names, phone numbers, and emails are excluded.',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('PDF export will be enabled with the pdf & printing packages.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Export Printable Summary'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
