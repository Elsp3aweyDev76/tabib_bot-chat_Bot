import 'dart:math';
import 'package:hive/hive.dart';
import 'hive_user_storage.dart';
import '../models/user_account.dart';

enum SupportRequestStatus { pending, approved, rejected }

class StaffAccessRequest {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role; // doctor or staff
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

class HiveSupportStorage {
  HiveSupportStorage._();
  static final HiveSupportStorage instance = HiveSupportStorage._();

  static const String _boxName = 'staffRequestsBox';

  Box get _box {
    if (!Hive.isBoxOpen(_boxName)) {
      throw StateError('الصندوق $_boxName غير مفتوح؛ افتحه في main().');
    }
    return Hive.box(_boxName);
  }

  Future<StaffAccessRequest> submitRequest({
    required String fullName,
    required String email,
    required String phone,
    required UserRole role,
    String? specialty,
    String? licenseNumber,
    String notes = '',
  }) async {
    final id = 'req_${DateTime.now().millisecondsSinceEpoch}';
    final request = StaffAccessRequest(
      id: id,
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      role: role,
      specialty: specialty,
      licenseNumber: licenseNumber,
      notes: notes.trim(),
      status: SupportRequestStatus.pending,
      createdAt: DateTime.now(),
    );

    await _box.put(id, request.toMap());
    return request;
  }

  List<StaffAccessRequest> getAllRequests() {
    final list = _box.values
        .map((raw) => StaffAccessRequest.fromMap(raw))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  String _generateTempPassword({int length = 8}) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789@#';
    final rnd = Random.secure();
    return List.generate(
      length,
      (_) => chars[rnd.nextInt(chars.length)],
    ).join();
  }

  /// اعتماد الطلب وإنشاء الحساب وكلمة المرور وإرجاع نص الرسالة الجاهزة للإرسال
  Future<String> approveAndGenerateCredentials(StaffAccessRequest req) async {
    final generatedPassword = _generateTempPassword();

    if (!HiveUserStorage.instance.isEmailExists(req.email)) {
      await HiveUserStorage.instance.registerUser(
        fullName: req.fullName,
        email: req.email,
        phone: req.phone,
        plainPassword: generatedPassword,
        role: req.role,
        specialty: req.specialty,
        licenseNumber: req.licenseNumber,
      );
    }

    final updated = req.copyWith(status: SupportRequestStatus.approved);
    await _box.put(req.id, updated.toMap());

    final roleName = req.role == UserRole.doctor ? 'طبيب' : 'عامل بالعيادة';
    return 'تمت الموافقة على طلب انضمامك لعيادة TabibBot ($roleName).\n'
        'بيانات الدخول الخاصة بك:\n'
        '• الحساب (البريد الإلكتروني): ${req.email}\n'
        '• كلمة المرور: $generatedPassword\n\n'
        'يرجى تسجيل الدخول باستخدام هذه البيانات.';
  }

  Future<void> rejectRequest(String id) async {
    final raw = _box.get(id);
    if (raw == null) return;
    final req = StaffAccessRequest.fromMap(raw);
    await _box.put(
      id,
      req.copyWith(status: SupportRequestStatus.rejected).toMap(),
    );
  }
}
