enum UserRole { patient, doctor, staff, support }
class UserAccount {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String passwordHash;
  final String passwordSalt;
  final UserRole role;
  final String? specialty;
  final String? licenseNumber;
  final DateTime createdAt;

  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.passwordHash,
    required this.passwordSalt,
    required this.role,
    this.specialty,
    this.licenseNumber,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      'passwordHash': passwordHash,
      'passwordSalt': passwordSalt,
      'role': role.name,
      'specialty': specialty,
      'licenseNumber': licenseNumber,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserAccount.fromMap(Map<dynamic, dynamic> map) {
    return UserAccount(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      passwordHash: map['passwordHash'] as String,
      passwordSalt: (map['passwordSalt'] as String?) ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == map['role'],
        orElse: () => UserRole.patient,
      ),
      specialty: map['specialty'] as String?,
      licenseNumber: map['licenseNumber'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
