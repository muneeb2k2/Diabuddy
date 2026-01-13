// Main App
import 'package:flutter/material.dart';
import 'package:get/get.dart' show Get, GetMaterialApp, GetNavigation, GetPage, Inst, Obx, Transition;

import 'const/AppColors.dart';
import 'View/LoginScreen.dart';
import 'View/BottomNavBarNavigation.dart';
import 'controller/AuthController.dart';

Future<void> main() async {
  // Optional: hide error widget globally
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return const SizedBox.shrink();
  };

  Get.config(
    enableLog: true,
    defaultTransition: Transition.fade,
  );

  WidgetsFlutterBinding.ensureInitialized();

  // Initialize AuthController so it's available app-wide and await restore
  final auth = Get.put(AuthController());
  await auth.init();
  print('main: AuthController initialized');
  print('main: User logged in: ${auth.isLoggedIn}');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return GetMaterialApp(
      title: 'DiaBuddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primaryNavy,
        scaffoldBackgroundColor: AppColors.white,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryNavy,
          primary: AppColors.primaryNavy,
          secondary: AppColors.primarySkyBlue,
        ),
      ),
      // Register common pages
      getPages: [
        GetPage(name: '/', page: () => const LoginScreen()),
        GetPage(name: '/BottomNavBarNavigation', page: () => const BottomNavBarNavigation()),
      ],
      // Show Login or Home depending on whether a session was restored
      home: Obx(() => auth.isLoggedIn ? const BottomNavBarNavigation() : const LoginScreen()),
    );
  }
}
