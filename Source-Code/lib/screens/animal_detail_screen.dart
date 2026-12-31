import 'package:material_ui/material_ui.dart';

import '../models/animal.dart';
import '../models/intake_record.dart';
import '../models/medical_event.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/status_chip.dart';
import 'care_reminders_screen.dart';
import 'forms/shelter_forms.dart';

/// Detailed profile screen for a single animal.
class AnimalDetailScreen extends StatefulWidget {
  const AnimalDetailScreen({
    super.key,
    required this.animal,
    this.medicalEvents = const [],
    this.intakeRecord,
    this.onStatusChanged,
  });

  final Animal animal;
  final List<MedicalEvent> medicalEvents;
  final IntakeRecord? intakeRecord;
  final ValueChanged<String>? onStatusChanged;

  @override
  State<AnimalDetailScreen> createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  late String _status = widget.animal.status;
  late final List<MedicalEvent> _medicalEvents = List.of(widget.medicalEvents);
  String _medicalFilter = 'All';

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _openMedicalForm({MedicalEvent? existingEvent, int? index}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
        child: MedicalEntryForm(
          animalId: widget.animal.id,
          existingEvent: existingEvent,
          onSaved: (saved) {
            setState(() {
              if (index != null) {
                _medicalEvents[index] = saved;
              } else {
                _medicalEvents.insert(0, saved);
              }
            });
            Navigator.of(sheetContext).pop();
          },
        ),
      ),
    );
  }

  StatusChip _statusChip(String status) => switch (status) {
        'Available' => StatusChip.available('Adoption: Available'),
        'Pending Adoption' => StatusChip.pending('Adoption: Pending'),
        'Adopted' => StatusChip.available('Adoption: Completed'),
        _ => StatusChip.medical('Care: $status'),
      };

  Future<void> _updateCareStatus(String? nextStatus) async {
    if (nextStatus == null || nextStatus == _status) return;
    final confirmed = await showSensitiveChangeConfirmation(
      context,
      title: 'Update Care Status?',
      message: 'Authorised staff action: change ${widget.animal.name} (${widget.animal.id}) '
          'from "$_status" to "$nextStatus"?',
      confirmLabel: 'Update Status',
    );
    if (!confirmed || !mounted) return;
    setState(() => _status = nextStatus);
    widget.onStatusChanged?.call(nextStatus);
  }

  @override
  Widget build(BuildContext context) {
    final animal = widget.animal;
    final medicalEvents = _medicalEvents;
    final intake = widget.intakeRecord;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(animal.name),
        actions: [
          IconButton(
            tooltip: 'Care reminders',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CareRemindersScreen(animalIdFilter: animal.id),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.pets_rounded, size: 64, color: scheme.onPrimaryContainer),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Demo photo placeholder',
                    style: textTheme.labelMedium?.copyWith(color: scheme.onPrimaryContainer),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Align(
            alignment: Alignment.centerLeft,
            child: PrivacyBadge(label: 'Fictional Animal Profile • Local Demo'),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _statusChip(_status),
              StatusChip(
                label: 'ID: ${animal.id}',
                icon: Icons.badge_outlined,
                color: scheme.primary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            color: scheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profile Details', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  _InfoRow(label: 'Species', value: animal.species),
                  _InfoRow(label: 'Breed', value: animal.breed),
                  _InfoRow(label: 'Estimated Age', value: animal.ageLabel),
                  _InfoRow(label: 'Sex', value: animal.sex),
                  _InfoRow(label: 'Arrival Date', value: _formatDate(animal.intakeDate)),
                  if (animal.assignedEnclosure.isNotEmpty)
                    _InfoRow(label: 'Enclosure', value: animal.assignedEnclosure),
                  if (animal.identificationDetails.isNotEmpty)
                    _InfoRow(label: 'Identification', value: animal.identificationDetails),
                  _InfoRow(label: 'Care Status', value: _status),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: 'Update Care Status (Authorised Staff)',
                    ),
                    items: const ['In Care', 'Available', 'Pending Adoption', 'Adopted']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: _updateCareStatus,
                  ),
                  if (animal.notes.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text('Condition & Care Notes', style: textTheme.labelLarge),
                    const SizedBox(height: 2),
                    Text(animal.notes, style: textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
          if (intake != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Card(
              color: scheme.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Intake Record (${intake.id})', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    _InfoRow(label: 'Source', value: intake.source),
                    _InfoRow(label: 'Arrival Cond.', value: intake.conditionOnArrival),
                    _InfoRow(label: 'Enclosure', value: intake.assignedEnclosure),
                    _InfoRow(label: 'Recorded By', value: intake.recordedBy),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(child: Text('Medical Log', style: textTheme.titleMedium)),
              TextButton.icon(
                onPressed: () => _openMedicalForm(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Entry'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: ['All', 'Follow-up Due', 'Completed', 'Vaccination', 'Medication'].map((f) {
              return ChoiceChip(
                label: Text(f),
                selected: _medicalFilter == f,
                onSelected: (_) => setState(() => _medicalFilter = f),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (medicalEvents.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Text('No medical events recorded yet.'),
              ),
            )
          else
            ...medicalEvents.asMap().entries.where((entry) {
              final e = entry.value;
              return switch (_medicalFilter) {
                'Follow-up Due' => !e.completed && e.nextDueDate != null,
                'Completed' => e.completed,
                'Vaccination' => e.type == 'Vaccination',
                'Medication' => e.type == 'Medication',
                _ => true,
              };
            }).map(
              (entry) {
                final idx = entry.key;
                final event = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Card(
                    color: scheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            leading: Icon(
                              event.completed ? Icons.check_circle_outline : Icons.medical_services_outlined,
                              color: event.completed ? AppTheme.availableColor : AppTheme.medicalColor,
                            ),
                            title: Text('${event.type} — ${event.summary}'),
                            subtitle: Text(
                              '${_formatDate(event.eventDate)} • Added by ${event.recordedBy}'
                              '${event.createdAt != null ? ' (${_formatDate(event.createdAt!)})' : ''}'
                              '${event.medicationInstructions.isNotEmpty ? '\nInstructions: ${event.medicationInstructions}' : ''}'
                              '${event.nextDueDate != null ? '\nFollow-up due: ${_formatDate(event.nextDueDate!)}' : ''}',
                            ),
                            trailing: IconButton(
                              tooltip: 'Authorised correction',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _openMedicalForm(existingEvent: event, index: idx),
                            ),
                          ),
                          if (event.editHistory.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
                              child: Text(
                                'Edit history (${event.editHistory.length}): last corrected by '
                                '${event.editHistory.last.editedBy} on '
                                '${_formatDate(event.editHistory.last.editedAt)}'
                                '${event.editHistory.last.reason.isNotEmpty ? ' — ${event.editHistory.last.reason}' : ''}',
                                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
