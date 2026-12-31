import 'package:material_ui/material_ui.dart';

import '../models/volunteer.dart';
import '../models/volunteer_shift.dart';
import '../services/privacy_masker.dart';
import '../theme/app_theme.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/state_views.dart';
import '../widgets/status_chip.dart';

/// Volunteer profiles and shift scheduling screen (internal staff view).
class VolunteersScreen extends StatefulWidget {
  const VolunteersScreen({super.key});

  @override
  State<VolunteersScreen> createState() => _VolunteersScreenState();
}

class _VolunteersScreenState extends State<VolunteersScreen> {
  final List<Volunteer> _volunteers = const [
    Volunteer(
      id: 'VOL-01',
      fullName: 'Asha Verma (fictional)',
      role: 'Dog Walker',
      email: 'asha.demo@shelter.local',
      phone: '555-010-2411',
    ),
    Volunteer(
      id: 'VOL-02',
      fullName: 'Rohan Nair (fictional)',
      role: 'Care Assistant',
      email: 'rohan.demo@shelter.local',
      phone: '555-010-8834',
    ),
  ];

  final List<VolunteerShift> _shifts = [
    VolunteerShift(
      id: 'SHF-01',
      volunteerId: 'VOL-01',
      volunteerName: 'Asha Verma (fictional)',
      date: DateTime(2026, 12, 31),
      timeSlot: '09:00 - 12:00',
      taskArea: 'Dog Walking',
    ),
    VolunteerShift(
      id: 'SHF-02',
      volunteerId: 'VOL-02',
      volunteerName: 'Rohan Nair (fictional)',
      date: DateTime(2027, 1, 1),
      timeSlot: '12:00 - 15:00',
      taskArea: 'Kennel Care',
      completed: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        children: [
          const OfflineNoticeBanner(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text('Volunteers & Shifts', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: PrivacyBadge(label: 'Internal Staff View • Masked Contacts'),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Volunteer Profiles', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                ..._volunteers.map(
                  (v) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Card(
                      color: scheme.surfaceContainerLow,
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                        title: Text(v.fullName),
                        subtitle: Text(
                          '${v.role} • ${PrivacyMasker.maskEmail(v.email)} • ${PrivacyMasker.maskPhone(v.phone)}',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Scheduled Shifts', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                ..._shifts.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Card(
                      color: scheme.surfaceContainerLow,
                      child: ListTile(
                        title: Text('${s.taskArea} — ${s.volunteerName}'),
                        subtitle: Text(
                          '${s.date.year}-${s.date.month.toString().padLeft(2, '0')}-${s.date.day.toString().padLeft(2, '0')} • ${s.timeSlot}',
                        ),
                        trailing: s.completed
                            ? StatusChip.available('Done')
                            : StatusChip.pending('Open'),
                        onTap: () {
                          final idx = _shifts.indexOf(s);
                          setState(() {
                            _shifts[idx] = VolunteerShift(
                              id: s.id,
                              volunteerId: s.volunteerId,
                              volunteerName: s.volunteerName,
                              date: s.date,
                              timeSlot: s.timeSlot,
                              taskArea: s.taskArea,
                              completed: !s.completed,
                            );
                          });
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
