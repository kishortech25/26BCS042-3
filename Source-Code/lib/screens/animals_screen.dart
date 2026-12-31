import 'package:material_ui/material_ui.dart';

import '../models/animal.dart';
import '../models/intake_record.dart';
import '../models/medical_event.dart';
import '../theme/app_theme.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/status_chip.dart';
import 'animal_detail_screen.dart';
import 'forms/shelter_forms.dart';

/// Searchable list of animal cards (fictional demo data) linking to [AnimalDetailScreen].
class AnimalsScreen extends StatefulWidget {
  const AnimalsScreen({super.key, this.animals, this.medicalEvents});

  final List<Animal>? animals;
  final List<MedicalEvent>? medicalEvents;

  @override
  State<AnimalsScreen> createState() => _AnimalsScreenState();
}

class _AnimalsScreenState extends State<AnimalsScreen> {
  String _query = '';
  String _speciesFilter = 'All';
  String _statusFilter = 'All';
  String _intakeDateFilter = 'All Dates';
  bool _availableOnly = false;

  late final List<Animal> _defaultAnimals = [
    Animal(
      id: 'SHL-1001',
      name: 'Milo',
      species: 'Dog',
      breed: 'Labrador Mix',
      ageLabel: '2 years (est.)',
      sex: 'Male',
      status: 'Available',
      intakeDate: DateTime(2026, 11, 14),
      notes: 'Friendly, walks well on a leash, good with children.',
    ),
    Animal(
      id: 'SHL-1002',
      name: 'Luna',
      species: 'Cat',
      breed: 'Domestic Shorthair',
      ageLabel: '1 year (est.)',
      sex: 'Female',
      status: 'In Care',
      intakeDate: DateTime(2026, 12, 2),
      notes: 'Recovering from minor ear infection. Checkup due soon.',
    ),
    Animal(
      id: 'SHL-1003',
      name: 'Clover',
      species: 'Rabbit',
      breed: 'Holland Lop',
      ageLabel: '8 months (est.)',
      sex: 'Female',
      status: 'Pending Adoption',
      intakeDate: DateTime(2026, 10, 28),
      notes: 'Calm indoor rabbit; enjoys leafy greens.',
    ),
  ];

  late final List<MedicalEvent> _defaultEvents = [
    MedicalEvent(
      id: 'MED-201',
      animalId: 'SHL-1001',
      eventDate: DateTime(2026, 11, 18),
      type: 'Vaccination',
      summary: 'Rabies & DHPP booster completed',
      recordedBy: 'Dr. Rao (fictional)',
      nextDueDate: DateTime(2027, 11, 18),
      completed: true,
    ),
    MedicalEvent(
      id: 'MED-202',
      animalId: 'SHL-1002',
      eventDate: DateTime(2026, 12, 20),
      type: 'Medication',
      summary: 'Ear drops course — twice daily for 7 days',
      recordedBy: 'Nurse Patel (fictional)',
      nextDueDate: DateTime(2027, 1, 2),
    ),
  ];

  late final List<Animal> _animals = widget.animals != null ? List.of(widget.animals!) : _defaultAnimals;
  final Map<String, IntakeRecord> _intakeRecords = {};

  void _openIntakeForm() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
        child: AnimalIntakeForm(
          existingShelterIds: _animals.map((a) => a.id).toList(),
          onSaved: (animal) {
            setState(() => _animals.insert(0, animal));
            Navigator.of(sheetContext).pop();
          },
          onIntakeSaved: (animal, intake) {
            setState(() {
              _animals.insert(0, animal);
              _intakeRecords[animal.id] = intake;
            });
            Navigator.of(sheetContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Intake saved for ${animal.name} (${animal.id}).')),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allAnimals = _animals;
    final allEvents = widget.medicalEvents ?? _defaultEvents;

    final now = DateTime.now();
    final filtered = allAnimals.where((a) {
      final matchesSpecies = _speciesFilter == 'All' || a.species == _speciesFilter;
      final matchesStatus = _statusFilter == 'All' || a.status == _statusFilter;
      final matchesAvailability = !_availableOnly || a.status == 'Available';
      final ageDays = now.difference(a.intakeDate).inDays;
      final matchesDate = switch (_intakeDateFilter) {
        'Last 30 Days' => ageDays <= 30,
        'Last 90 Days' => ageDays <= 90,
        _ => true,
      };
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          a.name.toLowerCase().contains(q) ||
          a.id.toLowerCase().contains(q) ||
          a.breed.toLowerCase().contains(q) ||
          a.species.toLowerCase().contains(q);
      return matchesSpecies && matchesStatus && matchesAvailability && matchesDate && matchesQuery;
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openIntakeForm,
        icon: const Icon(Icons.add),
        label: const Text('Intake Animal'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Animals', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  const PrivacyBadge(),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search by name, shelter ID, species, or breed',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ...['All', 'Dog', 'Cat', 'Rabbit'].map((species) {
                        return ChoiceChip(
                          label: Text(species),
                          selected: _speciesFilter == species,
                          onSelected: (_) => setState(() => _speciesFilter = species),
                        );
                      }),
                      FilterChip(
                        label: const Text('Available Only'),
                        selected: _availableOnly,
                        onSelected: (v) => setState(() => _availableOnly = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ...['All', 'In Care', 'Available', 'Pending Adoption'].map((st) {
                          return Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.xs),
                            child: ChoiceChip(
                              label: Text(st == 'All' ? 'Any Status' : st),
                              selected: _statusFilter == st,
                              onSelected: (_) => setState(() => _statusFilter = st),
                            ),
                          );
                        }),
                        ...['All Dates', 'Last 30 Days', 'Last 90 Days'].map((d) {
                          return Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.xs),
                            child: ChoiceChip(
                              label: Text(d),
                              selected: _intakeDateFilter == d,
                              onSelected: (_) => setState(() => _intakeDateFilter = d),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('No animals match your search.'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        88,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final animal = filtered[index];
                        final events = allEvents.where((e) => e.animalId == animal.id).toList();
                        return _AnimalCard(
                          animal: animal,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => AnimalDetailScreen(
                                animal: animal,
                                medicalEvents: events,
                                intakeRecord: _intakeRecords[animal.id],
                                onStatusChanged: (newStatus) {
                                  final idx = _animals.indexWhere((a) => a.id == animal.id);
                                  if (idx != -1) {
                                    setState(() => _animals[idx] = _animals[idx].copyWith(status: newStatus));
                                  }
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimalCard extends StatelessWidget {
  const _AnimalCard({required this.animal, required this.onTap});

  final Animal animal;
  final VoidCallback onTap;

  StatusChip _statusChip(String status) => switch (status) {
        'Available' => StatusChip.available('Available'),
        'Pending Adoption' => StatusChip.pending('Pending Adoption'),
        'In Care' => StatusChip.medical('In Care'),
        _ => StatusChip.pending(status),
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: scheme.primaryContainer,
                child: Icon(Icons.pets_rounded, color: scheme.onPrimaryContainer, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${animal.name} (${animal.id})', style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${animal.species} • ${animal.breed} • ${animal.ageLabel}',
                      style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _statusChip(animal.status),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
