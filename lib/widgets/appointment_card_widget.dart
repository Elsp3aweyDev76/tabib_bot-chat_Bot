import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/date_formatter.dart';
import '../models/appointment.dart';

class AppointmentCardWidget extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onCancel;

  const AppointmentCardWidget({
    super.key,
    required this.appointment,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final isConfirmed = appointment.status == AppointmentStatus.confirmed;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isConfirmed
              ? ClinicColors.borderLight
              : ClinicColors.dangerBorder,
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
                      ? ClinicColors.softTealBg
                      : ClinicColors.dangerSoftBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isConfirmed ? 'موعد مؤكد' : 'ملغي',
                  style: TextStyle(
                    color: isConfirmed
                        ? ClinicColors.primaryTeal
                        : ClinicColors.dangerRed,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                ClinicDateFormatter.formatSlotDateTime(appointment.dateTime),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: ClinicColors.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${appointment.doctorName} • ${appointment.specialty}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: ClinicColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'المريض: ${appointment.patientName}  |  الهاتف: ${appointment.patientPhone}',
            style: const TextStyle(
              fontSize: 13.5,
              color: ClinicColors.mutedText,
            ),
          ),
          if (isConfirmed && onCancel != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onCancel,
                icon: const Icon(
                  Icons.cancel_outlined,
                  size: 18,
                  color: ClinicColors.dangerRed,
                ),
                label: const Text(
                  'إلغاء الموعد',
                  style: TextStyle(
                    color: ClinicColors.dangerRed,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
