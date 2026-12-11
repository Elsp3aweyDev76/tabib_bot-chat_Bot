import '../core/date_formatter.dart';
import '../models/appointment.dart';
import '../models/time_slot.dart';

enum BookingStep { none, waitingForSlot, waitingForName, waitingForPhone }

class ChatMessageModel {
  final String text;
  final bool isBot;
  final List<TimeSlot>? slotOptions;
  final bool showAppointmentsAction;

  const ChatMessageModel({
    required this.text,
    required this.isBot,
    this.slotOptions,
    this.showAppointmentsAction = false,
  });
}

class ChatBotEngine {
  BookingStep step = BookingStep.none;
  TimeSlot? selectedSlot;
  String? patientName;

  ChatMessageModel welcomeMessage() {
    return const ChatMessageModel(
      text:
          'أهلاً بك في TabibBot 👋\nأنا مساعدك الذكي في العيادة. يمكنني مساعدتك في حجز موعد أو الإجابة عن استفساراتك حول التقنيات والخدمات.',
      isBot: true,
    );
  }

  String inputHint() {
    switch (step) {
      case BookingStep.waitingForName:
        return 'اكتب اسم المريض...';
      case BookingStep.waitingForPhone:
        return 'اكتب رقم الهاتف...';
      case BookingStep.waitingForSlot:
      case BookingStep.none:
        return 'اكتب رسالتك أو استفسارك...';
    }
  }

  ChatMessageModel startBooking(
    List<TimeSlot> allSlots, {
    bool hasAppointmentsAction = false,
  }) {
    final openSlots = allSlots.where((s) => !s.isBooked).toList();
    if (openSlots.isEmpty) {
      return ChatMessageModel(
        text: 'عذراً، لا توجد مواعيد متاحة حالياً.',
        isBot: true,
        showAppointmentsAction: hasAppointmentsAction,
      );
    }

    step = BookingStep.waitingForSlot;
    selectedSlot = null;
    patientName = null;

    return ChatMessageModel(
      text: 'اختر الموعد المناسب لك:',
      isBot: true,
      slotOptions: openSlots,
    );
  }

  List<ChatMessageModel> selectSlot(TimeSlot slot) {
    selectedSlot = slot;
    step = BookingStep.waitingForName;
    final formatted = ClinicDateFormatter.formatSlotDateTime(slot.dateTime);

    return [
      ChatMessageModel(
        text: 'اخترت موعد: ${slot.doctorName} ($formatted)',
        isBot: false,
      ),
      const ChatMessageModel(text: 'ما هو الاسم الكامل للمريض؟', isBot: true),
    ];
  }

  bool _isValidPhone(String input) {
    final cleaned = input.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    return RegExp(r'^\d{8,15}$').hasMatch(cleaned);
  }

  Future<ChatMessageModel> handleUserInput(
    String rawText, {
    required List<TimeSlot> availableSlots,
    required Future<void> Function(Appointment) onSaveAppointment,
    bool hasAppointmentsAction = false,
  }) async {
    if (step == BookingStep.waitingForName) {
      patientName = rawText;
      step = BookingStep.waitingForPhone;
      return ChatMessageModel(
        text: 'شكراً يا $patientName. اكتب رقم الهاتف للتأكيد:',
        isBot: true,
      );
    }

    if (step == BookingStep.waitingForPhone) {
      if (!_isValidPhone(rawText)) {
        return const ChatMessageModel(
          text: 'يرجى إدخال رقم هاتف صحيح (من 8 إلى 15 رقماً) لتأكيد الحجز:',
          isBot: true,
        );
      }
      return _finishBooking(
        phone: rawText,
        onSaveAppointment: onSaveAppointment,
        hasAppointmentsAction: hasAppointmentsAction,
      );
    }

    return _generalReply(rawText, availableSlots, hasAppointmentsAction);
  }

  Future<ChatMessageModel> _finishBooking({
    required String phone,
    required Future<void> Function(Appointment) onSaveAppointment,
    required bool hasAppointmentsAction,
  }) async {
    final slot = selectedSlot;
    final name = patientName ?? 'مريض';
    step = BookingStep.none;

    if (slot == null) {
      return const ChatMessageModel(
        text: 'تعذّر إتمام الحجز، ابدأ من جديد بكتابة "حجز موعد جديد".',
        isBot: true,
      );
    }

    final appointment = Appointment(
      id: 'apt_${DateTime.now().millisecondsSinceEpoch}',
      slotId: slot.id,
      doctorName: slot.doctorName,
      specialty: slot.specialty,
      dateTime: slot.dateTime,
      patientName: name,
      patientPhone: phone,
      status: AppointmentStatus.confirmed,
    );

    await onSaveAppointment(appointment);
    final formatted = ClinicDateFormatter.formatSlotDateTime(slot.dateTime);

    return ChatMessageModel(
      text:
          'تم تأكيد حجزك بنجاح ✅\n• المريض: $name\n• الهاتف: $phone\n• الطبيب: ${slot.doctorName}\n• الموعد: $formatted',
      isBot: true,
      showAppointmentsAction: hasAppointmentsAction,
    );
  }

  ChatMessageModel _generalReply(
    String text,
    List<TimeSlot> availableSlots,
    bool hasAppointmentsAction,
  ) {
    if (text.contains('حجز') || text.contains('موعد')) {
      return startBooking(
        availableSlots,
        hasAppointmentsAction: hasAppointmentsAction,
      );
    }
    if (text.contains('تقنيات') || text.contains('أجهزة')) {
      return const ChatMessageModel(
        text:
            'تضم العيادة أجهزة تشخيص رقمي حديثة وأنظمة متابعة حيوية دقيقة وملفاً إلكترونياً للمواعيد.',
        isBot: true,
      );
    }
    if (text.contains('ساعات') || text.contains('العمل')) {
      return const ChatMessageModel(
        text: 'تعمل العيادة من السبت إلى الخميس من 10:00 ص حتى 9:00 م.',
        isBot: true,
      );
    }
    return const ChatMessageModel(
      text: 'يمكنني مساعدتك في حجز موعد أو الاستفسار عن التقنيات وساعات العمل.',
      isBot: true,
    );
  }
}
