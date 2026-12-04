import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../models/time_slot.dart';

enum _BookingStep { none, waitingForSlot, waitingForName, waitingForPhone }

class _ChatMessage {
  final String text;
  final bool isBot;
  final DateTime timestamp;
  final List<TimeSlot>? slotOptions;

  _ChatMessage({
    required this.text,
    required this.isBot,
    required this.timestamp,
    this.slotOptions,
  });
}

class ChatScreen extends StatefulWidget {
  final ValueChanged<Appointment>? onAppointmentBooked;
  final VoidCallback? onGoToAppointments;

  const ChatScreen({
    super.key,
    this.onAppointmentBooked,
    this.onGoToAppointments,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const primaryTeal = Color(0xFF0D9488);
  static const darkTeal = Color(0xFF0F766E);
  static const softTealBg = Color(0xFFE8F5F3);
  static const darkText = Color(0xFF0F172A);
  static const mutedText = Color(0xFF475569);

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<_ChatMessage> _messages = [];
  _BookingStep _bookingStep = _BookingStep.none;
  TimeSlot? _selectedSlot;
  String? _patientName;

  // مواعيد تجريبية متاحة للحجز
  late List<TimeSlot> _availableSlots;

  final List<String> _quickSuggestions = const [
    'حجز موعد جديد',
    'التقنيات الحديثة',
    'ساعات العمل',
    'حالات التعافي',
  ];

  @override
  void initState() {
    super.initState();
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

    _messages.add(
      _ChatMessage(
        text:
            'أهلاً بك في TabibBot 👋\nأنا مساعدك الذكي في العيادة. يمكنني مساعدتك في حجز موعد أو الإجابة عن استفساراتك حول التقنيات والخدمات الطبية.',
        isBot: true,
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatSlotDate(DateTime dt) {
    final hour12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'م' : 'ص';
    return '${dt.year}/${dt.month}/${dt.day} • $hour12:$minute $period';
  }

  void _addBotMessage(String text, {List<TimeSlot>? slotOptions}) {
    setState(() {
      _messages.add(
        _ChatMessage(
          text: text,
          isBot: true,
          timestamp: DateTime.now(),
          slotOptions: slotOptions,
        ),
      );
    });
    _scrollToBottom();
  }

  void _startBookingFlow() {
    final openSlots = _availableSlots.where((s) => !s.isBooked).toList();
    if (openSlots.isEmpty) {
      _addBotMessage(
        'عذراً، لا توجد مواعيد متاحة حالياً. يمكنك التواصل مع إدارة العيادة أو المحاولة لاحقاً.',
      );
      return;
    }

    setState(() {
      _bookingStep = _BookingStep.waitingForSlot;
      _selectedSlot = null;
      _patientName = null;
    });

    _addBotMessage(
      'ممتاز! اختر الموعد المناسب لك من القائمة التالية:',
      slotOptions: openSlots,
    );
  }

  void _onSelectSlot(TimeSlot slot) {
    setState(() {
      _selectedSlot = slot;
      _bookingStep = _BookingStep.waitingForName;
    });

    _messages.add(
      _ChatMessage(
        text:
            'اخترت موعد: ${slot.doctorName} (${_formatSlotDate(slot.dateTime)})',
        isBot: false,
        timestamp: DateTime.now(),
      ),
    );

    _addBotMessage('حسناً، ما هو الاسم الكامل للمريض لتسجيل الحجز؟');
  }

  void _handleSendMessage([String? presetText]) {
    final rawText = (presetText ?? _messageController.text).trim();
    if (rawText.isEmpty) return;

    if (presetText == null) {
      _messageController.clear();
    }

    setState(() {
      _messages.add(
        _ChatMessage(text: rawText, isBot: false, timestamp: DateTime.now()),
      );
    });
    _scrollToBottom();

    // معالجة خطوات الحجز النشطة
    if (_bookingStep == _BookingStep.waitingForName) {
      _patientName = rawText;
      setState(() => _bookingStep = _BookingStep.waitingForPhone);
      _addBotMessage(
        'شكراً يا $_patientName. الآن اكتب رقم الهاتف للتواصل وتأكيد الموعد:',
      );
      return;
    }

    if (_bookingStep == _BookingStep.waitingForPhone) {
      final slot = _selectedSlot;
      final name = _patientName ?? 'مريض';
      if (slot == null) {
        _bookingStep = _BookingStep.none;
        _addBotMessage(
          'حدثت مشكلة في اختيار الموعد، لنبدأ من جديد بكتابة "حجز موعد جديد".',
        );
        return;
      }

      // تحديث حالة الموعد ليصبح محجوزاً
      setState(() {
        _availableSlots = _availableSlots
            .map((s) => s.id == slot.id ? s.copyWith(isBooked: true) : s)
            .toList();
        _bookingStep = _BookingStep.none;
      });

      final newAppointment = Appointment(
        id: 'apt_${DateTime.now().millisecondsSinceEpoch}',
        slotId: slot.id,
        doctorName: slot.doctorName,
        specialty: slot.specialty,
        dateTime: slot.dateTime,
        patientName: name,
        patientPhone: rawText,
        status: AppointmentStatus.confirmed,
      );

      widget.onAppointmentBooked?.call(newAppointment);

      _addBotMessage(
        'تم تأكيد حجزك بنجاح ✅\n'
        '• المريض: $name\n'
        '• الهاتف: $rawText\n'
        '• الطبيب: ${slot.doctorName} (${slot.specialty})\n'
        '• الموعد: ${_formatSlotDate(slot.dateTime)}\n\n'
        'يمكنك مراجعة تفاصيل حجزك من تبويب "مواعيدي".',
      );
      return;
    }

    // ردود عامة بناءً على الكلمات المفتاحية
    if (rawText.contains('حجز') || rawText.contains('موعد')) {
      _startBookingFlow();
    } else if (rawText.contains('تقنيات') ||
        rawText.contains('أجهزة') ||
        rawText.contains('سونار')) {
      _addBotMessage(
        'تضم العيادة أجهزة سونار وتشخيص رقمي حديثة، وأنظمة تخطيط ومراقبة حيوية دقيقة، مع ملف إلكتروني منظم لمتابعة كل زيارة.',
      );
    } else if (rawText.contains('ساعات') ||
        rawText.contains('مواعيد العمل') ||
        rawText.contains('العمل')) {
      _addBotMessage(
        'تستقبل العيادة المراجعين يومياً من السبت إلى الخميس من 10:00 ص حتى 9:00 م، ويمكنك بدء حجز موعد عبر اختيار "حجز موعد جديد".',
      );
    } else if (rawText.contains('تعافي') || rawText.contains('حالات')) {
      _addBotMessage(
        'تتابع العيادة حالات مزمنة وحالات باطنة وقلب وخططاً علاجية متكاملة حققت تحسناً واضحاً واستقراراً صحياً للمرضى.',
      );
    } else {
      _addBotMessage(
        'يمكنني مساعدتك في حجز موعد أو تزويدك بمعلومات عن التقنيات الحديثة وساعات العمل. جرّب الضغط على "حجز موعد جديد".',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: softTealBg,
                child: Icon(
                  Icons.smart_toy_rounded,
                  color: primaryTeal,
                  size: 20,
                ),
              ),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المساعد الذكي TabibBot',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: darkText,
                    ),
                  ),
                  Text(
                    'متاح للمساعدة وحجز المواعيد',
                    style: TextStyle(fontSize: 12, color: primaryTeal),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'بدء حجز جديد',
              onPressed: _startBookingFlow,
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                color: primaryTeal,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // قائمة الرسائل
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return _buildMessageBubble(msg);
                },
              ),
            ),

            // أزرار الاقتراحات السريعة
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _quickSuggestions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final suggestion = _quickSuggestions[index];
                  return ActionChip(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    label: Text(
                      suggestion,
                      style: const TextStyle(
                        color: darkText,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => _handleSendMessage(suggestion),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),

            // شريط إدخال الرسالة
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _handleSendMessage(),
                      decoration: InputDecoration(
                        hintText: _bookingStep == _BookingStep.waitingForName
                            ? 'اكتب اسم المريض...'
                            : _bookingStep == _BookingStep.waitingForPhone
                            ? 'اكتب رقم الهاتف...'
                            : 'اكتب رسالتك أو استفسارك...',
                        hintStyle: const TextStyle(
                          fontSize: 13.5,
                          color: mutedText,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: primaryTeal,
                    child: IconButton(
                      onPressed: () => _handleSendMessage(),
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(_ChatMessage msg) {
    final isBot = msg.isBot;
    return Align(
      alignment: isBot ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isBot ? Colors.white : darkTeal,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isBot ? 18 : 4),
            bottomRight: Radius.circular(isBot ? 4 : 18),
          ),
          border: isBot ? Border.all(color: const Color(0xFFE2E8F0)) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              msg.text,
              style: TextStyle(
                color: isBot ? darkText : Colors.white,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            if (msg.slotOptions != null && msg.slotOptions!.isNotEmpty) ...[
              const SizedBox(height: 10),
              ...msg.slotOptions!.map(
                (slot) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: softTealBg,
                      side: const BorderSide(color: primaryTeal),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () => _onSelectSlot(slot),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${slot.doctorName} • ${slot.specialty}',
                          style: const TextStyle(
                            color: darkText,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatSlotDate(slot.dateTime),
                          style: const TextStyle(
                            color: primaryTeal,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
