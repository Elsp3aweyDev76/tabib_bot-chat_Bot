import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/appointment.dart';

class MyAppointmentsScreen extends StatelessWidget {
  final ValueListenable<List<Appointment>>? appointmentsListenable;
  final ValueChanged<String>? onCancelAppointment;
  final VoidCallback? onGoToChat;

  const MyAppointmentsScreen({
    super.key,
    this.appointmentsListenable,
    this.onCancelAppointment,
    this.onGoToChat,
  });

  static const primaryTeal = Color(0xFF0D9488);
  static const softTealBg = Color(0xFFE8F5F3);
  static const darkText = Color(0xFF0F172A);
  static const mutedText = Color(0xFF475569);

  String _formatDateTime(DateTime dt) {
    final hour12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'م' : 'ص';
    return '${dt.year}/${dt.month}/${dt.day} • $hour12:$minute $period';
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
          title: const Text(
            'مواعيدي',
            style: TextStyle(fontWeight: FontWeight.bold, color: darkText),
          ),
        ),
        body: appointmentsListenable == null
            ? _buildEmptyState(context)
            : ValueListenableBuilder<List<Appointment>>(
                valueListenable: appointmentsListenable!,
                builder: (context, appointments, _) {
                  if (appointments.isEmpty) {
                    return _buildEmptyState(context);
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: appointments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final apt = appointments[index];
                      final isConfirmed =
                          apt.status == AppointmentStatus.confirmed;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isConfirmed
                                ? const Color(0xFFE2E8F0)
                                : const Color(0xFFFECACA),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isConfirmed
                                        ? softTealBg
                                        : const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    isConfirmed ? 'موعد مؤكد' : 'ملغي',
                                    style: TextStyle(
                                      color: isConfirmed
                                          ? primaryTeal
                                          : const Color(0xFFDC2626),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  _formatDateTime(apt.dateTime),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: mutedText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${apt.doctorName} • ${apt.specialty}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: darkText,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'المريض: ${apt.patientName}  |  الهاتف: ${apt.patientPhone}',
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: mutedText,
                              ),
                            ),
                            if (isConfirmed && onCancelAppointment != null) ...[
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () => onCancelAppointment!(apt.id),
                                  icon: const Icon(
                                    Icons.cancel_outlined,
                                    size: 18,
                                    color: Color(0xFFDC2626),
                                  ),
                                  label: const Text(
                                    'إلغاء الموعد',
                                    style: TextStyle(
                                      color: Color(0xFFDC2626),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: softTealBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_month_rounded,
                size: 36,
                color: primaryTeal,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'لا توجد مواعيد محجوزة حالياً',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'يمكنك حجز موعد جديد بسهولة عبر التحدث مع المساعد الذكي TabibBot.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: mutedText, height: 1.5),
            ),
            if (onGoToChat != null) ...[
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: onGoToChat,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryTeal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
                icon: const Icon(Icons.smart_toy_rounded),
                label: const Text(
                  'احجز عبر TabibBot',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
