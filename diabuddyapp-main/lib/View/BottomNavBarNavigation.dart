import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/AuthController.dart';

import 'AddNewDiaryScreen.dart';
import 'LoginScreen.dart';
import 'ChatbotScreen.dart';
import 'DiaryScreen.dart';
import 'HomeScreen.dart';
import '../Widgets/CustomBottomNavigationBar.dart';
import 'SettingsScreen.dart';

class BottomNavBarNavigation extends StatefulWidget {
  const BottomNavBarNavigation({super.key});

  @override
  _BottomNavBarNavigationState createState() => _BottomNavBarNavigationState();
}

class _BottomNavBarNavigationState extends State<BottomNavBarNavigation> {
  int _selectedIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    // If there's no authenticated user, redirect to login.
    // This guards against web refresh where the URL may point to the home route.
    try {
      final auth = Get.find<AuthController>();
      if (auth.username.value.trim().isEmpty) {
        // schedule navigation after frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.offAll(() => const LoginScreen());
        });
        return;
      }
    } catch (_) {}
    _screens = [
      const HomeScreen(), // Home
      const DiaryScreen(), // Diary
      const AddNewDiaryScreen(), // Add
      const ChatbotScreen(), // Chatbot
      const SettingsScreen(), // Settings
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // No local responsive metrics needed here

    return Scaffold(
      body: _screens.elementAt(_selectedIndex),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        // Pass screen dimensions to CustomBottomNavigationBar if needed
        // This allows the navigation bar component to be responsive too
      ),
    );
  }
}