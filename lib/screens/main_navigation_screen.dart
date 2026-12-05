import 'package:flutter/material.dart';
import '../models/appointment.dart';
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
  late int _currentIndex;
  final ValueNotifier<List<Appointment>> _appointmentsNotifier =
      ValueNotifier<List<Appointment>>([]);

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  void dispose() {
    _appointmentsNotifier.dispose();
    super.dispose();
  }

  void _handleAppointmentBooked(Appointment newAppointment) {
    final updated = [newAppointment, ..._appointmentsNotifier.value];
    _appointmentsNotifier.value = updated;
  }

  void _handleCancelAppointment(String appointmentId) {
    final updated = _appointmentsNotifier.value.map((apt) {
      if (apt.id == appointmentId) {
        return apt.copyWith(status: AppointmentStatus.cancelled);
      }
      return apt;
    }).toList();
    _appointmentsNotifier.value = updated;
  }

  late final List<Widget> _screens = [
    HomeScreen(
      onOpenChat: () => setState(() => _currentIndex = 1),
      onOpenAppointments: () => setState(() => _currentIndex = 2),
    ),
    ChatScreen(
      onAppointmentBooked: _handleAppointmentBooked,
      onGoToAppointments: () => setState(() => _currentIndex = 2),
    ),
    MyAppointmentsScreen(
      appointmentsListenable: _appointmentsNotifier,
      onCancelAppointment: _handleCancelAppointment,
      onGoToChat: () => setState(() => _currentIndex = 1),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF0D9488);
    const softTealBg = Color(0xFFE8F5F3);
    const mutedText = Color(0xFF64748B);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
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
              selectedIndex: _currentIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined, color: mutedText),
                  selectedIcon: Icon(Icons.home_rounded, color: primaryTeal),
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
                  icon: Icon(Icons.calendar_month_outlined, color: mutedText),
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
  }
}
