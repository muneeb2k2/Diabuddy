import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../const/AppColors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _isLoading = false;
        _emailSent = true;
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Password reset link sent to your email!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions using MediaQuery
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;

    // Calculate responsive values based on screen size
    final bool isSmallScreen = screenWidth < 360; // Small phones
    final bool isLargeScreen = screenWidth > 600; // Tablets and larger devices

    // Responsive padding calculations
    final double horizontalPadding = isSmallScreen ? 16.0 :
    isLargeScreen ? 32.0 : 24.0;
    final double verticalPadding = isSmallScreen ? 16.0 : 24.0;

    // Responsive font sizes
    final double largeTitleFontSize = isSmallScreen ? 24.0 :
    isLargeScreen ? 32.0 : 28.0;
    final double titleFontSize = isSmallScreen ? 20.0 :
    isLargeScreen ? 26.0 : 22.0;
    final double bodyFontSize = isSmallScreen ? 13.0 :
    isLargeScreen ? 16.0 : 14.0;
    final double buttonFontSize = isSmallScreen ? 15.0 :
    isLargeScreen ? 18.0 : 16.0;
    final double smallFontSize = isSmallScreen ? 11.0 :
    isLargeScreen ? 13.0 : 12.0;

    // Responsive icon sizes
    final double largeIconSize = isSmallScreen ? 50.0 :
    isLargeScreen ? 70.0 : 60.0;
    final double mediumIconSize = isSmallScreen ? 40.0 :
    isLargeScreen ? 56.0 : 48.0;
    final double smallIconSize = isSmallScreen ? 18.0 :
    isLargeScreen ? 24.0 : 20.0;

    // Responsive spacing
    final double smallSpacing = isSmallScreen ? 4.0 : 8.0;
    final double mediumSpacing = isSmallScreen ? 8.0 : 12.0;
    final double largeSpacing = isSmallScreen ? 12.0 : 16.0;
    final double xlargeSpacing = isSmallScreen ? 16.0 : 24.0;

    // Responsive container padding
    final double containerPadding = isSmallScreen ? 20.0 :
    isLargeScreen ? 32.0 : 24.0;

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header with gradient
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryNavy, Color(0xFF2563EB)],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(
                              Icons.arrow_back,
                              color: AppColors.white,
                              size: isSmallScreen ? 20.0 : 24.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          isSmallScreen ? 16.0 : 20.0,
                          horizontalPadding,
                          isSmallScreen ? 32.0 : 40.0
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(isSmallScreen ? 16.0 : 20.0),
                            decoration: BoxDecoration(
                              color: AppColors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.lock_reset_rounded,
                              size: largeIconSize,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(height: largeSpacing),
                          Text(
                            'Forgot Password?',
                            style: TextStyle(
                              fontSize: largeTitleFontSize,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(height: mediumSpacing),
                          Text(
                            "Don't worry! Enter your email and we'll send you a link to reset your password.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: bodyFontSize,
                              color: AppColors.white.withOpacity(0.9),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Form Section
              Padding(
                padding: EdgeInsets.all(horizontalPadding),
                child: Column(
                  children: [
                    if (!_emailSent) ...[
                      // Email Input Form
                      Container(
                        padding: EdgeInsets.all(containerPadding),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGrey.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Email Address',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 13.0 : 14.0,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkGrey,
                                ),
                              ),
                              SizedBox(height: smallSpacing),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 15.0 : 16.0,
                                  color: AppColors.darkGrey,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Enter your email',
                                  hintStyle: TextStyle(
                                    color: AppColors.mediumGrey,
                                    fontSize: isSmallScreen ? 15.0 : 16.0,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.email_outlined,
                                    color: AppColors.primaryNavy,
                                    size: smallIconSize,
                                  ),
                                  filled: true,
                                  fillColor: AppColors.lightGrey,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.primarySkyBlue,
                                      width: 2,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.error,
                                      width: 2,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.error,
                                      width: 2,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: isSmallScreen ? 12.0 : 16.0,
                                    vertical: isSmallScreen ? 14.0 : 16.0,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your email';
                                  }
                                  if (!GetUtils.isEmail(value)) {
                                    return 'Please enter a valid email';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: xlargeSpacing),
                              SizedBox(
                                width: double.infinity,
                                height: isSmallScreen ? 50.0 : 56.0,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _sendResetLink,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryNavy,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: _isLoading
                                      ? SizedBox(
                                    height: isSmallScreen ? 20.0 : 24.0,
                                    width: isSmallScreen ? 20.0 : 24.0,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor:
                                      AlwaysStoppedAnimation<Color>(
                                        AppColors.white,
                                      ),
                                    ),
                                  )
                                      : Text(
                                    'Send Reset Link',
                                    style: TextStyle(
                                      fontSize: buttonFontSize,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      // Success State
                      Container(
                        padding: EdgeInsets.all(containerPadding),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGrey.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
                              decoration: BoxDecoration(
                                color: AppColors.pastelMint,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.mark_email_read_rounded,
                                size: mediumIconSize,
                                color: AppColors.success,
                              ),
                            ),
                            SizedBox(height: xlargeSpacing),
                            Text(
                              'Check Your Email',
                              style: TextStyle(
                                fontSize: titleFontSize,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                            SizedBox(height: mediumSpacing),
                            Text(
                              'We have sent a password reset link to',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: bodyFontSize,
                                color: AppColors.mediumGrey,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: smallSpacing),
                            Text(
                              _emailController.text,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isSmallScreen ? 15.0 : 16.0,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                            SizedBox(height: xlargeSpacing),
                            SizedBox(
                              width: double.infinity,
                              height: isSmallScreen ? 50.0 : 56.0,
                              child: ElevatedButton(
                                onPressed: () => Navigator.pop(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryNavy,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  'Back to Login',
                                  style: TextStyle(
                                    fontSize: buttonFontSize,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: largeSpacing),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _emailSent = false;
                                });
                              },
                              child: Text(
                                'Resend Email',
                                style: TextStyle(
                                  fontSize: bodyFontSize,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryNavy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: xlargeSpacing),

                    // Remember Password Section
                    if (!_emailSent)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Remember your password? ',
                            style: TextStyle(
                              fontSize: bodyFontSize,
                              color: AppColors.mediumGrey,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text(
                              'Login',
                              style: TextStyle(
                                fontSize: bodyFontSize,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                          ),
                        ],
                      ),

                    SizedBox(height: isSmallScreen ? 24.0 : 32.0),

                    // Info Card
                    Container(
                      padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
                      decoration: BoxDecoration(
                        color: AppColors.lightBlue,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.softSkyBlue,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(isSmallScreen ? 6.0 : 8.0),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.primaryNavy,
                              size: isSmallScreen ? 16.0 : 20.0,
                            ),
                          ),
                          SizedBox(width: mediumSpacing),
                          Expanded(
                            child: Text(
                              'The reset link will expire in 24 hours. If you don\'t receive the email, check your spam folder.',
                              style: TextStyle(
                                fontSize: smallFontSize,
                                color: AppColors.darkGrey,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}