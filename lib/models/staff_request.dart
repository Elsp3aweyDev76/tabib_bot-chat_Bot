import 'user_account.dart';

enum StaffRole { doctor, staff }

enum SupportRequestStatus { pending, approved, rejected }

class StaffAccessRequest {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final String? specialty;
  final String? licenseNumber;
  final String notes;
  final SupportRequestStatus status;
  final DateTime createdAt;

  const StaffAccessRequest({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.specialty,
    this.licenseNumber,
    required this.notes,
    this.status = SupportRequestStatus.pending,
    required this.createdAt,
  });

  StaffAccessRequest copyWith({SupportRequestStatus? status}) {
    return StaffAccessRequest(
      id: id,
      fullName: fullName,
      email: email,
      phone: phone,
      role: role,
      specialty: specialty,
      licenseNumber: licenseNumber,
      notes: notes,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email.trim().toLowerCase(),
      'phone': phone,
      'role': role.name,
      'specialty': specialty,
      'licenseNumber': licenseNumber,
      'notes': notes,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StaffAccessRequest.fromMap(Map<dynamic, dynamic> map) {
    return StaffAccessRequest(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      role: UserRole.values.firstWhere(
        (r) => r.name == map['role'],
        orElse: () => UserRole.staff,
      ),
      specialty: map['specialty'] as String?,
      licenseNumber: map['licenseNumber'] as String?,
      notes: (map['notes'] as String?) ?? '',
      status: SupportRequestStatus.values.firstWhere(
        (s) => s.name == map['status'],
        orElse: () => SupportRequestStatus.pending,
      ),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
