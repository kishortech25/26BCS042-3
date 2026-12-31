import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/stat_card.dart';

enum DonationRange { sevenDays, thirtyDays, allTime }

/// Main dashboard for shelter staff with clickable KPI cards and date-range donation filter.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.onOpenAnimals,
    this.onOpenMedical,
    this.onOpenVolunteers,
    this.onOpenAdoptions,
    this.onOpenDonations,
  });

  final VoidCallback? onOpenAnimals;
  final VoidCallback? onOpenMedical;
  final VoidCallback? onOpenVolunteers;
  final VoidCallback? onOpenAdoptions;
  final VoidCallback? onOpenDonations;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DonationRange _selectedRange = DonationRange.thirtyDays;

  String get _donationAmount => switch (_selectedRange) {
        DonationRange.sevenDays => '\$640',
        DonationRange.thirtyDays => '\$2,480',
        DonationRange.allTime => '\$14,920',
      };

  String get _donationLabel => switch (_selectedRange) {
        DonationRange.sevenDays => 'Last 7 days (fictional)',
        DonationRange.thirtyDays => 'Last 30 days (fictional)',
        DonationRange.allTime => 'All time (fictional)',
      };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('Animal Shelter Manager', style: textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Daily staff overview',
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Align(
            alignment: Alignment.centerLeft,
            child: PrivacyBadge(),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Donation Date Range', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: const Text('7 Days'),
                selected: _selectedRange == DonationRange.sevenDays,
                onSelected: (_) => setState(() => _selectedRange = DonationRange.sevenDays),
              ),
              ChoiceChip(
                label: const Text('30 Days'),
                selected: _selectedRange == DonationRange.thirtyDays,
                onSelected: (_) => setState(() => _selectedRange = DonationRange.thirtyDays),
              ),
              ChoiceChip(
                label: const Text('All Time'),
                selected: _selectedRange == DonationRange.allTime,
                onSelected: (_) => setState(() => _selectedRange = DonationRange.allTime),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          StatCard(
            title: 'Animals in Care',
            value: '24',
            subtitle: '14 dogs, 8 cats, 2 rabbits',
            icon: Icons.pets_rounded,
            accentColor: AppTheme.seed,
            onTap: widget.onOpenAnimals ?? () {},
          ),
          const SizedBox(height: AppSpacing.md),
          StatCard(
            title: 'Upcoming Medical Appointments',
            value: '5',
            subtitle: '2 due today • tap to review',
            icon: Icons.medical_services_outlined,
            accentColor: AppTheme.medicalColor,
            onTap: widget.onOpenMedical ?? () {},
          ),
          const SizedBox(height: AppSpacing.md),
          StatCard(
            title: 'Open Volunteer Shifts',
            value: '6',
            subtitle: '3 shifts this weekend',
            icon: Icons.calendar_month_outlined,
            accentColor: AppTheme.warningColor,
            onTap: widget.onOpenVolunteers ?? () {},
          ),
          const SizedBox(height: AppSpacing.md),
          StatCard(
            title: 'Adoption Progress',
            value: '3 Pending',
            subtitle: '2 approved • 7 completed',
            icon: Icons.favorite_outline,
            accentColor: AppTheme.availableColor,
            onTap: widget.onOpenAdoptions ?? () {},
          ),
          const SizedBox(height: AppSpacing.md),
          StatCard(
            title: 'Donation Totals',
            value: _donationAmount,
            subtitle: _donationLabel,
            icon: Icons.volunteer_activism_outlined,
            accentColor: AppTheme.seed,
            onTap: widget.onOpenDonations ?? () {},
          ),
        ],
      ),
    );
  }
}
