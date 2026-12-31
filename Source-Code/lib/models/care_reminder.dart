/// Urgency state for a [CareReminder].
enum CareReminderStatus { overdue, upcoming, completed }

/// Local care reminder for veterinary appointments, prescribed care tasks, and follow-up dates.
///
/// A reminder is a scheduling aid only and must NOT be treated as proof that
/// medication or care was actually given.
class CareReminder {
  const CareReminder({
    required this.id,
    required this.animalId,
    required this.animalName,
    required this.title,
    required this.category,
    required this.dueDate,
    this.medicalEventId,
    this.completed = false,
    this.completedBy,
    this.completedAt,
    this.notes = '',
  });

  final String id;
  final String animalId; // FK -> Animal.id
  final String animalName;
  final String title;
  final String category; // Veterinary Appointment, Prescribed Care Task, Follow-up Date
  final DateTime dueDate;
  final String? medicalEventId; // Optional FK -> MedicalEvent.id
  final bool completed;
  final String? completedBy;
  final DateTime? completedAt;
  final String notes;

  CareReminderStatus statusAt(DateTime now) {
    if (completed) return CareReminderStatus.completed;
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    if (due.isBefore(today)) return CareReminderStatus.overdue;
    return CareReminderStatus.upcoming;
  }

  CareReminder reschedule(DateTime newDueDate) => CareReminder(
        id: id,
        animalId: animalId,
        animalName: animalName,
        title: title,
        category: category,
        dueDate: newDueDate,
        medicalEventId: medicalEventId,
        completed: completed,
        completedBy: completedBy,
        completedAt: completedAt,
        notes: notes,
      );

  CareReminder markCompleted({required String staffName}) => CareReminder(
        id: id,
        animalId: animalId,
        animalName: animalName,
        title: title,
        category: category,
        dueDate: dueDate,
        medicalEventId: medicalEventId,
        completed: true,
        completedBy: staffName,
        completedAt: DateTime.now(),
        notes: notes,
      );

  String? validate() {
    if (id.trim().isEmpty) return 'Reminder ID is required.';
    if (animalId.trim().isEmpty) return 'Linked animal ID is required.';
    if (title.trim().isEmpty) return 'Reminder title is required.';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'animalId': animalId,
        'animalName': animalName,
        'title': title,
        'category': category,
        'dueDate': dueDate.toIso8601String(),
        'medicalEventId': medicalEventId,
        'completed': completed,
        'completedBy': completedBy,
        'completedAt': completedAt?.toIso8601String(),
        'notes': notes,
      };

  factory CareReminder.fromJson(Map<String, dynamic> json) => CareReminder(
        id: json['id'] as String,
        animalId: json['animalId'] as String,
        animalName: json['animalName'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        dueDate: DateTime.parse(json['dueDate'] as String),
        medicalEventId: json['medicalEventId'] as String?,
        completed: (json['completed'] as bool?) ?? false,
        completedBy: json['completedBy'] as String?,
        completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt'] as String) : null,
        notes: (json['notes'] as String?) ?? '',
      );
}
