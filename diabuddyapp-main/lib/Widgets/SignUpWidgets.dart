import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../const/AppColors.dart';

// Custom Text Field Widget
class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final IconData? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Function(String)? onChanged;
  final VoidCallback? onSuffixIconTap;
  final String? errorText;
  final int? maxLines;
  final bool enabled;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.onSuffixIconTap,
    this.errorText,
    this.maxLines = 1,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
            fontWeight: FontWeight.w600,
            color: AppColors.darkGrey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: errorText != null ? AppColors.error : AppColors.lightGrey,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkGrey.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            enabled: enabled,
            maxLines: maxLines,
            onChanged: onChanged,
            style: TextStyle(
              fontSize: (15 * scaleFactor).clamp(13.0, 17.0),
              color: AppColors.darkGrey,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: AppColors.mediumGrey,
                fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Icon(
                icon,
                color: errorText != null ? AppColors.error : AppColors.mediumGrey,
                size: (22 * scaleFactor).clamp(20.0, 24.0),
              ),
              suffixIcon: suffixIcon != null
                  ? IconButton(
                icon: Icon(
                  suffixIcon,
                  color: AppColors.mediumGrey,
                  size: (22 * scaleFactor).clamp(20.0, 24.0),
                ),
                onPressed: onSuffixIconTap,
              )
                  : null,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenWidth * 0.04,
              ),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: EdgeInsets.only(top: 6, left: screenWidth * 0.04),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  size: (14 * scaleFactor).clamp(12.0, 16.0),
                  color: AppColors.error,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    errorText!,
                    style: TextStyle(
                      fontSize: (12 * scaleFactor).clamp(10.0, 14.0),
                      color: AppColors.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// Step Indicator Widget
class StepIndicator extends StatelessWidget {
  final int currentStep;
  final int step;
  final String label;
  final IconData icon;

  const StepIndicator({
    super.key,
    required this.currentStep,
    required this.step,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;
    final isActive = currentStep >= step;
    final isCompleted = currentStep > step;

    return Column(
      children: [
        Container(
          width: (50 * scaleFactor).clamp(45.0, 55.0),
          height: (50 * scaleFactor).clamp(45.0, 55.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppColors.white : AppColors.white.withOpacity(0.3),
            border: Border.all(
              color: AppColors.white,
              width: 2,
            ),
            boxShadow: isActive
                ? [
              BoxShadow(
                color: AppColors.white.withOpacity(0.3),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ]
                : [],
          ),
          child: Center(
            child: isCompleted
                ? Icon(
              Icons.check,
              color: AppColors.primaryNavy,
              size: (24 * scaleFactor).clamp(22.0, 26.0),
            )
                : Icon(
              icon,
              color: isActive
                  ? AppColors.primaryNavy
                  : AppColors.mediumGrey.withOpacity(0.5),
              size: (24 * scaleFactor).clamp(22.0, 26.0),
            ),
          ),
        ),
        SizedBox(height: screenWidth * 0.02),
        Text(
          label,
          style: TextStyle(
            color: isActive ? AppColors.white : AppColors.white.withOpacity(0.6),
            fontSize: (12 * scaleFactor).clamp(10.0, 14.0),
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// Password Strength Indicator
class PasswordStrengthIndicator extends StatelessWidget {
  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasDigit;
  final bool hasSpecialChar;

  const PasswordStrengthIndicator({
    super.key,
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasDigit,
    required this.hasSpecialChar,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: AppColors.lightGrey.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Password Requirements:',
            style: TextStyle(
              fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
              fontWeight: FontWeight.bold,
              color: AppColors.darkGrey,
            ),
          ),
          SizedBox(height: screenWidth * 0.02),
          _buildRequirement('At least 8 characters', hasMinLength, scaleFactor),
          _buildRequirement('One uppercase letter (A-Z)', hasUppercase, scaleFactor),
          _buildRequirement('One lowercase letter (a-z)', hasLowercase, scaleFactor),
          _buildRequirement('One number (0-9)', hasDigit, scaleFactor),
          _buildRequirement('One special character (!@#\$%)', hasSpecialChar, scaleFactor),
        ],
      ),
    );
  }

  Widget _buildRequirement(String text, bool isMet, double scaleFactor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.circle_outlined,
            size: (16 * scaleFactor).clamp(14.0, 18.0),
            color: isMet ? AppColors.success : AppColors.mediumGrey,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
              color: isMet ? AppColors.success : AppColors.mediumGrey,
              fontWeight: isMet ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

// Gender Selection Widget (if needed)
class GenderSelector extends StatelessWidget {
  final String? selectedGender;
  final Function(String) onGenderSelected;

  const GenderSelector({
    super.key,
    required this.selectedGender,
    required this.onGenderSelected,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gender',
          style: TextStyle(
            fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
            fontWeight: FontWeight.w600,
            color: AppColors.darkGrey,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildGenderOption('Male', Icons.male, scaleFactor),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: _buildGenderOption('Female', Icons.female, scaleFactor),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: _buildGenderOption('Other', Icons.transgender, scaleFactor),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGenderOption(String gender, IconData icon, double scaleFactor) {
    final isSelected = selectedGender == gender;

    return GestureDetector(
      onTap: () => onGenderSelected(gender),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryNavy : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryNavy : AppColors.lightGrey,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.white : AppColors.mediumGrey,
              size: (28 * scaleFactor).clamp(24.0, 32.0),
            ),
            const SizedBox(height: 4),
            Text(
              gender,
              style: TextStyle(
                fontSize: (12 * scaleFactor).clamp(10.0, 14.0),
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.white : AppColors.mediumGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Info Card Widget
class InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: (24 * scaleFactor).clamp(20.0, 28.0),
            ),
          ),
          SizedBox(width: screenWidth * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGrey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: (12 * scaleFactor).clamp(10.0, 14.0),
                    color: AppColors.mediumGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}