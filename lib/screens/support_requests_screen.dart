import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_theme.dart';
import '../core/clinic_app_controller.dart';
import '../models/staff_request.dart';
import '../widgets/support_request_card_widget.dart';

class SupportRequestsScreen extends StatelessWidget {
  const SupportRequestsScreen({super.key});

  Future<void> _handleApprove(
    BuildContext context,
    ClinicAppController controller,
    StaffAccessRequest request,
  ) async {
    final credentialsMessage = await controller.approveSupportRequest(request);
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'تم اعتماد الطلب وإنشاء الحساب',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Text(
            credentialsMessage,
            style: const TextStyle(height: 1.6, fontSize: 13.5),
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: credentialsMessage));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: ClinicColors.darkTeal,
                    behavior: SnackBarBehavior.floating,
                    content: Text('تم نسخ بيانات الحساب إلى الحافظة.'),
                  ),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('نسخ البيانات'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ClinicColors.primaryTeal,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('تم'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleReject(
    BuildContext context,
    ClinicAppController controller,
    StaffAccessRequest request,
  ) async {
    await controller.rejectSupportRequest(request.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: ClinicColors.dangerRed,
        behavior: SnackBarBehavior.floating,
        content: Text('تم رفض طلب الانضمام.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ClinicAppController.instance;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final canAccess = controller.canManageStaffRequests;
        final requests = controller.supportRequests;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: ClinicColors.scaffoldBg,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              foregroundColor: ClinicColors.darkText,
              title: const Text(
                'طلبات انضمام الطاقم',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            body: !canAccess
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'هذه الصفحة متاحة لحسابات طاقم العيادة المسجلة فقط.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ClinicColors.mutedText,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                : requests.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد طلبات انضمام مسجلة حالياً.',
                      style: TextStyle(
                        color: ClinicColors.mutedText,
                        fontSize: 14,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: requests.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final req = requests[index];
                      return SupportRequestCardWidget(
                        request: req,
                        onApprove: () =>
                            _handleApprove(context, controller, req),
                        onReject: () => _handleReject(context, controller, req),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
