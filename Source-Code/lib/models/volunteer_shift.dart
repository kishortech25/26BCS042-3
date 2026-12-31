/// Shift linked to a [Volunteer] via [volunteerId].
class VolunteerShift {
  const VolunteerShift({
    required this.id,
    required this.volunteerId,
    required this.volunteerName,
    required this.date,
    required this.timeSlot,
    required this.taskArea,
    this.completed = false,
  });

  final String id;
  final String volunteerId; // FK -> Volunteer.id
  final String volunteerName;
  final DateTime date;
  final String timeSlot; // e.g., 09:00 - 12:00
  final String taskArea; // Kennel Care, Feeding, Front Desk, Dog Walking
  final bool completed;

  String? validate() {
    if (id.trim().isEmpty) return 'Shift ID is required.';
    if (volunteerId.trim().isEmpty) return 'Linked volunteer ID is required.';
    if (timeSlot.trim().isEmpty) return 'Time slot is required.';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'volunteerId': volunteerId,
        'volunteerName': volunteerName,
        'date': date.toIso8601String(),
        'timeSlot': timeSlot,
        'taskArea': taskArea,
        'completed': completed,
      };

  factory VolunteerShift.fromJson(Map<String, dynamic> json) => VolunteerShift(
        id: json['id'] as String,
        volunteerId: json['volunteerId'] as String,
        volunteerName: json['volunteerName'] as String,
        date: DateTime.parse(json['date'] as String),
        timeSlot: json['timeSlot'] as String,
        taskArea: json['taskArea'] as String,
        completed: (json['completed'] as bool?) ?? false,
      );
}
