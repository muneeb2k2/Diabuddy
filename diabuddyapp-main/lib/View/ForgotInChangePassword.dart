import 'package:flutter/material.dart';
import '../const/AppColors.dart';

class ForgotInChangePassword extends StatefulWidget {
  const ForgotInChangePassword({super.key});

  @override
  State<ForgotInChangePassword> createState() => _ForgotInChangePasswordScreenState();
}

class _ForgotInChangePasswordScreenState extends State<ForgotInChangePassword> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();

  bool _isLoading = false;
  bool _emailSent = false;

  Future<void> _sendResetLink() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // In a real app, this would call your password reset API
      print('Sending reset link to: ${emailController.text}');

      if (mounted) {
        setState(() {
          _isLoading = false;
          _emailSent = true;
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Password reset link sent to your email!',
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
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to send reset link. Please try again.');
    }
  }

  Future<void> _resendResetLink() async {
    setState(() => _isLoading = true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // In a real app, this would call your password reset API
      print('Resending reset link to: ${emailController.text}');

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
                    'Password reset link resent successfully!',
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
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to resend reset link. Please try again.');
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
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth * 0.05;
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
            size: screenWidth * 0.06,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Forgot Password',
          style: TextStyle(
            color: AppColors.white,
            fontSize: screenWidth * 0.05,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Center(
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

                    // Title
                    _buildTitle(screenWidth),

                    SizedBox(height: screenHeight * 0.015),

                    // Description
                    _buildDescription(screenWidth),

                    SizedBox(height: screenHeight * 0.04),

                    // Email sent confirmation or Email input
                    if (_emailSent)
                      _buildEmailSentConfirmation(screenWidth, screenHeight)
                    else
                      _buildEmailInput(screenWidth, screenHeight),

                    if (!_emailSent) ...[
                      SizedBox(height: screenHeight * 0.04),

                      // Send Reset Link Button
                      _buildSendResetButton(screenWidth, screenHeight),
                    ] else ...[
                      SizedBox(height: screenHeight * 0.03),

                      // Resend Link Button
                      _buildResendButton(screenWidth, screenHeight),

                      SizedBox(height: screenHeight * 0.02),

                      // Back to Login Button
                      _buildBackToLoginButton(screenWidth, screenHeight),
                    ],

                    SizedBox(height: screenHeight * 0.03),

                    // Help Section
                    _buildHelpSection(screenWidth, screenHeight),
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
          _emailSent ? Icons.mark_email_read_rounded : Icons.lock_open_rounded,
          size: screenWidth * 0.12,
          color: AppColors.white,
        ),
      ),
    );
  }

  Widget _buildTitle(double screenWidth) {
    return Text(
      _emailSent ? 'Check Your Email' : 'Reset Your Password',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: screenWidth * 0.06,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryNavy,
      ),
    );
  }

  Widget _buildDescription(double screenWidth) {
    return Text(
      _emailSent
          ? 'We\'ve sent a password reset link to ${emailController.text}'
          : 'Enter your email address and we\'ll send you a link to reset your password.',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: screenWidth * 0.038,
        color: AppColors.mediumGrey,
        height: 1.5,
      ),
    );
  }

  Widget _buildEmailInput(double screenWidth, double screenHeight) {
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
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        style: TextStyle(fontSize: screenWidth * 0.04),
        decoration: InputDecoration(
          labelText: 'Email Address',
          labelStyle: TextStyle(
            color: AppColors.mediumGrey,
            fontSize: screenWidth * 0.04,
          ),
          prefixIcon: Icon(
            Icons.email_outlined,
            color: AppColors.primaryNavy,
            size: screenWidth * 0.06,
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
            return 'Please enter your email address';
          }
          // Basic email validation
          final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
          if (!emailRegex.hasMatch(value)) {
            return 'Please enter a valid email address';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildEmailSentConfirmation(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        border: Border.all(color: AppColors.primarySkyBlue.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.email_outlined,
            size: screenWidth * 0.15,
            color: AppColors.primaryNavy,
          ),
          SizedBox(height: screenHeight * 0.02),
          Text(
            'Email Sent Successfully!',
            style: TextStyle(
              fontSize: screenWidth * 0.045,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenHeight * 0.015),
          Text(
            'Please check your inbox and spam folder. The link will expire in 24 hours.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: screenWidth * 0.035,
              color: AppColors.darkGrey,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSendResetButton(double screenWidth, double screenHeight) {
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
        onPressed: _isLoading ? null : _sendResetLink,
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
          'Send Reset Link',
          style: TextStyle(
            fontSize: screenWidth * 0.04,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildResendButton(double screenWidth, double screenHeight) {
    return TextButton.icon(
      onPressed: _isLoading ? null : _resendResetLink,
      icon: Icon(
        Icons.refresh_rounded,
        color: AppColors.primaryNavy,
        size: screenWidth * 0.05,
      ),
      label: Text(
        'Resend Reset Link',
        style: TextStyle(
          fontSize: screenWidth * 0.04,
          color: AppColors.primaryNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.06,
          vertical: screenHeight * 0.015,
        ),
        backgroundColor: AppColors.lightBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.03),
        ),
      ),
    );
  }

  Widget _buildBackToLoginButton(double screenWidth, double screenHeight) {
    return OutlinedButton(
      onPressed: () => Navigator.pop(context),
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
        side: const BorderSide(color: AppColors.primaryNavy, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.03),
        ),
      ),
      child: Text(
        'Back to Login',
        style: TextStyle(
          fontSize: screenWidth * 0.04,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryNavy,
        ),
      ),
    );
  }

  Widget _buildHelpSection(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.help_outline_rounded,
                size: screenWidth * 0.05,
                color: AppColors.primaryNavy,
              ),
              SizedBox(width: screenWidth * 0.02),
              Text(
                'Need Help?',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryNavy,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          _buildHelpItem(
            Icons.email_outlined,
            'Contact support at support@example.com',
            screenWidth,
          ),
          SizedBox(height: screenHeight * 0.01),
          _buildHelpItem(
            Icons.phone_outlined,
            'Call us at +1 (555) 123-4567',
            screenWidth,
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem(IconData icon, String text, double screenWidth) {
    return Row(
      children: [
        Icon(
          icon,
          size: screenWidth * 0.045,
          color: AppColors.mediumGrey,
        ),
        SizedBox(width: screenWidth * 0.025),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: screenWidth * 0.033,
              color: AppColors.darkGrey,
            ),
          ),
        ),
      ],
    );
  }
}