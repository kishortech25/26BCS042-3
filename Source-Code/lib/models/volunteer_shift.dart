/// Shift linked to a [Volunteer] via [volunteerId].
class VolunteerShift {
  const VolunteerShift({
    required this.id,
    required this.volunteerId,
    required this.volunteerName,
    required this.date,
    required this.timeSlot,
    required this.taskArea,
    this.maxCapacity = 2,
    this.substituteFor,
    this.attendanceStatus = 'Scheduled',
    this.completed = false,
  });

  final String id;
  final String volunteerId; // FK -> Volunteer.id
  final String volunteerName;
  final DateTime date;
  final String timeSlot; // e.g., 09:00 - 12:00
  final String taskArea; // Kennel Care, Feeding, Front Desk, Dog Walking
  final int maxCapacity;
  final String? substituteFor;
  final String attendanceStatus; // Scheduled, Attended, Absent, Substituted
  final bool completed;

  bool sameDayAndSlot(DateTime otherDate, String otherSlot) =>
      date.year == otherDate.year &&
      date.month == otherDate.month &&
      date.day == otherDate.day &&
      timeSlot == otherSlot;

  VolunteerShift withSubstitute({
    required String newVolunteerId,
    required String newVolunteerName,
  }) =>
      VolunteerShift(
        id: id,
        volunteerId: newVolunteerId,
        volunteerName: newVolunteerName,
        date: date,
        timeSlot: timeSlot,
        taskArea: taskArea,
        maxCapacity: maxCapacity,
        substituteFor: volunteerName,
        attendanceStatus: 'Substituted',
        completed: false,
      );

  VolunteerShift withAttendance(String status) => VolunteerShift(
        id: id,
        volunteerId: volunteerId,
        volunteerName: volunteerName,
        date: date,
        timeSlot: timeSlot,
        taskArea: taskArea,
        maxCapacity: maxCapacity,
        substituteFor: substituteFor,
        attendanceStatus: status,
        completed: status == 'Attended',
      );

  String? validate() {
    if (id.trim().isEmpty) return 'Shift ID is required.';
    if (volunteerId.trim().isEmpty) return 'Linked volunteer ID is required.';
    if (timeSlot.trim().isEmpty) return 'Time slot is required.';
    if (maxCapacity < 1) return 'Capacity must be at least 1.';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'volunteerId': volunteerId,
        'volunteerName': volunteerName,
        'date': date.toIso8601String(),
        'timeSlot': timeSlot,
        'taskArea': taskArea,
        'maxCapacity': maxCapacity,
        'substituteFor': substituteFor,
        'attendanceStatus': attendanceStatus,
        'completed': completed,
      };

  factory VolunteerShift.fromJson(Map<String, dynamic> json) => VolunteerShift(
        id: json['id'] as String,
        volunteerId: json['volunteerId'] as String,
        volunteerName: json['volunteerName'] as String,
        date: DateTime.parse(json['date'] as String),
        timeSlot: json['timeSlot'] as String,
        taskArea: json['taskArea'] as String,
        maxCapacity: (json['maxCapacity'] as int?) ?? 2,
        substituteFor: json['substituteFor'] as String?,
        attendanceStatus: (json['attendanceStatus'] as String?) ?? 'Scheduled',
        completed: (json['completed'] as bool?) ?? false,
      );
}
