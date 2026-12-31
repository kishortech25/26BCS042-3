import 'package:material_ui/material_ui.dart';

import '../models/volunteer.dart';
import '../models/volunteer_shift.dart';
import '../services/id_generator.dart';
import '../services/privacy_masker.dart';
import '../theme/app_theme.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/state_views.dart';
import '../widgets/status_chip.dart';

/// Volunteer profiles and shift scheduling screen (internal staff view).
///
/// Includes overlap & capacity checks, substitutions, and attendance confirmation.
class VolunteersScreen extends StatefulWidget {
  const VolunteersScreen({super.key});

  @override
  State<VolunteersScreen> createState() => _VolunteersScreenState();
}

class _VolunteersScreenState extends State<VolunteersScreen> {
  String _shiftStatusFilter = 'All';
  bool _upcomingOnly = false;

  final List<Volunteer> _volunteers = const [
    Volunteer(
      id: 'VOL-01',
      fullName: 'Asha Verma (fictional)',
      role: 'Dog Walker',
      email: 'asha.demo@shelter.local',
      phone: '555-010-2411',
      availability: 'Mon, Wed, Fri • 09:00 - 12:00',
      assignedDuties: ['Dog Walking', 'Front Desk'],
    ),
    Volunteer(
      id: 'VOL-02',
      fullName: 'Rohan Nair (fictional)',
      role: 'Care Assistant',
      email: 'rohan.demo@shelter.local',
      phone: '555-010-8834',
      availability: 'Tue, Thu, Sat • 12:00 - 15:00',
      assignedDuties: ['Kennel Care', 'Feeding'],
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
      maxCapacity: 2,
    ),
    VolunteerShift(
      id: 'SHF-02',
      volunteerId: 'VOL-02',
      volunteerName: 'Rohan Nair (fictional)',
      date: DateTime(2027, 1, 1),
      timeSlot: '12:00 - 15:00',
      taskArea: 'Kennel Care',
      maxCapacity: 2,
      attendanceStatus: 'Attended',
      completed: true,
    ),
  ];

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _openScheduleSheet() {
    Volunteer selected = _volunteers.first;
    String slot = '09:00 - 12:00';
    String taskArea = 'Dog Walking';
    DateTime date = DateTime.now();
    String? errorMessage;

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Schedule Volunteer Shift', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<Volunteer>(
                initialValue: selected,
                decoration: const InputDecoration(labelText: 'Volunteer *'),
                items: _volunteers
                    .map((v) => DropdownMenuItem(value: v, child: Text(v.fullName)))
                    .toList(),
                onChanged: (v) => setSheetState(() => selected = v ?? selected),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: taskArea,
                decoration: const InputDecoration(labelText: 'Task Area *'),
                items: const ['Dog Walking', 'Kennel Care', 'Feeding', 'Front Desk']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setSheetState(() => taskArea = v ?? taskArea),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: slot,
                decoration: const InputDecoration(labelText: 'Time Slot *'),
                items: const ['09:00 - 12:00', '12:00 - 15:00', '15:00 - 18:00']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setSheetState(() => slot = v ?? slot),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: sheetCtx,
                    initialDate: date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) setSheetState(() => date = picked);
                },
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text('Shift Date: ${_fmtDate(date)}'),
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: () {
                  final hasOverlap = _shifts.any(
                    (s) => s.volunteerId == selected.id && s.sameDayAndSlot(date, slot),
                  );
                  if (hasOverlap) {
                    setSheetState(() {
                      errorMessage = '${selected.fullName} already has an overlapping shift for $slot.';
                    });
                    return;
                  }
                  final slotCount = _shifts
                      .where((s) => s.taskArea == taskArea && s.sameDayAndSlot(date, slot))
                      .length;
                  if (slotCount >= 2) {
                    setSheetState(() {
                      errorMessage = '$taskArea is at capacity (2/2) for $slot.';
                    });
                    return;
                  }
                  setState(() {
                    _shifts.insert(
                      0,
                      VolunteerShift(
                        id: IdGenerator.next('SHF'),
                        volunteerId: selected.id,
                        volunteerName: selected.fullName,
                        date: date,
                        timeSlot: slot,
                        taskArea: taskArea,
                      ),
                    );
                  });
                  Navigator.of(sheetCtx).pop();
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Assign Shift'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _substituteShift(int index) {
    final shift = _shifts[index];
    final replacement = _volunteers.firstWhere(
      (v) => v.id != shift.volunteerId,
      orElse: () => _volunteers.first,
    );
    setState(() {
      _shifts[index] = shift.withSubstitute(
        newVolunteerId: replacement.id,
        newVolunteerName: replacement.fullName,
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${replacement.fullName} assigned as substitute for ${shift.volunteerName}.')),
    );
  }

  StatusChip _chipForShift(VolunteerShift s) => switch (s.attendanceStatus) {
        'Attended' => StatusChip.available('Attended'),
        'Substituted' => StatusChip.pending('Substituted'),
        _ => StatusChip.pending('Scheduled'),
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openScheduleSheet,
        icon: const Icon(Icons.add),
        label: const Text('Schedule Shift'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineNoticeBanner(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 88),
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
                          title: Text('${v.fullName} • ${v.role}'),
                          subtitle: Text(
                            '${PrivacyMasker.maskEmail(v.email)} • ${PrivacyMasker.maskPhone(v.phone)}\n'
                            'Available: ${v.availability}'
                            '${v.assignedDuties.isNotEmpty ? '\nDuties: ${v.assignedDuties.join(', ')}' : ''}',
                          ),
                          isThreeLine: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Scheduled Shifts', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ...['All', 'Scheduled', 'Attended', 'Substituted'].map((st) {
                        return ChoiceChip(
                          label: Text(st),
                          selected: _shiftStatusFilter == st,
                          onSelected: (_) => setState(() => _shiftStatusFilter = st),
                        );
                      }),
                      FilterChip(
                        label: const Text('Today / Upcoming'),
                        selected: _upcomingOnly,
                        onSelected: (v) => setState(() => _upcomingOnly = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ..._shifts.asMap().entries.where((entry) {
                    final s = entry.value;
                    final matchesStatus =
                        _shiftStatusFilter == 'All' || s.attendanceStatus == _shiftStatusFilter;
                    final today = DateTime.now();
                    final startOfToday = DateTime(today.year, today.month, today.day);
                    final matchesDate = !_upcomingOnly || !s.date.isBefore(startOfToday);
                    return matchesStatus && matchesDate;
                  }).map((entry) {
                    final idx = entry.key;
                    final s = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Card(
                        color: scheme.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${s.taskArea} — ${s.volunteerName}',
                                      style: textTheme.titleSmall,
                                    ),
                                  ),
                                  _chipForShift(s),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_fmtDate(s.date)} • ${s.timeSlot} • Max capacity: ${s.maxCapacity}',
                                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                              if (s.substituteFor != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    'Covering for: ${s.substituteFor}',
                                    style: textTheme.bodySmall,
                                  ),
                                ),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: AppSpacing.sm,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => _substituteShift(idx),
                                    icon: const Icon(Icons.swap_horiz, size: 18),
                                    label: const Text('Substitute'),
                                  ),
                                  FilledButton.icon(
                                    onPressed: () {
                                      setState(() {
                                        _shifts[idx] = s.withAttendance(
                                          s.attendanceStatus == 'Attended' ? 'Scheduled' : 'Attended',
                                        );
                                      });
                                    },
                                    icon: const Icon(Icons.check_circle_outline, size: 18),
                                    label: Text(
                                      s.attendanceStatus == 'Attended'
                                          ? 'Mark Scheduled'
                                          : 'Confirm Attendance',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
