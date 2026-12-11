import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/clinic_app_controller.dart';
import '../widgets/appointment_card_widget.dart';
import '../widgets/empty_appointments_widget.dart';

class MyAppointmentsScreen extends StatelessWidget {
  final VoidCallback? onGoToChat;

  const MyAppointmentsScreen({super.key, this.onGoToChat});

  @override
  Widget build(BuildContext context) {
    final controller = ClinicAppController.instance;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final appointments = controller.appointments;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: ClinicColors.scaffoldBg,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: const Text(
                'مواعيدي',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: ClinicColors.darkText,
                ),
              ),
            ),
            body: appointments.isEmpty
                ? EmptyAppointmentsWidget(onGoToChat: onGoToChat)
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: appointments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final apt = appointments[index];
                      return AppointmentCardWidget(
                        appointment: apt,
                        onCancel: () => controller.cancelAppointment(apt.id),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
