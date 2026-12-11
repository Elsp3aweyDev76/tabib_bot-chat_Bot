import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/clinic_app_controller.dart';
import '../models/appointment.dart';
import '../models/time_slot.dart';
import '../services/chat_bot_engine.dart';
import '../widgets/chat_composer_bar.dart';
import '../widgets/chat_message_bubble.dart';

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
  static const _suggestions = [
    'حجز موعد جديد',
    'التقنيات الحديثة',
    'ساعات العمل',
  ];

  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _engine = ChatBotEngine();
  final List<ChatMessageModel> _messages = [];

  @override
  void initState() {
    super.initState();
    _messages.add(_engine.welcomeMessage());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _appendMessages(List<ChatMessageModel> items) {
    setState(() => _messages.addAll(items));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onStartBooking() {
    final reply = _engine.startBooking(
      ClinicAppController.instance.availableSlots,
      hasAppointmentsAction: widget.onGoToAppointments != null,
    );
    _appendMessages([reply]);
  }

  void _onSelectSlot(TimeSlot slot) =>
      _appendMessages(_engine.selectSlot(slot));

  Future<void> _onSend([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    if (preset == null) _controller.clear();

    _appendMessages([ChatMessageModel(text: text, isBot: false)]);

    final reply = await _engine.handleUserInput(
      text,
      availableSlots: ClinicAppController.instance.availableSlots,
      hasAppointmentsAction: widget.onGoToAppointments != null,
      onSaveAppointment: (apt) async {
        if (widget.onAppointmentBooked != null) {
          widget.onAppointmentBooked!(apt);
        } else {
          await ClinicAppController.instance.addAppointment(apt);
        }
      },
    );

    if (!mounted) return;
    _appendMessages([reply]);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ClinicColors.scaffoldBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'المساعد الذكي TabibBot',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: ClinicColors.darkText,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'حجز موعد',
              onPressed: _onStartBooking,
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                color: ClinicColors.primaryTeal,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (_, i) => ChatMessageBubble(
                  message: _messages[i],
                  onSelectSlot: _onSelectSlot,
                  onGoToAppointments: widget.onGoToAppointments,
                ),
              ),
            ),
            ChatComposerBar(
              controller: _controller,
              hintText: _engine.inputHint(),
              suggestions: _suggestions,
              onSendText: (s) => _onSend(s),
              onSubmitInput: () => _onSend(),
            ),
          ],
        ),
      ),
    );
  }
}
