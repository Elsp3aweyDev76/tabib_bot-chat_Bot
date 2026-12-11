import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/date_formatter.dart';
import '../models/time_slot.dart';
import '../services/chat_bot_engine.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessageModel message;
  final ValueChanged<TimeSlot> onSelectSlot;
  final VoidCallback? onGoToAppointments;

  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.onSelectSlot,
    this.onGoToAppointments,
  });

  @override
  Widget build(BuildContext context) {
    final isBot = message.isBot;
    return Align(
      alignment: isBot ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isBot ? Colors.white : ClinicColors.darkTeal,
          borderRadius: BorderRadius.circular(16),
          border: isBot ? Border.all(color: ClinicColors.borderLight) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: isBot ? ClinicColors.darkText : Colors.white,
                height: 1.5,
              ),
            ),
            if (message.slotOptions != null)
              ...message.slotOptions!.map(
                (slot) => Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton(
                    onPressed: () => onSelectSlot(slot),
                    child: Text(
                      '${slot.doctorName} • ${ClinicDateFormatter.formatSlotDateTime(slot.dateTime)}',
                    ),
                  ),
                ),
              ),
            if (message.showAppointmentsAction && onGoToAppointments != null)
              TextButton.icon(
                onPressed: onGoToAppointments,
                icon: const Icon(Icons.calendar_month_rounded, size: 18),
                label: const Text('عرض مواعيدي'),
              ),
          ],
        ),
      ),
    );
  }
}
