import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class EmptyAppointmentsWidget extends StatelessWidget {
  final VoidCallback? onGoToChat;

  const EmptyAppointmentsWidget({super.key, this.onGoToChat});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: ClinicColors.softTealBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_month_rounded,
                size: 36,
                color: ClinicColors.primaryTeal,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'لا توجد مواعيد محجوزة حالياً',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ClinicColors.darkText,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'يمكنك حجز موعد جديد بسهولة عبر التحدث مع المساعد الذكي TabibBot.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: ClinicColors.mutedText,
                height: 1.5,
              ),
            ),
            if (onGoToChat != null) ...[
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: onGoToChat,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ClinicColors.primaryTeal,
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
