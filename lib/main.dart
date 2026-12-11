import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/clinic_app_controller.dart';
import 'screens/main_navigation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('usersBox');
  await Hive.openBox('staffRequestsBox');
  await ClinicAppController.instance.initialize();

  runApp(const TabibBotApp());
}

class TabibBotApp extends StatelessWidget {
  const TabibBotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TabibBot',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0D9488),
      ),
      home: const MainNavigationScreen(initialIndex: 0),
    );
  }
}
