import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/appointment.dart';
import '../models/time_slot.dart';
import '../models/user_account.dart';
import '../screens/home_screen.dart';
import 'hive_support_storage.dart';
import 'hive_user_storage.dart';

class ClinicAppController extends ChangeNotifier {
  ClinicAppController._();
  static final ClinicAppController instance = ClinicAppController._();

  static const String _newsBoxName = 'newsBox';
  static const String _appointmentsBoxName = 'appointmentsBox';

  int _currentIndex = 0;
  UserAccount? _currentUser;
  List<ClinicNewsItem> _newsList = [];
  List<Appointment> _appointments = [];
  List<StaffAccessRequest> _supportRequests = [];
  List<TimeSlot> _availableSlots = [];

  int get currentIndex => _currentIndex;
  UserAccount? get currentUser => _currentUser;
  List<ClinicNewsItem> get newsList => List.unmodifiable(_newsList);
  List<Appointment> get appointments => List.unmodifiable(_appointments);
  List<StaffAccessRequest> get supportRequests =>
      List.unmodifiable(_supportRequests);
  List<TimeSlot> get availableSlots => List.unmodifiable(_availableSlots);

  bool get isLoggedIn => _currentUser != null;

  bool get canPublishNews {
    final user = _currentUser;
    if (user == null) return false;
    return user.role == UserRole.doctor || user.role == UserRole.staff;
  }

  Future<void> initialize() async {
    if (!Hive.isBoxOpen(_newsBoxName)) {
      await Hive.openBox(_newsBoxName);
    }
    if (!Hive.isBoxOpen(_appointmentsBoxName)) {
      await Hive.openBox(_appointmentsBoxName);
    }

    _currentUser = HiveUserStorage.instance.getCurrentUser();
    _loadInitialSlots();
    _loadNewsFromHive();
    _loadAppointmentsFromHive();
    _loadSupportRequests();
    notifyListeners();
  }

  void setTabIndex(int index) {
    if (_currentIndex == index) return;
    _currentIndex = index;
    notifyListeners();
  }

  void _loadInitialSlots() {
    final now = DateTime.now();
    _availableSlots = [
      TimeSlot(
        id: 'slot_1',
        doctorId: 'doc_1',
        doctorName: 'د. أحمد منصور',
        specialty: 'الباطنة والقلب',
        dateTime: DateTime(now.year, now.month, now.day + 1, 11, 0),
      ),
      TimeSlot(
        id: 'slot_2',
        doctorId: 'doc_1',
        doctorName: 'د. أحمد منصور',
        specialty: 'الباطنة والقلب',
        dateTime: DateTime(now.year, now.month, now.day + 1, 13, 30),
      ),
      TimeSlot(
        id: 'slot_3',
        doctorId: 'doc_2',
        doctorName: 'د. سارة حسن',
        specialty: 'التشخيص والمتابعة',
        dateTime: DateTime(now.year, now.month, now.day + 2, 16, 0),
      ),
    ];
  }

  void _loadNewsFromHive() {
    final box = Hive.box(_newsBoxName);
    if (box.isEmpty) {
      _newsList = [
        const ClinicNewsItem(
          title: 'توسعة وحدة المتابعة الذكية للمرضى',
          dateLabel: 'أخبار العيادة',
          summary:
              'إطلاق نظام متابعة دورية للحجوزات والاستفسارات الطبية عبر TabibBot.',
          fullDetails:
              'أطلقت العيادة نظام المتابعة الذكية للمرضى عبر المساعد الطبي TabibBot، مما يتيح للمرضى حجز المواعيد بسهولة، وتلقي إرشادات واضحة قبل الزيارة، ومتابعة استفساراتهم على مدار الساعة دون الحاجة للانتظار.',
          icon: Icons.campaign_rounded,
        ),
        const ClinicNewsItem(
          title: 'استقبال حالات جديدة في عيادة الباطنة والقلب',
          dateLabel: 'تقدم طبي',
          summary:
              'تحديث بروتوكولات الفحص المبكر والمتابعة الدورية للحالات المزمنة.',
          fullDetails:
              'تم تحديث بروتوكولات الفحص المبكر في قسم الباطنة والقلب باستخدام أجهزة قياس ومراقبة حديثة، مع تخصيص مواعيد مرنة للمتابعة الدورية لمرضى الضغط والسكري لضمان استقرار حالتهم الصحية.',
          icon: Icons.favorite_rounded,
        ),
      ];
      return;
    }

    _newsList = box.values.map((raw) {
      return ClinicNewsItem(
        title: (raw['title'] as String?) ?? '',
        dateLabel: (raw['dateLabel'] as String?) ?? 'أخبار العيادة',
        summary: (raw['summary'] as String?) ?? '',
        fullDetails: (raw['fullDetails'] as String?) ?? '',
        icon: IconData(
          (raw['iconCodePoint'] as int?) ?? Icons.campaign_rounded.codePoint,
          fontFamily: 'MaterialIcons',
        ),
        imagePath: raw['imagePath'] as String?,
      );
    }).toList();
  }

  Future<void> publishNews(ClinicNewsItem item) async {
    if (!canPublishNews) {
      throw StateError('نشر الأخبار متاح لأعضاء طاقم العيادة فقط.');
    }
    _newsList = [item, ..._newsList];
    final box = Hive.box(_newsBoxName);
    await box.clear();
    for (var i = 0; i < _newsList.length; i++) {
      final n = _newsList[i];
      await box.put('news_$i', {
        'title': n.title,
        'dateLabel': n.dateLabel,
        'summary': n.summary,
        'fullDetails': n.fullDetails,
        'iconCodePoint': n.icon.codePoint,
        'imagePath': n.imagePath,
      });
    }
    notifyListeners();
  }

  void _loadAppointmentsFromHive() {
    final box = Hive.box(_appointmentsBoxName);
    _appointments = box.values.map((raw) {
      final statusName = (raw['status'] as String?) ?? 'confirmed';
      final status = AppointmentStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => AppointmentStatus.confirmed,
      );
      return Appointment(
        id: (raw['id'] as String?) ?? '',
        slotId: (raw['slotId'] as String?) ?? '',
        doctorName: (raw['doctorName'] as String?) ?? '',
        specialty: (raw['specialty'] as String?) ?? '',
        dateTime: DateTime.parse(raw['dateTime'] as String),
        patientName: (raw['patientName'] as String?) ?? '',
        patientPhone: (raw['patientPhone'] as String?) ?? '',
        status: status,
      );
    }).toList();

    // تعليم المواعيد المحجوزة مسبقاً كغير متاحة في قائمة Slots
    final bookedSlotIds = _appointments
        .where((a) => a.status == AppointmentStatus.confirmed)
        .map((a) => a.slotId)
        .toSet();
    _availableSlots = _availableSlots
        .map(
          (s) => bookedSlotIds.contains(s.id) ? s.copyWith(isBooked: true) : s,
        )
        .toList();
  }

  Future<void> addAppointment(Appointment appointment) async {
    _appointments = [appointment, ..._appointments];
    _availableSlots = _availableSlots
        .map((s) => s.id == appointment.slotId ? s.copyWith(isBooked: true) : s)
        .toList();

    final box = Hive.box(_appointmentsBoxName);
    await box.put(appointment.id, {
      'id': appointment.id,
      'slotId': appointment.slotId,
      'doctorName': appointment.doctorName,
      'specialty': appointment.specialty,
      'dateTime': appointment.dateTime.toIso8601String(),
      'patientName': appointment.patientName,
      'patientPhone': appointment.patientPhone,
      'status': appointment.status.name,
    });
    notifyListeners();
  }

  Future<void> cancelAppointment(String appointmentId) async {
    String? freedSlotId;
    _appointments = _appointments.map((apt) {
      if (apt.id == appointmentId) {
        freedSlotId = apt.slotId;
        return apt.copyWith(status: AppointmentStatus.cancelled);
      }
      return apt;
    }).toList();

    if (freedSlotId != null) {
      _availableSlots = _availableSlots
          .map((s) => s.id == freedSlotId ? s.copyWith(isBooked: false) : s)
          .toList();
    }

    final box = Hive.box(_appointmentsBoxName);
    final raw = box.get(appointmentId);
    if (raw != null) {
      await box.put(appointmentId, {
        ...raw,
        'status': AppointmentStatus.cancelled.name,
      });
    }
    notifyListeners();
  }

  void _loadSupportRequests() {
    if (Hive.isBoxOpen('staffRequestsBox')) {
      _supportRequests = HiveSupportStorage.instance.getAllRequests();
    }
  }

  Future<StaffAccessRequest> submitSupportRequest({
    required String fullName,
    required String email,
    required String phone,
    required UserRole role,
    String? specialty,
    String? licenseNumber,
    String notes = '',
  }) async {
    final req = await HiveSupportStorage.instance.submitRequest(
      fullName: fullName,
      email: email,
      phone: phone,
      role: role,
      specialty: specialty,
      licenseNumber: licenseNumber,
      notes: notes,
    );
    _loadSupportRequests();
    notifyListeners();
    return req;
  }

  Future<String> approveSupportRequest(StaffAccessRequest req) async {
    final message = await HiveSupportStorage.instance
        .approveAndGenerateCredentials(req);
    _loadSupportRequests();
    notifyListeners();
    return message;
  }

  Future<void> rejectSupportRequest(String requestId) async {
    await HiveSupportStorage.instance.rejectRequest(requestId);
    _loadSupportRequests();
    notifyListeners();
  }

  Future<UserAccount?> login({
    required String email,
    required String plainPassword,
  }) async {
    final account = await HiveUserStorage.instance.loginUser(
      email: email,
      plainPassword: plainPassword,
    );
    if (account != null) {
      _currentUser = account;
      notifyListeners();
    }
    return account;
  }

  Future<void> logout() async {
    await HiveUserStorage.instance.logout();
    _currentUser = null;
    notifyListeners();
  }

  String generateTempPassword({int length = 8}) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789@#';
    final rnd = Random.secure();
    return List.generate(
      length,
      (_) => chars[rnd.nextInt(chars.length)],
    ).join();
  }
}
