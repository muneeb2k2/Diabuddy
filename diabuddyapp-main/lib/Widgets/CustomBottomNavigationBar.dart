import 'package:flutter/material.dart';

import '../const/AppColors.dart';


class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap, // Directly use parent's callback
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primaryNavy,
        unselectedItemColor: AppColors.mediumGrey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        elevation: 0,
        items: [
          _buildNavItem(
            icon: Icons.home_rounded,
            label: 'Home',
            index: 0,
          ),
          _buildNavItem(
            icon: Icons.book_rounded,
            label: 'Diary',
            index: 1,
          ),
          _buildNavItem(
            icon: Icons.add_circle_rounded,
            label: 'Add',
            index: 2,
            isCenter: true,
          ),
          _buildNavItem(
            icon: Icons.chat_bubble_rounded,
            label: 'Chatbot',
            index: 3,
          ),
          _buildNavItem(
            icon: Icons.settings_rounded,
            label: 'Settings',
            index: 4,
          ),
        ],
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    bool isCenter = false,
  }) {
    return BottomNavigationBarItem(
      icon: Icon(
        icon,
        size: isCenter ? 32 : 24,
        color: currentIndex == index
            ? AppColors.primaryNavy
            : AppColors.mediumGrey,
      ),
      label: label,
    );
  }
}// Placeholder screens - Replace these with your actual screens






