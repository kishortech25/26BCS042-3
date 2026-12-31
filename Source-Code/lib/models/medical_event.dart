/// Medical or care event linked to an [Animal] via [animalId].
class MedicalEvent {
  const MedicalEvent({
    required this.id,
    required this.animalId,
    required this.eventDate,
    required this.type,
    required this.summary,
    required this.recordedBy,
    this.nextDueDate,
    this.completed = false,
  });

  final String id;
  final String animalId; // FK -> Animal.id
  final DateTime eventDate;
  final String type; // Vaccination, Checkup, Medication, Grooming, Care
  final String summary;
  final String recordedBy;
  final DateTime? nextDueDate; // Used for care reminders
  final bool completed;

  String? validate() {
    if (id.trim().isEmpty) return 'Medical event ID is required.';
    if (animalId.trim().isEmpty) return 'Linked animal ID is required.';
    if (summary.trim().isEmpty) return 'Event summary is required.';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'animalId': animalId,
        'eventDate': eventDate.toIso8601String(),
        'type': type,
        'summary': summary,
        'recordedBy': recordedBy,
        'nextDueDate': nextDueDate?.toIso8601String(),
        'completed': completed,
      };

  factory MedicalEvent.fromJson(Map<String, dynamic> json) => MedicalEvent(
        id: json['id'] as String,
        animalId: json['animalId'] as String,
        eventDate: DateTime.parse(json['eventDate'] as String),
        type: json['type'] as String,
        summary: json['summary'] as String,
        recordedBy: json['recordedBy'] as String,
        nextDueDate: json['nextDueDate'] != null ? DateTime.parse(json['nextDueDate'] as String) : null,
        completed: (json['completed'] as bool?) ?? false,
      );
}
