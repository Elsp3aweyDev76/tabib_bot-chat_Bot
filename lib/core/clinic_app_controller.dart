import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/appointment.dart';
import '../models/clinic_content.dart';
import '../models/staff_request.dart';
import '../models/time_slot.dart';
import '../models/user_account.dart';
import 'clinic_seed_data.dart';
import 'hive_support_storage.dart';
import 'hive_user_storage.dart';

class ClinicAppController extends ChangeNotifier {
  ClinicAppController._();
  static final ClinicAppController instance = ClinicAppController._();

  static const _newsBoxName = 'newsBox';
  static const _appointmentsBoxName = 'appointmentsBox';
  static const _requestsBoxName = 'staffRequestsBox';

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

  bool get canPublishNews =>
      _currentUser?.role == UserRole.doctor ||
      _currentUser?.role == UserRole.staff ||
      _currentUser?.role == UserRole.support;

  bool get canManageStaffRequests => _currentUser?.role == UserRole.support;

  Future<void> initialize() async {
    for (final boxName in [_newsBoxName, _appointmentsBoxName]) {
      if (!Hive.isBoxOpen(boxName)) {
        await Hive.openBox(boxName);
      }
    }
    await HiveUserStorage.instance.ensureDefaultSupportAccount();
    _currentUser = HiveUserStorage.instance.getCurrentUser();
    _availableSlots = ClinicSeedData.initialSlots();
    _loadNews();
    _loadAppointments();
    _loadSupportRequests();
    notifyListeners();
  }

  void setTabIndex(int index) {
    if (_currentIndex == index) return;
    _currentIndex = index;
    notifyListeners();
  }

  void _loadNews() {
    final box = Hive.box(_newsBoxName);
    if (box.isEmpty) {
      _newsList = List.of(ClinicSeedData.defaultNews);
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

  void _loadAppointments() {
    final box = Hive.box(_appointmentsBoxName);
    _appointments = box.values.map((raw) {
      final status = AppointmentStatus.values.firstWhere(
        (s) => s.name == ((raw['status'] as String?) ?? 'confirmed'),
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
    _syncBookedSlots();
  }

  void _syncBookedSlots() {
    final bookedIds = _appointments
        .where((a) => a.status == AppointmentStatus.confirmed)
        .map((a) => a.slotId)
        .toSet();
    _availableSlots = _availableSlots
        .map((s) => s.copyWith(isBooked: bookedIds.contains(s.id)))
        .toList();
  }

  Future<void> addAppointment(Appointment appointment) async {
    _appointments = [appointment, ..._appointments];
    _syncBookedSlots();
    await Hive.box(_appointmentsBoxName).put(appointment.id, {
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
    _appointments = _appointments
        .map(
          (apt) => apt.id == appointmentId
              ? apt.copyWith(status: AppointmentStatus.cancelled)
              : apt,
        )
        .toList();
    _syncBookedSlots();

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
    if (Hive.isBoxOpen(_requestsBoxName)) {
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
}
