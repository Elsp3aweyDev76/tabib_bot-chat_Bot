// lib/models/appointment.dart
enum AppointmentStatus { confirmed, cancelled }

class Appointment {
  final String id;
  final String slotId;
  final String doctorName;
  final String specialty;
  final DateTime dateTime;
  final String patientName;
  final String patientPhone;
  final AppointmentStatus status;

  const Appointment({
    required this.id,
    required this.slotId,
    required this.doctorName,
    required this.specialty,
    required this.dateTime,
    required this.patientName,
    required this.patientPhone,
    this.status = AppointmentStatus.confirmed,
  });

  Appointment copyWith({AppointmentStatus? status}) {
    return Appointment(
      id: id,
      slotId: slotId,
      doctorName: doctorName,
      specialty: specialty,
      dateTime: dateTime,
      patientName: patientName,
      patientPhone: patientPhone,
      status: status ?? this.status,
    );
  }
}
