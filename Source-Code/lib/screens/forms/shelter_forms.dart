import 'package:material_ui/material_ui.dart';

import '../../models/adoption_record.dart';
import '../../models/animal.dart';
import '../../models/donation.dart';
import '../../models/intake_record.dart';
import '../../models/medical_event.dart';
import '../../models/volunteer_shift.dart';
import '../../services/id_generator.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';

String _fmtDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Reusable date-picker row for shelter forms.
class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.label,
    required this.date,
    required this.onPick,
  });

  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
        if (picked != null) onPick(picked);
      },
      icon: const Icon(Icons.calendar_today_outlined, size: 18),
      label: Align(
        alignment: Alignment.centerLeft,
        child: Text('$label: ${_fmtDate(date)}'),
      ),
    );
  }
}

/// 1. Animal Intake Form (prevents duplicate shelter IDs and captures intake metadata).
class AnimalIntakeForm extends StatefulWidget {
  const AnimalIntakeForm({
    super.key,
    required this.onSaved,
    this.onIntakeSaved,
    this.existingShelterIds = const [],
  });

  final ValueChanged<Animal> onSaved;
  final void Function(Animal animal, IntakeRecord intake)? onIntakeSaved;
  final List<String> existingShelterIds;

  @override
  State<AnimalIntakeForm> createState() => _AnimalIntakeFormState();
}

class _AnimalIntakeFormState extends State<AnimalIntakeForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _shelterIdCtrl;
  final _nameCtrl = TextEditingController();
  final _breedCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _idDetailsCtrl = TextEditingController();
  final _enclosureCtrl = TextEditingController();
  final _recordedByCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _species = 'Dog';
  String _sex = 'Unknown';
  String _status = 'In Care';
  String _source = 'Stray';
  String _condition = 'Healthy';
  DateTime _intakeDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _shelterIdCtrl = TextEditingController(text: IdGenerator.next('SHL'));
  }

  @override
  void dispose() {
    _shelterIdCtrl.dispose();
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    _ageCtrl.dispose();
    _idDetailsCtrl.dispose();
    _enclosureCtrl.dispose();
    _recordedByCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  bool _isDuplicateShelterId(String id) {
    final normalized = id.trim().toLowerCase();
    return widget.existingShelterIds.any((e) => e.trim().toLowerCase() == normalized);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final shelterId = _shelterIdCtrl.text.trim();
    final animal = Animal(
      id: shelterId,
      name: _nameCtrl.text.trim(),
      species: _species,
      breed: _breedCtrl.text.trim().isEmpty ? 'Mixed' : _breedCtrl.text.trim(),
      ageLabel: _ageCtrl.text.trim(),
      sex: _sex,
      status: _status,
      intakeDate: _intakeDate,
      identificationDetails: _idDetailsCtrl.text.trim(),
      assignedEnclosure: _enclosureCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
    );
    final intake = IntakeRecord(
      id: IdGenerator.next('INT'),
      animalId: shelterId,
      intakeDate: _intakeDate,
      source: _source,
      conditionOnArrival: _condition,
      recordedBy: _recordedByCtrl.text.trim(),
      identificationDetails: _idDetailsCtrl.text.trim(),
      assignedEnclosure: _enclosureCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
    );
    if (widget.onIntakeSaved != null) {
      widget.onIntakeSaved!(animal, intake);
    } else {
      widget.onSaved(animal);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        shrinkWrap: true,
        children: [
          Text('Animal Intake Form', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _shelterIdCtrl,
            decoration: const InputDecoration(
              labelText: 'Shelter ID *',
              helperText: 'Must be unique across all animals',
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Shelter ID is required.';
              if (_isDuplicateShelterId(v)) return 'Duplicate Shelter ID. Enter a unique ID.';
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Animal Name *'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter the animal name.' : null,
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _species,
            decoration: const InputDecoration(labelText: 'Species *'),
            items: const ['Dog', 'Cat', 'Rabbit', 'Bird', 'Other']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _species = v ?? 'Dog'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _breedCtrl,
            decoration: const InputDecoration(labelText: 'Breed (optional)'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _ageCtrl,
            decoration: const InputDecoration(labelText: 'Estimated Age * (e.g., 2 years)'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter an estimated age.' : null,
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _sex,
            decoration: const InputDecoration(labelText: 'Sex'),
            items: const ['Male', 'Female', 'Unknown']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _sex = v ?? 'Unknown'),
          ),
          const SizedBox(height: AppSpacing.md),
          _DatePickerField(
            label: 'Arrival Date *',
            date: _intakeDate,
            onPick: (d) => setState(() => _intakeDate = d),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _source,
            decoration: const InputDecoration(labelText: 'Arrival Source *'),
            items: const ['Stray', 'Surrender', 'Rescue Transfer', 'Born in Shelter']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _source = v ?? 'Stray'),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _condition,
            decoration: const InputDecoration(labelText: 'Condition on Arrival *'),
            items: const ['Healthy', 'Injured', 'Needs Monitoring', 'Critical']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _condition = v ?? 'Healthy'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _idDetailsCtrl,
            decoration: const InputDecoration(
              labelText: 'Identification Details',
              hintText: 'Microchip #, collar/tag, distinctive markings',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _enclosureCtrl,
            decoration: const InputDecoration(
              labelText: 'Assigned Enclosure *',
              hintText: 'e.g., Kennel A1, Cat Suite 2',
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please assign an enclosure.' : null,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _recordedByCtrl,
            decoration: const InputDecoration(labelText: 'Recorded By (Staff Name) *'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter the staff name.' : null,
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Initial Care Status *'),
            items: const ['In Care', 'Available', 'Pending Adoption']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _status = v ?? 'In Care'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Condition & Intake Notes'),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Animal Intake'),
          ),
        ],
      ),
    );
  }
}

/// 2. Medical Entry Form (supports new entries and authorised corrections with edit history).
class MedicalEntryForm extends StatefulWidget {
  const MedicalEntryForm({
    super.key,
    required this.animalId,
    required this.onSaved,
    this.existingEvent,
  });

  final String animalId;
  final ValueChanged<MedicalEvent> onSaved;
  final MedicalEvent? existingEvent;

  @override
  State<MedicalEntryForm> createState() => _MedicalEntryFormState();
}

class _MedicalEntryFormState extends State<MedicalEntryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _summaryCtrl;
  late final TextEditingController _instructionsCtrl;
  late final TextEditingController _recordedByCtrl;
  final _reasonCtrl = TextEditingController();
  late String _type;
  late DateTime _eventDate;
  DateTime? _nextDueDate;

  bool get _isCorrection => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existingEvent;
    _type = e?.type ?? 'Veterinary Visit';
    _summaryCtrl = TextEditingController(text: e?.summary ?? '');
    _instructionsCtrl = TextEditingController(text: e?.medicationInstructions ?? '');
    _recordedByCtrl = TextEditingController(text: e?.recordedBy ?? '');
    _eventDate = e?.eventDate ?? DateTime.now();
    _nextDueDate = e?.nextDueDate;
  }

  @override
  void dispose() {
    _summaryCtrl.dispose();
    _instructionsCtrl.dispose();
    _recordedByCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final confirmed = await showSensitiveChangeConfirmation(
      context,
      title: _isCorrection ? 'Save Authorised Correction?' : 'Save Medical Entry?',
      message: _isCorrection
          ? 'The previous entry will be retained in edit history.'
          : 'Medical records are important care history. Confirm adding this $_type entry.',
      confirmLabel: _isCorrection ? 'Save Correction' : 'Save Record',
    );
    if (!confirmed) return;

    if (_isCorrection) {
      widget.onSaved(
        widget.existingEvent!.applyCorrection(
          newType: _type,
          newSummary: _summaryCtrl.text.trim(),
          newInstructions: _instructionsCtrl.text.trim(),
          editedBy: _recordedByCtrl.text.trim(),
          newNextDueDate: _nextDueDate,
          reason: _reasonCtrl.text.trim(),
        ),
      );
      return;
    }

    widget.onSaved(
      MedicalEvent(
        id: IdGenerator.next('MED'),
        animalId: widget.animalId,
        eventDate: _eventDate,
        type: _type,
        summary: _summaryCtrl.text.trim(),
        medicationInstructions: _instructionsCtrl.text.trim(),
        recordedBy: _recordedByCtrl.text.trim(),
        createdAt: DateTime.now(),
        nextDueDate: _nextDueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        shrinkWrap: true,
        children: [
          Text(
            _isCorrection ? 'Correct Medical Entry' : 'Medical Entry Form',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
            ),
            child: const Text(
              'Record staff- or vet-supplied information only. '
              'This app does not generate diagnoses or recommend medication dosages.',
              style: TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Entry Type *'),
            items: const [
              'Veterinary Visit',
              'Vaccination',
              'Treatment',
              'Medication',
              'Checkup',
              'Grooming',
              'Care',
            ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _type = v ?? 'Veterinary Visit'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _summaryCtrl,
            decoration: const InputDecoration(labelText: 'Summary / Treatment (vet-supplied) *'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please describe the medical entry.' : null,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _instructionsCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Prescribed Medication Instructions (optional)',
              hintText: 'Enter exact instructions provided by the vet',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _recordedByCtrl,
            decoration: InputDecoration(
              labelText: _isCorrection ? 'Corrected By (Authorised Staff) *' : 'Recorded By (Staff/Vet) *',
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter who recorded this entry.' : null,
          ),
          if (_isCorrection) ...[
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _reasonCtrl,
              decoration: const InputDecoration(labelText: 'Reason for Correction (audit log)'),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _DatePickerField(
            label: 'Event Date *',
            date: _eventDate,
            onPick: (d) => setState(() => _eventDate = d),
          ),
          const SizedBox(height: AppSpacing.sm),
          _DatePickerField(
            label: 'Follow-up / Next Due Date (optional)',
            date: _nextDueDate ?? _eventDate.add(const Duration(days: 30)),
            onPick: (d) => setState(() => _nextDueDate = d),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.medical_services_outlined),
            label: Text(_isCorrection ? 'Save Correction' : 'Save Medical Entry'),
          ),
        ],
      ),
    );
  }
}

/// 3. Volunteer Shift Form
class VolunteerShiftForm extends StatefulWidget {
  const VolunteerShiftForm({super.key, required this.onSaved});
  final ValueChanged<VolunteerShift> onSaved;

  @override
  State<VolunteerShiftForm> createState() => _VolunteerShiftFormState();
}

class _VolunteerShiftFormState extends State<VolunteerShiftForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  String _timeSlot = '09:00 - 12:00';
  String _taskArea = 'Kennel Care';
  DateTime _shiftDate = DateTime.now();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSaved(
      VolunteerShift(
        id: IdGenerator.next('SHF'),
        volunteerId: IdGenerator.next('VOL'),
        volunteerName: _nameCtrl.text.trim(),
        date: _shiftDate,
        timeSlot: _timeSlot,
        taskArea: _taskArea,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        shrinkWrap: true,
        children: [
          Text('Volunteer Shift Form', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Volunteer Name *'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter the volunteer name.' : null,
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _taskArea,
            decoration: const InputDecoration(labelText: 'Task Area *'),
            items: const ['Kennel Care', 'Feeding', 'Front Desk', 'Dog Walking', 'Cleaning']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _taskArea = v ?? 'Kennel Care'),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _timeSlot,
            decoration: const InputDecoration(labelText: 'Time Slot *'),
            items: const ['09:00 - 12:00', '12:00 - 15:00', '15:00 - 18:00']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _timeSlot = v ?? '09:00 - 12:00'),
          ),
          const SizedBox(height: AppSpacing.md),
          _DatePickerField(
            label: 'Shift Date *',
            date: _shiftDate,
            onPick: (d) => setState(() => _shiftDate = d),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.calendar_month_outlined),
            label: const Text('Save Shift'),
          ),
        ],
      ),
    );
  }
}

/// 4. Donation Form (record-keeping only; no payment processing).
class DonationForm extends StatefulWidget {
  const DonationForm({
    super.key,
    required this.onSaved,
    this.existingDonation,
  });

  final ValueChanged<Donation> onSaved;
  final Donation? existingDonation;

  @override
  State<DonationForm> createState() => _DonationFormState();
}

class _DonationFormState extends State<DonationForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _donorCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _quantityCtrl;
  late final TextEditingController _purposeCtrl;
  late final TextEditingController _restrictionCtrl;
  late String _type;
  late String _currency;
  late DateTime _date;
  late bool _isAnonymous;
  late bool _isRestricted;

  bool get _isCorrection => widget.existingDonation != null;

  @override
  void initState() {
    super.initState();
    final d = widget.existingDonation;
    _donorCtrl = TextEditingController(text: d?.donorName ?? '');
    _emailCtrl = TextEditingController(text: d?.donorEmail ?? '');
    _amountCtrl = TextEditingController(text: d != null && d.amount > 0 ? d.amount.toStringAsFixed(0) : '');
    _quantityCtrl = TextEditingController(text: d?.quantityLabel ?? '');
    _purposeCtrl = TextEditingController(text: d?.purpose ?? 'General Care');
    _restrictionCtrl = TextEditingController(text: d?.restrictionNote ?? '');
    _type = d?.type ?? 'Cash';
    _currency = d?.currency ?? 'USD';
    _date = d?.date ?? DateTime.now();
    _isAnonymous = d?.isAnonymous ?? false;
    _isRestricted = d?.isRestricted ?? false;
  }

  @override
  void dispose() {
    _donorCtrl.dispose();
    _emailCtrl.dispose();
    _amountCtrl.dispose();
    _quantityCtrl.dispose();
    _purposeCtrl.dispose();
    _restrictionCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final parsedAmount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final prev = widget.existingDonation;
    widget.onSaved(
      Donation(
        id: prev?.id ?? IdGenerator.next('DON'),
        donorName: _isAnonymous ? '' : _donorCtrl.text.trim(),
        donorEmail: _isAnonymous ? '' : _emailCtrl.text.trim(),
        amount: parsedAmount,
        type: _type,
        currency: _currency,
        quantityLabel: _type == 'In-Kind' ? _quantityCtrl.text.trim() : '',
        date: _date,
        purpose: _purposeCtrl.text.trim().isEmpty ? 'General Care' : _purposeCtrl.text.trim(),
        isAnonymous: _isAnonymous,
        isRestricted: _isRestricted,
        restrictionNote: _isRestricted ? _restrictionCtrl.text.trim() : '',
        correctionCount: prev != null ? prev.correctionCount + 1 : 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        shrinkWrap: true,
        children: [
          Text(
            _isCorrection ? 'Correct Donation Entry' : 'Record Donation',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
            ),
            child: const Text(
              'For recording donations only — no payment processing is performed.',
              style: TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Donation Type *'),
            items: const ['Cash', 'Bank', 'In-Kind']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _type = v ?? 'Cash'),
          ),
          const SizedBox(height: AppSpacing.sm),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Anonymous Donor'),
            value: _isAnonymous,
            onChanged: (v) => setState(() => _isAnonymous = v ?? false),
          ),
          if (!_isAnonymous) ...[
            TextFormField(
              controller: _donorCtrl,
              decoration: const InputDecoration(labelText: 'Donor Name (optional fictional)'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Donor Email (optional, masked in lists)'),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_type == 'In-Kind') ...[
            TextFormField(
              controller: _quantityCtrl,
              decoration: const InputDecoration(
                labelText: 'Quantity / Item Description *',
                hintText: 'e.g., 10 bags of dog food',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please describe the in-kind quantity or items.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Row(
            children: [
              SizedBox(
                width: 110,
                child: DropdownButtonFormField<String>(
                  initialValue: _currency,
                  decoration: const InputDecoration(labelText: 'Currency'),
                  items: const ['USD', 'INR', 'EUR', 'GBP']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _currency = v ?? 'USD'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextFormField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: _type == 'In-Kind' ? 'Estimated Value (optional)' : 'Amount *',
                  ),
                  validator: (v) {
                    if (_type == 'In-Kind' && (v == null || v.trim().isEmpty)) return null;
                    final parsed = double.tryParse(v?.trim() ?? '');
                    if (parsed == null || parsed <= 0) return 'Enter an amount > 0.';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _purposeCtrl,
            decoration: const InputDecoration(labelText: 'Purpose *'),
          ),
          const SizedBox(height: AppSpacing.sm),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Restricted Fund'),
            value: _isRestricted,
            onChanged: (v) => setState(() => _isRestricted = v ?? false),
          ),
          if (_isRestricted) ...[
            TextFormField(
              controller: _restrictionCtrl,
              decoration: const InputDecoration(labelText: 'Restriction Note (e.g., Surgery Fund only)'),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          _DatePickerField(
            label: 'Donation Date *',
            date: _date,
            onPick: (d) => setState(() => _date = d),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.volunteer_activism_outlined),
            label: Text(_isCorrection ? 'Save Correction' : 'Record Donation'),
          ),
        ],
      ),
    );
  }
}

/// 5. Adoption Listing / Application Form (confirms before status changes).
class AdoptionListingForm extends StatefulWidget {
  const AdoptionListingForm({
    super.key,
    required this.animalId,
    required this.animalName,
    required this.onSaved,
  });

  final String animalId;
  final String animalName;
  final ValueChanged<AdoptionRecord> onSaved;

  @override
  State<AdoptionListingForm> createState() => _AdoptionListingFormState();
}

class _AdoptionListingFormState extends State<AdoptionListingForm> {
  final _formKey = GlobalKey<FormState>();
  final _applicantCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _status = 'Pending';
  DateTime _applicationDate = DateTime.now();

  @override
  void dispose() {
    _applicantCtrl.dispose();
    _contactCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final confirmed = await showSensitiveChangeConfirmation(
      context,
      title: 'Confirm Adoption Status Change',
      message: 'Set ${widget.animalName}\'s adoption status to "$_status"?',
      confirmLabel: 'Save Status',
    );
    if (!confirmed) return;

    widget.onSaved(
      AdoptionRecord(
        id: IdGenerator.next('ADP'),
        animalId: widget.animalId,
        animalName: widget.animalName,
        applicantName: _applicantCtrl.text.trim(),
        applicantContact: _contactCtrl.text.trim(),
        applicationDate: _applicationDate,
        status: _status,
        notes: _notesCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        shrinkWrap: true,
        children: [
          Text('Adoption Listing — ${widget.animalName}', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _applicantCtrl,
            decoration: const InputDecoration(labelText: 'Applicant Name (fictional) *'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter the applicant name.' : null,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _contactCtrl,
            decoration: const InputDecoration(labelText: 'Contact Phone/Email (masked in lists)'),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Adoption Status *'),
            items: const ['Pending', 'Approved', 'Completed', 'Rejected']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _status = v ?? 'Pending'),
          ),
          const SizedBox(height: AppSpacing.md),
          _DatePickerField(
            label: 'Application Date *',
            date: _applicationDate,
            onPick: (d) => setState(() => _applicationDate = d),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Review Notes'),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.favorite_outline),
            label: const Text('Save Adoption Record'),
          ),
        ],
      ),
    );
  }
}
