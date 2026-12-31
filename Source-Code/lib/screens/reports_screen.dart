import 'package:material_ui/material_ui.dart';

import '../models/adoption_record.dart';
import '../models/animal.dart';
import '../models/donation.dart';
import '../models/volunteer_shift.dart';
import '../services/funder_report_service.dart';
import '../theme/app_theme.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/state_views.dart';

/// Privacy-safe aggregated funder reports screen (no personal contact details).
///
/// Calculates every total directly from the underlying records for reconciliation.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _range = 'All Time';

  late final List<Animal> _animals = [
    Animal(
      id: 'SHL-1001',
      name: 'Milo',
      species: 'Dog',
      breed: 'Labrador Mix',
      ageLabel: '2 years (est.)',
      sex: 'Male',
      status: 'Available',
      intakeDate: DateTime(2026, 12, 10),
    ),
    Animal(
      id: 'SHL-1002',
      name: 'Luna',
      species: 'Cat',
      breed: 'Domestic Shorthair',
      ageLabel: '1 year (est.)',
      sex: 'Female',
      status: 'In Care',
      intakeDate: DateTime(2026, 12, 20),
    ),
    Animal(
      id: 'SHL-1003',
      name: 'Clover',
      species: 'Rabbit',
      breed: 'Holland Lop',
      ageLabel: '8 months (est.)',
      sex: 'Female',
      status: 'Adopted',
      intakeDate: DateTime(2026, 10, 28),
    ),
  ];

  late final List<AdoptionRecord> _adoptions = [
    AdoptionRecord(
      id: 'ADP-01',
      animalId: 'SHL-1003',
      animalName: 'Clover',
      applicantName: 'Kiran Das (fictional)',
      applicantContact: 'kiran.demo@adopt.local',
      applicationDate: DateTime(2026, 12, 27),
      status: 'Completed',
    ),
  ];

  late final List<VolunteerShift> _shifts = [
    VolunteerShift(
      id: 'SHF-01',
      volunteerId: 'VOL-01',
      volunteerName: 'Asha Verma (fictional)',
      date: DateTime(2026, 12, 28),
      timeSlot: '09:00 - 12:00',
      taskArea: 'Dog Walking',
      attendanceStatus: 'Attended',
      completed: true,
    ),
    VolunteerShift(
      id: 'SHF-02',
      volunteerId: 'VOL-02',
      volunteerName: 'Rohan Nair (fictional)',
      date: DateTime(2026, 12, 30),
      timeSlot: '12:00 - 15:00',
      taskArea: 'Kennel Care',
      attendanceStatus: 'Attended',
      completed: true,
    ),
  ];

  late final List<Donation> _donations = [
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

  bool _inRange(DateTime date, DateTime now) {
    final days = now.difference(date).inDays;
    return switch (_range) {
      '7 Days' => days <= 7,
      '30 Days' => days <= 30,
      '90 Days' => days <= 90,
      _ => true,
    };
  }

  /// Parses shift duration in hours from a slot like `"09:00 - 12:00"`.
  double _shiftHours(String slot) {
    final parts = slot.split('-');
    if (parts.length != 2) return 0;
    final start = int.tryParse(parts[0].trim().split(':').first) ?? 0;
    final end = int.tryParse(parts[1].trim().split(':').first) ?? 0;
    return (end - start).clamp(0, 24).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final intakeCount = _animals.where((a) => _inRange(a.intakeDate, now)).length;
    final inCareCount = _animals.where((a) => a.status != 'Adopted').length;
    final completedAdoptions = _adoptions
        .where((a) => a.status == 'Completed' && _inRange(a.applicationDate, now))
        .length;
    final completedShifts = _shifts.where((s) => s.completed && _inRange(s.date, now)).toList();
    final volunteerHours = completedShifts.fold<double>(0, (sum, s) => sum + _shiftHours(s.timeSlot));

    final rangeDonations = _donations.where((d) => _inRange(d.date, now)).toList();
    final cashTotal = rangeDonations
        .where((d) => d.type == 'Cash')
        .fold<double>(0, (sum, d) => sum + d.amount);
    final bankTotal = rangeDonations
        .where((d) => d.type == 'Bank')
        .fold<double>(0, (sum, d) => sum + d.amount);
    final inKindItems = rangeDonations.where((d) => d.type == 'In-Kind').toList();

    final reportData = FunderReportData(
      shelterName: 'Animal Shelter Manager (Demo Shelter)',
      reportingPeriod: _range,
      intakeCount: intakeCount,
      inCareCount: inCareCount,
      completedAdoptions: completedAdoptions,
      volunteerHours: volunteerHours,
      completedShifts: completedShifts.length,
      cashTotal: cashTotal,
      bankTotal: bankTotal,
      inKindCount: inKindItems.length,
    );
    final maxMonetary = (cashTotal > bankTotal ? cashTotal : bankTotal).clamp(1.0, double.infinity);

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
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: ['7 Days', '30 Days', '90 Days', 'All Time'].map((r) {
                    return ChoiceChip(
                      label: Text(r),
                      selected: _range == r,
                      onSelected: (_) => setState(() => _range = r),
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
                        Text(
                          'Shelter Summary ($_range)',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text('• Animal intake: $intakeCount'),
                        Text('• Animals currently in care: $inCareCount'),
                        Text('• Completed adoptions: $completedAdoptions'),
                        Text(
                          '• Volunteer hours: ${volunteerHours.toStringAsFixed(1)} hrs '
                          '(${completedShifts.length} shifts)',
                        ),
                        const Divider(height: AppSpacing.lg),
                        const Text('Donation Breakdown (Reconciled from Records)',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: AppSpacing.xs),
                        Text('• Cash donations: USD ${cashTotal.toStringAsFixed(2)}'),
                        Text('• Bank donations: USD ${bankTotal.toStringAsFixed(2)}'),
                        Text('• Monetary total (Cash + Bank): USD ${(cashTotal + bankTotal).toStringAsFixed(2)}'),
                        Text('• In-Kind donations: ${inKindItems.length} item record(s)'),
                        ...inKindItems.map((d) => Text('   - ${d.quantityLabel} (${d.purpose})')),
                        const SizedBox(height: AppSpacing.md),
                        const Text(
                          'All figures are calculated directly from offline fictional demo records. '
                          'Personal names, phone numbers, and emails are excluded.',
                          style: TextStyle(fontSize: 12),
                        ),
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
                        const Text('Donation Breakdown Chart', style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: AppSpacing.sm),
                        _BarRow(label: 'Cash', value: cashTotal, maxValue: maxMonetary, color: AppTheme.availableColor),
                        const SizedBox(height: AppSpacing.xs),
                        _BarRow(label: 'Bank', value: bankTotal, maxValue: maxMonetary, color: AppTheme.seed),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'In-Kind donations (${inKindItems.length}) are shown separately from monetary bars.',
                          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: () {
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          useSafeArea: true,
                          builder: (ctx) => Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('PDF Report Preview', style: Theme.of(ctx).textTheme.titleLarge),
                                  const SizedBox(height: AppSpacing.sm),
                                  SelectableText(
                                    reportData.toPrintableSummary(),
                                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('Preview PDF'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Print dialog ready via `printing` package when Flutter is installed.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.print_outlined),
                      label: const Text('Print'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Privacy-safe report ready to share (no donor/medical details).'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('Share'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.color,
  });

  final String label;
  final double value;
  final double maxValue;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ratio = (value / maxValue).clamp(0.0, 1.0);
    return Row(
      children: [
        SizedBox(width: 48, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 14,
              color: color,
              backgroundColor: color.withAlpha(40),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text('USD ${value.toStringAsFixed(0)}'),
      ],
    );
  }
}
