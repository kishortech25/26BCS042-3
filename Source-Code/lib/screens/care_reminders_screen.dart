import 'package:material_ui/material_ui.dart';

import '../models/care_reminder.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/status_chip.dart';

/// Local care reminders screen for veterinary appointments, prescribed care tasks, and follow-ups.
///
/// Explicitly reminds staff that a reminder is NOT proof that medication or care was given.
class CareRemindersScreen extends StatefulWidget {
  const CareRemindersScreen({super.key, this.initialReminders, this.animalIdFilter});

  final List<CareReminder>? initialReminders;
  final String? animalIdFilter;

  @override
  State<CareRemindersScreen> createState() => _CareRemindersScreenState();
}

class _CareRemindersScreenState extends State<CareRemindersScreen> {
  String _filter = 'All';

  late final List<CareReminder> _reminders = widget.initialReminders != null
      ? List.of(widget.initialReminders!)
      : [
          CareReminder(
            id: 'REM-301',
            animalId: 'SHL-1002',
            animalName: 'Luna',
            title: 'Ear infection follow-up check',
            category: 'Veterinary Appointment',
            dueDate: DateTime.now().subtract(const Duration(days: 1)),
            medicalEventId: 'MED-202',
            notes: 'Confirm with vet if follow-up treatment is needed.',
          ),
          CareReminder(
            id: 'REM-302',
            animalId: 'SHL-1002',
            animalName: 'Luna',
            title: 'Ear drops prescribed care task',
            category: 'Prescribed Care Task',
            dueDate: DateTime.now().add(const Duration(days: 1)),
            medicalEventId: 'MED-202',
            notes: 'Follow vet-supplied instructions only.',
          ),
          CareReminder(
            id: 'REM-303',
            animalId: 'SHL-1001',
            animalName: 'Milo',
            title: 'Annual vaccination follow-up',
            category: 'Follow-up Date',
            dueDate: DateTime.now().add(const Duration(days: 14)),
            medicalEventId: 'MED-201',
            completed: true,
            completedBy: 'Nurse Patel (fictional)',
            completedAt: DateTime.now().subtract(const Duration(days: 2)),
          ),
        ];

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  StatusChip _chipForStatus(CareReminderStatus status) => switch (status) {
        CareReminderStatus.overdue => StatusChip.urgent('Overdue'),
        CareReminderStatus.upcoming => StatusChip.pending('Upcoming'),
        CareReminderStatus.completed => StatusChip.available('Completed'),
      };

  Future<void> _reschedule(int index) async {
    final current = _reminders[index];
    final picked = await showDatePicker(
      context: context,
      initialDate: current.dueDate.isBefore(DateTime.now()) ? DateTime.now() : current.dueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() => _reminders[index] = current.reschedule(picked));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Rescheduled "${current.title}" to ${_fmtDate(picked)}.')),
    );
  }

  Future<void> _complete(int index) async {
    final current = _reminders[index];
    final confirmed = await showSensitiveChangeConfirmation(
      context,
      title: 'Mark Task Completed?',
      message: 'Confirm that "${current.title}" for ${current.animalName} was actually performed. '
          'A reminder alone is not proof that medication or care was given.',
      confirmLabel: 'Confirm Completed',
    );
    if (!confirmed || !mounted) return;
    setState(() => _reminders[index] = current.markCompleted(staffName: 'Staff (local demo)'));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final visible = _reminders.asMap().entries.where((entry) {
      final r = entry.value;
      if (widget.animalIdFilter != null && r.animalId != widget.animalIdFilter) return false;
      final s = r.statusAt(now);
      return switch (_filter) {
        'Overdue' => s == CareReminderStatus.overdue,
        'Upcoming' => s == CareReminderStatus.upcoming,
        'Completed' => s == CareReminderStatus.completed,
        _ => true,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Care Reminders')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: PrivacyBadge(label: 'Local Reminders • Fictional Demo Data'),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 18),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'A reminder is a scheduling aid only — it must not be treated as proof '
                    'that medication or care was actually given.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            children: ['All', 'Overdue', 'Upcoming', 'Completed'].map((f) {
              return ChoiceChip(
                label: Text(f),
                selected: _filter == f,
                onSelected: (_) => setState(() => _filter = f),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          if (visible.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Text('No reminders match the selected filter.'),
              ),
            )
          else
            ...visible.map((entry) {
              final idx = entry.key;
              final reminder = entry.value;
              final status = reminder.statusAt(now);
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
                              child: Text(reminder.title, style: textTheme.titleMedium),
                            ),
                            _chipForStatus(status),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${reminder.animalName} (${reminder.animalId}) • ${reminder.category}',
                          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 4),
                        Text('Due: ${_fmtDate(reminder.dueDate)}', style: textTheme.bodyMedium),
                        if (reminder.notes.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(reminder.notes, style: textTheme.bodySmall),
                        ],
                        if (reminder.completed && reminder.completedBy != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Completed by ${reminder.completedBy}'
                            '${reminder.completedAt != null ? ' on ${_fmtDate(reminder.completedAt!)}' : ''}',
                            style: textTheme.bodySmall?.copyWith(color: AppTheme.availableColor),
                          ),
                        ] else ...[
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _reschedule(idx),
                                icon: const Icon(Icons.schedule, size: 18),
                                label: const Text('Reschedule'),
                              ),
                              FilledButton.icon(
                                onPressed: () => _complete(idx),
                                icon: const Icon(Icons.check_circle_outline, size: 18),
                                label: const Text('Mark Completed'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
