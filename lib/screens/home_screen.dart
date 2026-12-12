import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/clinic_app_controller.dart';
import '../core/clinic_seed_data.dart';
import '../widgets/home_sections_widgets.dart';
import '../widgets/news_card_widget.dart';
import '../widgets/publish_news_dialog.dart';
import 'staff_login_screen.dart';
import 'support_requests_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onOpenChat;
  final VoidCallback? onOpenAppointments;

  const HomeScreen({super.key, this.onOpenChat, this.onOpenAppointments});

  Future<void> _handleStaffButton(BuildContext context) async {
    final controller = ClinicAppController.instance;
    final user = controller.currentUser;

    if (user == null) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const StaffLoginScreen()),
      );
      return;
    }

    final canManageRequests = controller.canManageStaffRequests;

    final logout = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حساب طاقم العيادة'),
          content: Text('أنت مسجل حالياً باسم: ${user.fullName}'),
          actions: [
            if (canManageRequests)
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx, false);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SupportRequestsScreen(),
                    ),
                  );
                },
                child: const Text(
                  'طلبات الطاقم',
                  style: TextStyle(color: ClinicColors.primaryTeal),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إغلاق'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'تسجيل الخروج',
                style: TextStyle(color: ClinicColors.dangerRed),
              ),
            ),
          ],
        ),
      ),
    );

    if (logout == true) {
      await controller.logout();
    }
  }

  Future<void> _handlePublishNews(BuildContext context) async {
    final controller = ClinicAppController.instance;
    if (!controller.canPublishNews) return;

    final item = await PublishNewsDialog.show(context);
    if (item == null) return;

    await controller.publishNews(item);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: ClinicColors.darkTeal,
        behavior: SnackBarBehavior.floating,
        content: Text('تم نشر الخبر بنجاح في الشاشة الرئيسية.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ClinicAppController.instance;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final user = controller.currentUser;
        final canPublish = controller.canPublishNews;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: ClinicColors.scaffoldBg,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: const Row(
                children: [
                  Icon(
                    Icons.medical_services_rounded,
                    color: ClinicColors.primaryTeal,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'TabibBot',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ClinicColors.darkText,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: user == null
                      ? 'دخول طاقم العيادة'
                      : 'حساب الطاقم (${user.fullName})',
                  onPressed: () => _handleStaffButton(context),
                  icon: Icon(
                    canPublish
                        ? Icons.verified_user_rounded
                        : Icons.badge_outlined,
                    color: ClinicColors.primaryTeal,
                  ),
                ),
                IconButton(
                  tooltip: 'مواعيدي',
                  onPressed: onOpenAppointments,
                  icon: const Icon(
                    Icons.calendar_month_rounded,
                    color: ClinicColors.darkText,
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeHeroCard(onOpenChat: onOpenChat),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'أخبار التقدم الطبي في العيادة',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ClinicColors.darkText,
                          ),
                        ),
                      ),
                      if (canPublish)
                        TextButton.icon(
                          onPressed: () => _handlePublishNews(context),
                          style: TextButton.styleFrom(
                            foregroundColor: ClinicColors.primaryTeal,
                            backgroundColor: ClinicColors.softTealBg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text(
                            'نشر خبر',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 195,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.newsList.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) =>
                          NewsCardWidget(item: controller.newsList[i]),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'التقنيات الحديثة المستخدمة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ClinicColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...ClinicSeedData.technologies.map(
                    (t) => TechItemCard(tech: t),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'حالات تم تعافيها في العيادة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ClinicColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...ClinicSeedData.recoveryCases.map(
                    (r) => RecoveryCaseCard(recovery: r),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
