import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import '../const/AppColors.dart';
import 'ForgotInChangePassword.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // State
  bool _isLoading = false;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  // Password strength
  double _passwordStrength = 0.0;
  String _passwordStrengthText = '';
  Color _passwordStrengthColor = AppColors.mediumGrey;

  @override
  void initState() {
    super.initState();
    newPasswordController.addListener(_updatePasswordStrength);
  }

  void _updatePasswordStrength() {
    final password = newPasswordController.text;
    double strength = 0.0;
    String strengthText = '';
    Color strengthColor = AppColors.mediumGrey;

    if (password.isEmpty) {
      strength = 0.0;
      strengthText = '';
    } else if (password.length < 6) {
      strength = 0.25;
      strengthText = 'Weak';
      strengthColor = AppColors.error;
    } else {
      // Check password criteria
      bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
      bool hasLowercase = password.contains(RegExp(r'[a-z]'));
      bool hasDigits = password.contains(RegExp(r'[0-9]'));
      bool hasSpecialCharacters = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
      bool hasMinLength = password.length >= 8;

      int criteriaCount = 0;
      if (hasUppercase) criteriaCount++;
      if (hasLowercase) criteriaCount++;
      if (hasDigits) criteriaCount++;
      if (hasSpecialCharacters) criteriaCount++;
      if (hasMinLength) criteriaCount++;

      if (criteriaCount <= 2) {
        strength = 0.4;
        strengthText = 'Fair';
        strengthColor = AppColors.warning;
      } else if (criteriaCount <= 3) {
        strength = 0.6;
        strengthText = 'Good';
        strengthColor = Color(0xFF3B82F6);
      } else if (criteriaCount <= 4) {
        strength = 0.8;
        strengthText = 'Strong';
        strengthColor = AppColors.success;
      } else {
        strength = 1.0;
        strengthText = 'Very Strong';
        strengthColor = AppColors.success;
      }
    }

    setState(() {
      _passwordStrength = strength;
      _passwordStrengthText = strengthText;
      _passwordStrengthColor = strengthColor;
    });
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // In a real app, this would call your authentication API
      final passwordData = {
        'currentPassword': currentPasswordController.text,
        'newPassword': newPasswordController.text,
      };

      print('Changing password: ${passwordData.keys}');

      if (mounted) {
        setState(() => _isLoading = false);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Password changed successfully!',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
          ),
        );

        // Navigate back after a short delay
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to change password. Please try again.');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions for responsive design
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // Calculate responsive values
    final horizontalPadding = screenWidth * 0.05; // 5% of screen width
    final isTablet = screenWidth > 600;
    final maxContentWidth = isTablet ? 500.0 : screenWidth;

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryNavy,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppColors.white,
            // Responsive icon size
            size: screenWidth * 0.06,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Change Password',
          style: TextStyle(
            color: AppColors.white,
            // Responsive title font size
            fontSize: screenWidth * 0.05,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Center(
            // Center content on tablets
            child: SizedBox(
              width: maxContentWidth,
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: EdgeInsets.all(horizontalPadding),
                  children: [
                    // Header Icon
                    _buildHeaderIcon(screenWidth, screenHeight),

                    SizedBox(height: screenHeight * 0.03),

                    // Description
                    _buildDescription(screenWidth),

                    SizedBox(height: screenHeight * 0.04),

                    // Current Password
                    _buildCurrentPasswordField(screenWidth, screenHeight),

                    SizedBox(height: screenHeight * 0.025),

                    // New Password
                    _buildNewPasswordField(screenWidth, screenHeight),

                    SizedBox(height: screenHeight * 0.015),

                    // Password Strength Indicator
                    if (newPasswordController.text.isNotEmpty)
                      _buildPasswordStrengthIndicator(screenWidth),

                    SizedBox(height: screenHeight * 0.015),

                    // Password Requirements
                    _buildPasswordRequirements(screenWidth, screenHeight),

                    SizedBox(height: screenHeight * 0.025),

                    // Confirm Password
                    _buildConfirmPasswordField(screenWidth, screenHeight),

                    SizedBox(height: screenHeight * 0.04),

                    // Change Password Button
                    _buildChangePasswordButton(screenWidth, screenHeight),

                    SizedBox(height: screenHeight * 0.02),

                    // Forgot Password Link
                    _buildForgotPasswordLink(screenWidth),
                  ],
                ),
              ),
            ),
          ),

          // Loading Overlay
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryNavy),
                  strokeWidth: screenWidth * 0.008,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderIcon(double screenWidth, double screenHeight) {
    return Center(
      child: Container(
        // Responsive icon container size
        width: screenWidth * 0.25,
        height: screenWidth * 0.25,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryNavy.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Icon(
          Icons.lock_reset_rounded,
          // Responsive icon size
          size: screenWidth * 0.12,
          color: AppColors.white,
        ),
      ),
    );
  }

  Widget _buildDescription(double screenWidth) {
    return Text(
      'Please enter your current password and choose a new secure password.',
      textAlign: TextAlign.center,
      style: TextStyle(
        // Responsive description font size
        fontSize: screenWidth * 0.038,
        color: AppColors.mediumGrey,
        height: 1.5,
      ),
    );
  }

  Widget _buildCurrentPasswordField(double screenWidth, double screenHeight) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: currentPasswordController,
        obscureText: _obscureCurrentPassword,
        style: TextStyle(fontSize: screenWidth * 0.04),
        decoration: InputDecoration(
          labelText: 'Current Password',
          labelStyle: TextStyle(
            color: AppColors.mediumGrey,
            fontSize: screenWidth * 0.04,
          ),
          prefixIcon: Icon(
            Icons.lock_outline_rounded,
            color: AppColors.primaryNavy,
            size: screenWidth * 0.06,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscureCurrentPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: AppColors.mediumGrey,
              size: screenWidth * 0.06,
            ),
            onPressed: () {
              setState(() => _obscureCurrentPassword = !_obscureCurrentPassword);
            },
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            borderSide: const BorderSide(color: AppColors.primaryNavy, width: 2),
          ),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenHeight * 0.02,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter your current password';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildNewPasswordField(double screenWidth, double screenHeight) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: newPasswordController,
        obscureText: _obscureNewPassword,
        style: TextStyle(fontSize: screenWidth * 0.04),
        decoration: InputDecoration(
          labelText: 'New Password',
          labelStyle: TextStyle(
            color: AppColors.mediumGrey,
            fontSize: screenWidth * 0.04,
          ),
          prefixIcon: Icon(
            Icons.lock_rounded,
            color: AppColors.primaryNavy,
            size: screenWidth * 0.06,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscureNewPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: AppColors.mediumGrey,
              size: screenWidth * 0.06,
            ),
            onPressed: () {
              setState(() => _obscureNewPassword = !_obscureNewPassword);
            },
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            borderSide: const BorderSide(color: AppColors.primaryNavy, width: 2),
          ),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenHeight * 0.02,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter a new password';
          }
          if (value.length < 8) {
            return 'Password must be at least 8 characters';
          }
          if (value == currentPasswordController.text) {
            return 'New password must be different from current password';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildPasswordStrengthIndicator(double screenWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _passwordStrength,
                  backgroundColor: AppColors.lightGrey,
                  valueColor: AlwaysStoppedAnimation<Color>(_passwordStrengthColor),
                  // Responsive progress bar height
                  minHeight: screenWidth * 0.02,
                ),
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Text(
              _passwordStrengthText,
              style: TextStyle(
                // Responsive strength text size
                fontSize: screenWidth * 0.033,
                fontWeight: FontWeight.w600,
                color: _passwordStrengthColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPasswordRequirements(double screenWidth, double screenHeight) {
    final password = newPasswordController.text;
    final hasMinLength = password.length >= 8;
    final hasUppercase = password.contains(RegExp(r'[A-Z]'));
    final hasLowercase = password.contains(RegExp(r'[a-z]'));
    final hasDigits = password.contains(RegExp(r'[0-9]'));
    final hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        border: Border.all(color: AppColors.primarySkyBlue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Password must contain:',
            style: TextStyle(
              // Responsive heading size
              fontSize: screenWidth * 0.033,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          _buildRequirementItem('At least 8 characters', hasMinLength, screenWidth),
          _buildRequirementItem('Uppercase letter (A-Z)', hasUppercase, screenWidth),
          _buildRequirementItem('Lowercase letter (a-z)', hasLowercase, screenWidth),
          _buildRequirementItem('Number (0-9)', hasDigits, screenWidth),
          _buildRequirementItem('Special character (!@#\$%)', hasSpecialChar, screenWidth),
        ],
      ),
    );
  }

  Widget _buildRequirementItem(String text, bool isMet, double screenWidth) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenWidth * 0.01),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.radio_button_unchecked,
            // Responsive icon size
            size: screenWidth * 0.04,
            color: isMet ? AppColors.success : AppColors.mediumGrey,
          ),
          SizedBox(width: screenWidth * 0.02),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                // Responsive requirement text size
                fontSize: screenWidth * 0.033,
                color: isMet ? AppColors.darkGrey : AppColors.mediumGrey,
                fontWeight: isMet ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmPasswordField(double screenWidth, double screenHeight) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: confirmPasswordController,
        obscureText: _obscureConfirmPassword,
        style: TextStyle(fontSize: screenWidth * 0.04),
        decoration: InputDecoration(
          labelText: 'Confirm New Password',
          labelStyle: TextStyle(
            color: AppColors.mediumGrey,
            fontSize: screenWidth * 0.04,
          ),
          prefixIcon: Icon(
            Icons.lock_clock_rounded,
            color: AppColors.primaryNavy,
            size: screenWidth * 0.06,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscureConfirmPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: AppColors.mediumGrey,
              size: screenWidth * 0.06,
            ),
            onPressed: () {
              setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
            },
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            borderSide: const BorderSide(color: AppColors.primaryNavy, width: 2),
          ),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenHeight * 0.02,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please confirm your new password';
          }
          if (value != newPasswordController.text) {
            return 'Passwords do not match';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildChangePasswordButton(double screenWidth, double screenHeight) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNavy.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _changePassword,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
          ),
        ),
        child: _isLoading
            ? SizedBox(
          height: screenWidth * 0.06,
          width: screenWidth * 0.06,
          child: const CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
          ),
        )
            : Text(
          'Change Password',
          style: TextStyle(
            // Responsive button text size
            fontSize: screenWidth * 0.04,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildForgotPasswordLink(double screenWidth) {
    return Center(
      child: TextButton(
        onPressed: () {
          Get.to(() => const ForgotInChangePassword());
        },
        child: Text(
          'Forgot your current password?',
          style: TextStyle(
            fontSize: screenWidth * 0.035,
            color: AppColors.primaryNavy,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

}