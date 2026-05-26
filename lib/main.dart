import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'ui/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BatteryDJApp());
}

class BatteryDJApp extends StatelessWidget {
  const BatteryDJApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Battery DJ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF040406),
        primaryColor: Colors.deepPurple,
      ),
      home: const HomeScreen(),
    );
  }
}