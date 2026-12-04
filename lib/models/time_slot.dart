// lib/models/time_slot.dart
class TimeSlot {
  final String id;
  final String doctorId;
  final String doctorName;
  final String specialty;
  final DateTime dateTime;
  final bool isBooked;

  const TimeSlot({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.dateTime,
    this.isBooked = false,
  });

  TimeSlot copyWith({bool? isBooked}) {
    return TimeSlot(
      id: id,
      doctorId: doctorId,
      doctorName: doctorName,
      specialty: specialty,
      dateTime: dateTime,
      isBooked: isBooked ?? this.isBooked,
    );
  }
}
