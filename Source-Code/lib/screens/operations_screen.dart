import 'package:material_ui/material_ui.dart';

import '../models/adoption_record.dart';
import '../models/donation.dart';
import '../services/privacy_masker.dart';
import '../theme/app_theme.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/state_views.dart';
import '../widgets/status_chip.dart';

import 'forms/shelter_forms.dart';

/// Donations & Adoptions screen keeping internal staff records separate from public previews.
class OperationsScreen extends StatefulWidget {
  const OperationsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<OperationsScreen> createState() => _OperationsScreenState();
}

class _OperationsScreenState extends State<OperationsScreen> {
  final List<Donation> _donations = [
    Donation(
      id: 'DON-01',
      donorName: 'Priya Menon (fictional)',
      donorEmail: 'priya.demo@donor.local',
      amount: 250,
      currency: 'USD',
      type: 'Bank',
      date: DateTime(2026, 12, 20),
      purpose: 'Medical Fund',
      isRestricted: true,
      restrictionNote: 'Emergency vet care only',
    ),
    Donation(
      id: 'DON-02',
      donorName: 'Green Paws Club (fictional)',
      donorEmail: 'club@demo.local',
      amount: 400,
      currency: 'USD',
      type: 'Cash',
      date: DateTime(2026, 12, 26),
      purpose: 'Food & Supplies',
    ),
    Donation(
      id: 'DON-03',
      donorName: '',
      donorEmail: '',
      amount: 0,
      currency: 'USD',
      type: 'In-Kind',
      quantityLabel: '10 bags of dog food',
      date: DateTime(2026, 12, 29),
      purpose: 'Food & Supplies',
      isAnonymous: true,
    ),
  ];

  void _openDonationForm({Donation? existing, int? index}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(sheetCtx).viewInsets.bottom),
        child: DonationForm(
          existingDonation: existing,
          onSaved: (saved) {
            setState(() {
              if (index != null) {
                _donations[index] = saved;
              } else {
                _donations.insert(0, saved);
              }
            });
            Navigator.of(sheetCtx).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adoptions = [
      AdoptionRecord(
        id: 'ADP-01',
        animalId: 'SHL-1001',
        animalName: 'Milo',
        applicantName: 'Kiran Das (fictional)',
        applicantContact: 'kiran.demo@adopt.local',
        applicationDate: DateTime(2026, 12, 27),
        status: 'Pending',
        notes: 'Family home with fenced yard.',
      ),
    ];

    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: SafeArea(
        child: Column(
          children: [
            const OfflineNoticeBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Donations & Adoptions', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  const PrivacyBadge(label: 'Internal Staff Records • Fictional Data'),
                  const TabBar(
                    tabs: [
                      Tab(icon: Icon(Icons.volunteer_activism_outlined), text: 'Donations'),
                      Tab(icon: Icon(Icons.favorite_outline), text: 'Adoptions'),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _DonationsTab(
                    donations: _donations,
                    onAdd: () => _openDonationForm(),
                    onEdit: (idx, d) => _openDonationForm(existing: d, index: idx),
                  ),
                  _AdoptionsTab(adoptions: adoptions),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonationsTab extends StatelessWidget {
  const _DonationsTab({
    required this.donations,
    required this.onAdd,
    required this.onEdit,
  });

  final List<Donation> donations;
  final VoidCallback onAdd;
  final void Function(int index, Donation donation) onEdit;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: const Text('Record Donation (No Payment Processing)'),
        ),
        const SizedBox(height: AppSpacing.md),
        if (donations.isEmpty)
          const EmptyStateView(
            icon: Icons.volunteer_activism_outlined,
            title: 'No donations recorded',
            message: 'Record a fictional donation to track totals offline.',
          )
        else
          ...donations.asMap().entries.map((entry) {
            final idx = entry.key;
            final d = entry.value;
            final valueLabel = d.type == 'In-Kind' && d.quantityLabel.isNotEmpty
                ? d.quantityLabel
                : '${d.currency} ${d.amount.toStringAsFixed(0)}';
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Card(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                child: ListTile(
                  leading: const Icon(Icons.volunteer_activism_outlined, color: AppTheme.seed),
                  title: Text('${d.displayDonor} — $valueLabel'),
                  subtitle: Text(
                    '${d.type} • ${d.purpose}'
                    '${d.isRestricted ? ' • Restricted' : ''}'
                    '${!d.isAnonymous && d.donorEmail.isNotEmpty ? '\n${PrivacyMasker.maskEmail(d.donorEmail)}' : ''}'
                    '${d.correctionCount > 0 ? '\nCorrections: ${d.correctionCount}' : ''}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: 'Correct entry',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => onEdit(idx, d),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _AdoptionsTab extends StatelessWidget {
  const _AdoptionsTab({required this.adoptions});
  final List<AdoptionRecord> adoptions;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        OutlinedButton.icon(
          onPressed: () {
            showModalBottomSheet<void>(
              context: context,
              builder: (ctx) => Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Public Adoption Listing Preview', style: Theme.of(ctx).textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Milo (SHL-1001) — Dog, Labrador Mix, 2 years (est.)\n'
                      'Status: Available\n\n'
                      'Private staff notes, applicant names, and contact details are excluded from public previews.',
                    ),
                  ],
                ),
              ),
            );
          },
          icon: const Icon(Icons.visibility_outlined),
          label: const Text('Preview Public Adoption Listing'),
        ),
        const SizedBox(height: AppSpacing.md),
        if (adoptions.isEmpty)
          const EmptyStateView(
            icon: Icons.favorite_outline,
            title: 'No adoption applications',
            message: 'Internal adoption applications will appear here.',
          )
        else
          ...adoptions.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Card(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                child: ListTile(
                  title: Text('${a.animalName} (${a.animalId})'),
                  subtitle: Text(
                    'Applicant: ${a.applicantName}\n'
                    'Contact: ${PrivacyMasker.maskEmail(a.applicantContact)}',
                  ),
                  isThreeLine: true,
                  trailing: StatusChip.pending(a.status),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
