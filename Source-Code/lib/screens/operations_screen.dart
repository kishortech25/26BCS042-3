import 'package:material_ui/material_ui.dart';

import '../models/adoption_listing.dart';
import '../models/adoption_record.dart';
import '../models/donation.dart';
import '../services/privacy_masker.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_dialog.dart';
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

  AdoptionListing _listing = const AdoptionListing(
    animalId: 'SHL-1001',
    displayName: 'Milo',
    species: 'Dog (Labrador Mix)',
    observedTemperament: 'Friendly, walks well on a leash, calm around children.',
    careRequirements: 'Daily walks, fenced outdoor space preferred, standard adult diet.',
    availability: 'Available',
    photoLabel: 'Milo — outdoor portrait (approved demo)',
    photoApproved: true,
    staffApproved: false,
  );

  void _editPublicListing() {
    final temperamentCtrl = TextEditingController(text: _listing.observedTemperament);
    final careCtrl = TextEditingController(text: _listing.careRequirements);
    String availability = _listing.availability;
    bool photoApproved = _listing.photoApproved;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            MediaQuery.of(sheetCtx).viewInsets.bottom + AppSpacing.md,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Public Listing — ${_listing.displayName}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Confidential internal records, medical details, and private contact info '
                  'are excluded from public listings.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: temperamentCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Observed Temperament'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: careCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Care Requirements'),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: availability,
                  decoration: const InputDecoration(labelText: 'Availability'),
                  items: const ['Available', 'Pending Adoption', 'Adopted']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setSheetState(() => availability = v ?? availability),
                ),
                const SizedBox(height: AppSpacing.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Staff-approved photo'),
                  subtitle: Text(_listing.photoLabel),
                  value: photoApproved,
                  onChanged: (v) => setSheetState(() => photoApproved = v),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () {
                    setState(() {
                      _listing = _listing.copyWith(
                        observedTemperament: temperamentCtrl.text.trim(),
                        careRequirements: careCtrl.text.trim(),
                        availability: availability,
                        photoApproved: photoApproved,
                        staffApproved: false, // Re-approval required after edits
                      );
                    });
                    Navigator.of(sheetCtx).pop();
                  },
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save Draft Preview'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleListingApproval() async {
    if (!_listing.photoApproved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Approve a photo before publishing this listing.')),
      );
      return;
    }
    final nextApproved = !_listing.staffApproved;
    final confirmed = await showSensitiveChangeConfirmation(
      context,
      title: nextApproved ? 'Approve Public Listing?' : 'Unpublish Listing?',
      message: nextApproved
          ? 'Confirm that ${_listing.displayName}\'s public listing contains no confidential '
              'internal records, medical details, or private information.'
          : 'Return ${_listing.displayName}\'s listing to Draft state?',
      confirmLabel: nextApproved ? 'Approve & Publish' : 'Move to Draft',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _listing = _listing.copyWith(
        staffApproved: nextApproved,
        approvedBy: nextApproved ? 'Staff (local demo)' : null,
        approvedAt: nextApproved ? DateTime.now() : null,
      );
    });
  }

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

  final List<AdoptionRecord> _adoptions = [
    AdoptionRecord(
      id: 'ADP-01',
      animalId: 'SHL-1001',
      animalName: 'Milo',
      applicantName: 'Kiran Das (fictional)',
      applicantContact: 'kiran.demo@adopt.local',
      applicationDate: DateTime(2026, 12, 27),
      status: 'Review',
      responsibleStaff: 'Maya Rao (staff)',
      stageHistory: [
        AdoptionStageEntry(
          stage: 'Enquiry',
          date: DateTime(2026, 12, 25),
          staffMember: 'Maya Rao (staff)',
          note: 'Initial phone enquiry received.',
        ),
        AdoptionStageEntry(
          stage: 'Application',
          date: DateTime(2026, 12, 27),
          staffMember: 'Maya Rao (staff)',
          note: 'Application submitted.',
        ),
      ],
      notes: 'Family home with fenced yard.',
    ),
  ];

  Future<void> _updateAdoptionStage(int index) async {
    final record = _adoptions[index];
    String selectedStage = record.status;
    final staffCtrl = TextEditingController(text: record.responsibleStaff);
    final noteCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: Text('Update Stage — ${record.animalName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedStage,
                decoration: const InputDecoration(labelText: 'Adoption Stage'),
                items: const ['Enquiry', 'Application', 'Review', 'Approved', 'Completed', 'Rejected']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setDialogState(() => selectedStage = v ?? selectedStage),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: staffCtrl,
                decoration: const InputDecoration(labelText: 'Responsible Staff *'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: noteCtrl,
                decoration: const InputDecoration(labelText: 'Stage Note (optional)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogCtx).pop(false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.of(dialogCtx).pop(true), child: const Text('Continue')),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    final staffName = staffCtrl.text.trim().isEmpty ? record.responsibleStaff : staffCtrl.text.trim();
    final doubleConfirmed = await showSensitiveChangeConfirmation(
      context,
      title: 'Confirm Animal Status Change',
      message: 'Move ${record.animalName} (${record.animalId}) to stage "$selectedStage" '
          '(recorded by $staffName)? This change will be saved in stage history.',
      confirmLabel: 'Confirm Change',
    );
    if (!doubleConfirmed || !mounted) return;
    setState(() {
      _adoptions[index] = record.advanceStage(
        newStage: selectedStage,
        staffMember: staffName,
        note: noteCtrl.text.trim(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final adoptions = _adoptions;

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
                  _AdoptionsTab(
                    adoptions: adoptions,
                    listing: _listing,
                    onEditListing: _editPublicListing,
                    onToggleApproval: _toggleListingApproval,
                    onUpdateStage: _updateAdoptionStage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonationsTab extends StatefulWidget {
  const _DonationsTab({
    required this.donations,
    required this.onAdd,
    required this.onEdit,
  });

  final List<Donation> donations;
  final VoidCallback onAdd;
  final void Function(int index, Donation donation) onEdit;

  @override
  State<_DonationsTab> createState() => _DonationsTabState();
}

class _DonationsTabState extends State<_DonationsTab> {
  String _typeFilter = 'All';
  bool _restrictedOnly = false;
  bool _last30Days = false;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final filtered = widget.donations.asMap().entries.where((entry) {
      final d = entry.value;
      final matchesType = _typeFilter == 'All' || d.type == _typeFilter;
      final matchesRestricted = !_restrictedOnly || d.isRestricted;
      final matchesDate = !_last30Days || now.difference(d.date).inDays <= 30;
      return matchesType && matchesRestricted && matchesDate;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        FilledButton.icon(
          onPressed: widget.onAdd,
          icon: const Icon(Icons.add),
          label: const Text('Record Donation (No Payment Processing)'),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            ...['All', 'Cash', 'Bank', 'In-Kind'].map((t) {
              return ChoiceChip(
                label: Text(t),
                selected: _typeFilter == t,
                onSelected: (_) => setState(() => _typeFilter = t),
              );
            }),
            FilterChip(
              label: const Text('Restricted'),
              selected: _restrictedOnly,
              onSelected: (v) => setState(() => _restrictedOnly = v),
            ),
            FilterChip(
              label: const Text('Last 30 Days'),
              selected: _last30Days,
              onSelected: (v) => setState(() => _last30Days = v),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (filtered.isEmpty)
          const EmptyStateView(
            icon: Icons.volunteer_activism_outlined,
            title: 'No matching donations',
            message: 'Adjust your filters or record a new donation offline.',
          )
        else
          ...filtered.map((entry) {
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
                    onPressed: () => widget.onEdit(idx, d),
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
  const _AdoptionsTab({
    required this.adoptions,
    required this.listing,
    required this.onEditListing,
    required this.onToggleApproval,
    required this.onUpdateStage,
  });

  final List<AdoptionRecord> adoptions;
  final AdoptionListing listing;
  final VoidCallback onEditListing;
  final VoidCallback onToggleApproval;
  final ValueChanged<int> onUpdateStage;

  void _showPublicPreview(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Public Listing — ${listing.displayName}',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                ),
                listing.canPublish
                    ? StatusChip.available('Approved')
                    : StatusChip.pending('Draft'),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Species: ${listing.species}'),
            Text('Availability: ${listing.availability}'),
            Text('Photo: ${listing.photoApproved ? listing.photoLabel : 'Pending staff approval'}'),
            const SizedBox(height: AppSpacing.xs),
            Text('Observed Temperament: ${listing.observedTemperament}'),
            Text('Care Requirements: ${listing.careRequirements}'),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Confidential internal records, medical details, and private applicant '
              'information are excluded from this public preview.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Card(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Public Listing Preview (${listing.displayName})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    listing.canPublish
                        ? StatusChip.available('Published')
                        : StatusChip.pending('Draft'),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  listing.canPublish
                      ? 'Approved by ${listing.approvedBy ?? 'staff'}'
                      : 'Not published until staff approves listing and photo.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _showPublicPreview(context),
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: const Text('Preview'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onEditListing,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit Listing'),
                    ),
                    FilledButton.icon(
                      onPressed: onToggleApproval,
                      icon: Icon(
                        listing.staffApproved ? Icons.unpublished_outlined : Icons.verified_outlined,
                        size: 18,
                      ),
                      label: Text(listing.staffApproved ? 'Unpublish' : 'Approve & Publish'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (adoptions.isEmpty)
          const EmptyStateView(
            icon: Icons.favorite_outline,
            title: 'No adoption applications',
            message: 'Internal adoption applications will appear here.',
          )
        else
          ...adoptions.asMap().entries.map(
            (entry) {
              final idx = entry.key;
              final a = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Card(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${a.animalName} (${a.animalId})',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            a.status == 'Completed' || a.status == 'Approved'
                                ? StatusChip.available(a.status)
                                : StatusChip.pending(a.status),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Applicant: ${a.applicantName} • ${PrivacyMasker.maskEmail(a.applicantContact)}\n'
                          'Responsible: ${a.responsibleStaff} • History entries: ${a.stageHistory.length}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (a.stageHistory.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Last update: ${a.stageHistory.last.stage} by ${a.stageHistory.last.staffMember}'
                            '${a.stageHistory.last.note.isNotEmpty ? ' — ${a.stageHistory.last.note}' : ''}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton.icon(
                          onPressed: () => onUpdateStage(idx),
                          icon: const Icon(Icons.track_changes, size: 18),
                          label: const Text('Update Stage'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
