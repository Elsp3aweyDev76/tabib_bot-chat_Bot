import 'dart:math';
import 'package:hive/hive.dart';
import '../models/staff_request.dart';
import '../models/user_account.dart';
import 'hive_user_storage.dart';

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
        setAsCurrentUser: false,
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

  Future<void> rejectRequest(String requestId) async {
    final raw = _box.get(requestId);
    if (raw == null) return;
    final req = StaffAccessRequest.fromMap(raw);
    await _box.put(
      requestId,
      req.copyWith(status: SupportRequestStatus.rejected).toMap(),
    );
  }
}
