import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/date_formatter.dart';
import '../models/staff_request.dart';
import '../models/user_account.dart';

class SupportRequestCardWidget extends StatelessWidget {
  final StaffAccessRequest request;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const SupportRequestCardWidget({
    super.key,
    required this.request,
    this.onApprove,
    this.onReject,
  });

  String get _roleText =>
      request.role == UserRole.doctor ? 'طبيب' : 'عامل بالعيادة';

  (String label, Color fg, Color bg) get _statusBadge {
    switch (request.status) {
      case SupportRequestStatus.approved:
        return ('مقبول', ClinicColors.primaryTeal, ClinicColors.softTealBg);
      case SupportRequestStatus.rejected:
        return ('مرفوض', ClinicColors.dangerRed, ClinicColors.dangerSoftBg);
      case SupportRequestStatus.pending:
        return ('قيد المراجعة', ClinicColors.darkTeal, const Color(0xFFF1F5F9));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusFg, statusBg) = _statusBadge;
    final isPending = request.status == SupportRequestStatus.pending;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ClinicColors.borderLight),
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
                  color: statusBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusFg,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                ClinicDateFormatter.formatSlotDateTime(request.createdAt),
                style: const TextStyle(
                  fontSize: 12,
                  color: ClinicColors.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${request.fullName} • $_roleText',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: ClinicColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'البريد: ${request.email}  |  الهاتف: ${request.phone}',
            style: const TextStyle(fontSize: 13, color: ClinicColors.mutedText),
          ),
          if (request.specialty != null || request.licenseNumber != null) ...[
            const SizedBox(height: 4),
            Text(
              'التخصص: ${request.specialty ?? '-'}  |  الترخيص: ${request.licenseNumber ?? '-'}',
              style: const TextStyle(
                fontSize: 13,
                color: ClinicColors.mutedText,
              ),
            ),
          ],
          if (request.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'ملاحظات: ${request.notes}',
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: ClinicColors.darkText,
              ),
            ),
          ],
          if (isPending) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ClinicColors.primaryTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                    ),
                    label: const Text(
                      'اعتماد وإنشاء حساب',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: onReject,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ClinicColors.dangerRed,
                    side: const BorderSide(color: ClinicColors.dangerBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text(
                    'رفض',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
