import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';
import '../models/user_account.dart';

class HiveUserStorage {
  HiveUserStorage._();
  static final HiveUserStorage instance = HiveUserStorage._();

  static const String _boxName = 'usersBox';
  static const String _currentUserKey = 'current_logged_in_user';

  Box get _box {
    if (!Hive.isBoxOpen(_boxName)) {
      throw StateError('الصندوق $_boxName غير مفتوح؛ تأكد من فتحه في main().');
    }
    return Hive.box(_boxName);
  }

  String generateSalt({int byteLength = 16}) {
    final random = Random.secure();
    final bytes = List<int>.generate(byteLength, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }

  String hashPassword(String rawPassword, {required String salt}) {
    return sha256.convert(utf8.encode('$salt:$rawPassword')).toString();
  }

  bool isEmailExists(String email) {
    final normalized = email.trim().toLowerCase();
    return _box.values.any((item) => item['email'] == normalized);
  }

  Future<void> ensureDefaultSupportAccount({
    String email = 'support@tabibbot.com',
    String? plainPassword,
    String fullName = 'الدعم الفني للعيادة',
    String phone = '01000000000',
  }) async {
    if (isEmailExists(email)) return;

    final resolvedPassword =
        plainPassword ?? const String.fromEnvironment('SUPPORT_PASSWORD');
    if (resolvedPassword.trim().isEmpty) return;

    await registerUser(
      fullName: fullName,
      email: email,
      phone: phone,
      plainPassword: resolvedPassword,
      role: UserRole.support,
      setAsCurrentUser: false,
    );
  }

  Future<UserAccount> registerUser({
    required String fullName,
    required String email,
    required String phone,
    required String plainPassword,
    required UserRole role,
    String? specialty,
    String? licenseNumber,
    bool setAsCurrentUser = true,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (isEmailExists(normalizedEmail)) {
      throw Exception('هذا البريد الإلكتروني مسجل مسبقاً');
    }

    final salt = generateSalt();
    final id = 'usr_${DateTime.now().millisecondsSinceEpoch}';
    final account = UserAccount(
      id: id,
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      passwordHash: hashPassword(plainPassword, salt: salt),
      passwordSalt: salt,
      role: role,
      specialty: specialty,
      licenseNumber: licenseNumber,
      createdAt: DateTime.now(),
    );

    await _box.put(id, account.toMap());
    if (setAsCurrentUser) {
      await _box.put(_currentUserKey, account.toMap());
    }
    return account;
  }

  Future<UserAccount?> loginUser({
    required String email,
    required String plainPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    for (final entry in _box.toMap().entries) {
      if (entry.key == _currentUserKey) continue;
      final account = UserAccount.fromMap(entry.value);
      if (account.email != normalizedEmail) continue;

      final candidateHash = hashPassword(
        plainPassword,
        salt: account.passwordSalt,
      );
      if (account.passwordHash == candidateHash) {
        await _box.put(_currentUserKey, account.toMap());
        return account;
      }
    }
    return null;
  }

  UserAccount? getCurrentUser() {
    final raw = _box.get(_currentUserKey);
    if (raw == null) return null;
    return UserAccount.fromMap(raw);
  }

  Future<void> logout() async {
    await _box.delete(_currentUserKey);
  }

  List<UserAccount> getAllUsers() {
    final list = <UserAccount>[];
    for (final entry in _box.toMap().entries) {
      if (entry.key == _currentUserKey) continue;
      list.add(UserAccount.fromMap(entry.value));
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> deleteUser(String id) async {
    await _box.delete(id);
  }
}