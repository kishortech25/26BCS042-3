/// Audit trail entry retained whenever an authorised correction is made to a [MedicalEvent].
class MedicalEditEntry {
  const MedicalEditEntry({
    required this.editedBy,
    required this.editedAt,
    required this.previousSummary,
    this.previousInstructions = '',
    this.reason = '',
  });

  final String editedBy;
  final DateTime editedAt;
  final String previousSummary;
  final String previousInstructions;
  final String reason;

  Map<String, dynamic> toJson() => {
        'editedBy': editedBy,
        'editedAt': editedAt.toIso8601String(),
        'previousSummary': previousSummary,
        'previousInstructions': previousInstructions,
        'reason': reason,
      };

  factory MedicalEditEntry.fromJson(Map<String, dynamic> json) => MedicalEditEntry(
        editedBy: json['editedBy'] as String,
        editedAt: DateTime.parse(json['editedAt'] as String),
        previousSummary: json['previousSummary'] as String,
        previousInstructions: (json['previousInstructions'] as String?) ?? '',
        reason: (json['reason'] as String?) ?? '',
      );
}

/// Medical or care event linked to an [Animal] via [animalId].
///
/// Only records information supplied by staff or veterinary professionals.
/// Does not generate diagnoses or recommend medication dosages.
class MedicalEvent {
  const MedicalEvent({
    required this.id,
    required this.animalId,
    required this.eventDate,
    required this.type,
    required this.summary,
    required this.recordedBy,
    this.createdAt,
    this.medicationInstructions = '',
    this.nextDueDate,
    this.completed = false,
    this.editHistory = const [],
  });

  final String id;
  final String animalId; // FK -> Animal.id
  final DateTime eventDate;
  final String type; // Veterinary Visit, Vaccination, Treatment, Medication, Checkup, Grooming, Care
  final String summary;
  final String recordedBy;
  final DateTime? createdAt; // When the entry was recorded
  final String medicationInstructions; // Vet-supplied prescribed instructions only
  final DateTime? nextDueDate; // Follow-up date / care reminder
  final bool completed;
  final List<MedicalEditEntry> editHistory;

  MedicalEvent applyCorrection({
    required String newType,
    required String newSummary,
    required String newInstructions,
    required String editedBy,
    DateTime? newNextDueDate,
    String reason = '',
  }) {
    final entry = MedicalEditEntry(
      editedBy: editedBy,
      editedAt: DateTime.now(),
      previousSummary: summary,
      previousInstructions: medicationInstructions,
      reason: reason,
    );
    return MedicalEvent(
      id: id,
      animalId: animalId,
      eventDate: eventDate,
      type: newType,
      summary: newSummary,
      recordedBy: recordedBy,
      createdAt: createdAt,
      medicationInstructions: newInstructions,
      nextDueDate: newNextDueDate ?? nextDueDate,
      completed: completed,
      editHistory: [...editHistory, entry],
    );
  }

  String? validate() {
    if (id.trim().isEmpty) return 'Medical event ID is required.';
    if (animalId.trim().isEmpty) return 'Linked animal ID is required.';
    if (summary.trim().isEmpty) return 'Event summary is required.';
    if (recordedBy.trim().isEmpty) return 'Staff or vet name is required.';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'animalId': animalId,
        'eventDate': eventDate.toIso8601String(),
        'type': type,
        'summary': summary,
        'recordedBy': recordedBy,
        'createdAt': createdAt?.toIso8601String(),
        'medicationInstructions': medicationInstructions,
        'nextDueDate': nextDueDate?.toIso8601String(),
        'completed': completed,
        'editHistory': editHistory.map((e) => e.toJson()).toList(),
      };

  factory MedicalEvent.fromJson(Map<String, dynamic> json) => MedicalEvent(
        id: json['id'] as String,
        animalId: json['animalId'] as String,
        eventDate: DateTime.parse(json['eventDate'] as String),
        type: json['type'] as String,
        summary: json['summary'] as String,
        recordedBy: json['recordedBy'] as String,
        createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
        medicationInstructions: (json['medicationInstructions'] as String?) ?? '',
        nextDueDate: json['nextDueDate'] != null ? DateTime.parse(json['nextDueDate'] as String) : null,
        completed: (json['completed'] as bool?) ?? false,
        editHistory: (json['editHistory'] as List<dynamic>? ?? [])
            .map((e) => MedicalEditEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
