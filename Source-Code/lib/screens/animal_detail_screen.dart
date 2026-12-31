import 'package:material_ui/material_ui.dart';

import '../models/animal.dart';
import '../models/medical_event.dart';
import '../theme/app_theme.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/status_chip.dart';

/// Detailed profile screen for a single animal.
class AnimalDetailScreen extends StatelessWidget {
  const AnimalDetailScreen({
    super.key,
    required this.animal,
    this.medicalEvents = const [],
  });

  final Animal animal;
  final List<MedicalEvent> medicalEvents;

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  StatusChip _statusChip(String status) => switch (status) {
        'Available' => StatusChip.available('Adoption: Available'),
        'Pending Adoption' => StatusChip.pending('Adoption: Pending'),
        'Adopted' => StatusChip.available('Adoption: Completed'),
        _ => StatusChip.medical('Care: $status'),
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(animal.name)),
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
              _statusChip(animal.status),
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
                  _InfoRow(label: 'Intake Date', value: _formatDate(animal.intakeDate)),
                  _InfoRow(label: 'Care Status', value: animal.status),
                  if (animal.notes.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text('Care Notes', style: textTheme.labelLarge),
                    const SizedBox(height: 2),
                    Text(animal.notes, style: textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Medical History', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (medicalEvents.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Text('No medical events recorded yet.'),
              ),
            )
          else
            ...medicalEvents.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Card(
                  color: scheme.surfaceContainerLow,
                  child: ListTile(
                    leading: Icon(
                      event.completed ? Icons.check_circle_outline : Icons.medical_services_outlined,
                      color: event.completed ? AppTheme.availableColor : AppTheme.medicalColor,
                    ),
                    title: Text('${event.type} — ${event.summary}'),
                    subtitle: Text(
                      '${_formatDate(event.eventDate)} • By ${event.recordedBy}'
                      '${event.nextDueDate != null ? '\nNext due: ${_formatDate(event.nextDueDate!)}' : ''}',
                    ),
                    isThreeLine: event.nextDueDate != null,
                  ),
                ),
              ),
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
