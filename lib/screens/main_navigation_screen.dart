import 'package:flutter/material.dart';
import '../core/clinic_app_controller.dart';
import 'home_screen.dart';
import 'chat_screen.dart';
import 'my_appointments_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final ClinicAppController _controller = ClinicAppController.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.setTabIndex(widget.initialIndex);
    });
  }

  late final List<Widget> _screens = [
    HomeScreen(
      onOpenChat: () => _controller.setTabIndex(1),
      onOpenAppointments: () => _controller.setTabIndex(2),
    ),
    ChatScreen(
      onAppointmentBooked: (apt) => _controller.addAppointment(apt),
      onGoToAppointments: () => _controller.setTabIndex(2),
    ),
    MyAppointmentsScreen(onGoToChat: () => _controller.setTabIndex(1)),
  ];

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF0D9488);
    const softTealBg = Color(0xFFE8F5F3);
    const mutedText = Color(0xFF64748B);

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final currentIndex = _controller.currentIndex;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: IndexedStack(index: currentIndex, children: _screens),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: NavigationBar(
                  height: 70,
                  elevation: 0,
                  backgroundColor: Colors.white,
                  indicatorColor: softTealBg,
                  selectedIndex: currentIndex,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  onDestinationSelected: _controller.setTabIndex,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined, color: mutedText),
                      selectedIcon: Icon(
                        Icons.home_rounded,
                        color: primaryTeal,
                      ),
                      label: 'الرئيسية',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.smart_toy_outlined, color: mutedText),
                      selectedIcon: Icon(
                        Icons.smart_toy_rounded,
                        color: primaryTeal,
                      ),
                      label: 'TabibBot',
                    ),
                    NavigationDestination(
                      icon: Icon(
                        Icons.calendar_month_outlined,
                        color: mutedText,
                      ),
                      selectedIcon: Icon(
                        Icons.calendar_month_rounded,
                        color: primaryTeal,
                      ),
                      label: 'مواعيدي',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
