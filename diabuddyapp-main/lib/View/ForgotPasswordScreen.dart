import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../const/api_constants.dart';
import 'LoginScreen.dart';
import 'BottomNavBarNavigation.dart';
import '../controller/AuthController.dart';
import '../controller/HomeController.dart';

import '../const/AppColors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(
    6,
    (index) => FocusNode(),
  );

  bool _isLoading = false;
  bool _otpSent = false;
  int _countdown = 60;
  Timer? _timer;
  final bool _strictMode = true; // Use strict mode to enforce email existence check

  @override
  void dispose() {
    _emailController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _otpFocusNodes) {
      node.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _countdown = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _sendOTP() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      final email = _emailController.text.trim();
      try {
        final uri = Uri.parse(ApiConstants.sendForgotPasswordOTP());
        final resp = await http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'strict': _strictMode}),
        ).timeout(const Duration(seconds: 10));

        // Backend intentionally returns a generic success message for security.
        if (resp.statusCode == 200) {
          setState(() {
            _isLoading = false;
            _otpSent = true; // show OTP UI regardless, backend won't reveal existence
          });
          _startCountdown();

          final body = resp.body.isNotEmpty ? jsonDecode(resp.body) as Map<String, dynamic> : {};
          if (body.containsKey('otp')) {
            // In DEBUG mode backend may return the OTP for easier testing
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('OTP (debug): ${body['otp']}'), backgroundColor: AppColors.success),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: const Text('If the email exists, an OTP has been sent.'), backgroundColor: AppColors.success),
            );
          }
        } else if (resp.statusCode == 404) {
          // Email not found (strict mode)
          setState(() => _isLoading = false);
          final body = resp.body.isNotEmpty ? jsonDecode(resp.body) as Map<String, dynamic> : {};
          final msg = body['error'] ?? 'User with this email does not exist';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppColors.error),
          );
        } else if (resp.statusCode == 429) {
          // Rate limited / already sent
          setState(() => _isLoading = false);
          final body = resp.body.isNotEmpty ? jsonDecode(resp.body) as Map<String, dynamic> : {};
          final retry = body['retry_after_seconds'] is int ? body['retry_after_seconds'] as int : 60;
          setState(() {
            _countdown = retry;
          });
          _startCountdown();
          final msg = body['message'] ?? 'OTP already sent. Try again later.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppColors.warning),
          );
        } else {
          setState(() => _isLoading = false);
          final msg = resp.body.isNotEmpty ? (jsonDecode(resp.body)['error'] ?? 'Failed to send OTP') : 'Failed to send OTP';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppColors.error),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Network error: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _resendOTP() async {
    if (_countdown > 0) return;

    setState(() {
      _isLoading = true;
    });

    // Clear OTP fields
    for (var controller in _otpControllers) {
      controller.clear();
    }
    final email = _emailController.text.trim();
    try {
      final uri = Uri.parse(ApiConstants.sendForgotPasswordOTP());
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'strict': _strictMode}),
      ).timeout(const Duration(seconds: 10));

      if (resp.statusCode == 200) {
        setState(() => _isLoading = false);
        _startCountdown();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('OTP resent successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      } else if (resp.statusCode == 404) {
        // Email not found (strict mode)
        setState(() => _isLoading = false);
        final body = resp.body.isNotEmpty ? jsonDecode(resp.body) as Map<String, dynamic> : {};
        final msg = body['error'] ?? 'User with this email does not exist';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.error),
        );
      } else if (resp.statusCode == 429) {
        setState(() => _isLoading = false);
        final body = resp.body.isNotEmpty ? jsonDecode(resp.body) as Map<String, dynamic> : {};
        final retry = body['retry_after_seconds'] is int ? body['retry_after_seconds'] as int : 60;
        setState(() {
          _countdown = retry;
        });
        _startCountdown();
        final msg = body['message'] ?? 'OTP already sent. Try again later.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.warning));
      } else {
        setState(() => _isLoading = false);
        final msg = resp.body.isNotEmpty ? jsonDecode(resp.body)['error'] ?? 'Failed to resend OTP' : 'Failed to resend OTP';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.error));
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Network error: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _verifyOTP() async {
    String otp = _otpControllers.map((c) => c.text).join();
    
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter complete OTP'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });
    final email = _emailController.text.trim();
    try {
      final uri = Uri.parse(ApiConstants.verifyForgotPasswordOTP());
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'otp': otp}),
      ).timeout(const Duration(seconds: 10));

      setState(() => _isLoading = false);

      if (resp.statusCode == 200) {
        final body = resp.body.isNotEmpty ? jsonDecode(resp.body) as Map<String, dynamic> : {};
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(body['message'] ?? 'OTP verified'), backgroundColor: AppColors.success),
        );

        // Auto-login user using token+user returned by backend
        await Future.delayed(const Duration(milliseconds: 700));
        try {
          final auth = Get.find<AuthController>();
          final token = body['token']?.toString();
          final userMap = body['user'] is Map ? Map<String, dynamic>.from(body['user']) : null;

            if (token != null && token.isNotEmpty && userMap != null) {
            // Save real session token and user data
            await auth.saveSession(userMap, cookie: token);
            // Refresh HomeController data so metrics are fetched for this user
            try {
              final homeCtrl = Get.find<HomeController>();
              await homeCtrl.fetchMetricsData();
            } catch (_) {}
            Get.offAll(() => const BottomNavBarNavigation());
          } else {
            // Fallback: keep previous minimal session behavior
            final userData = <String, dynamic>{
              'email': email,
              'username': email.split('@')[0],
            };
            final sessionToken = 'otp_${email}_${DateTime.now().millisecondsSinceEpoch}';
            await auth.saveSession(userData, cookie: sessionToken);
            try {
              final homeCtrl = Get.find<HomeController>();
              await homeCtrl.fetchMetricsData();
            } catch (_) {}
            Get.offAll(() => const BottomNavBarNavigation());
          }
        } catch (e) {
          print('Auto-login error: $e');
          Get.offAll(() => const BottomNavBarNavigation());
        }
        return;
      }

      if (resp.statusCode == 400) {
        final msg = resp.body.isNotEmpty ? (jsonDecode(resp.body)['error'] ?? 'Invalid OTP') : 'Invalid OTP';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.error));
        return;
      }

      final msg = resp.body.isNotEmpty ? (jsonDecode(resp.body)['error'] ?? 'Verification failed') : 'Verification failed';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.error));
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Network error: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  void _changeEmail() {
    setState(() {
      _otpSent = false;
      _timer?.cancel();
      for (var controller in _otpControllers) {
        controller.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;

    final bool isSmallScreen = screenWidth < 360;
    final bool isLargeScreen = screenWidth > 600;

    final double horizontalPadding = isSmallScreen ? 16.0 : isLargeScreen ? 32.0 : 24.0;
    final double largeTitleFontSize = isSmallScreen ? 24.0 : isLargeScreen ? 32.0 : 28.0;
    final double titleFontSize = isSmallScreen ? 20.0 : isLargeScreen ? 26.0 : 22.0;
    final double bodyFontSize = isSmallScreen ? 13.0 : isLargeScreen ? 16.0 : 14.0;
    final double buttonFontSize = isSmallScreen ? 15.0 : isLargeScreen ? 18.0 : 16.0;
    final double smallFontSize = isSmallScreen ? 11.0 : isLargeScreen ? 13.0 : 12.0;
    final double largeIconSize = isSmallScreen ? 50.0 : isLargeScreen ? 70.0 : 60.0;
    final double smallIconSize = isSmallScreen ? 18.0 : isLargeScreen ? 24.0 : 20.0;
    final double smallSpacing = isSmallScreen ? 4.0 : 8.0;
    final double mediumSpacing = isSmallScreen ? 8.0 : 12.0;
    final double largeSpacing = isSmallScreen ? 12.0 : 16.0;
    final double xlargeSpacing = isSmallScreen ? 16.0 : 24.0;
    final double containerPadding = isSmallScreen ? 20.0 : isLargeScreen ? 32.0 : 24.0;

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
                        isSmallScreen ? 32.0 : 40.0,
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
                              _otpSent ? Icons.verified_user_rounded : Icons.lock_reset_rounded,
                              size: largeIconSize,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(height: largeSpacing),
                          Text(
                            _otpSent ? 'Verify OTP' : 'Forgot Password?',
                            style: TextStyle(
                              fontSize: largeTitleFontSize,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(height: mediumSpacing),
                          Text(
                            _otpSent
                                ? "Enter the 6-digit code sent to\n${_emailController.text}"
                                : "Don't worry! Enter your email and we'll send you an OTP to reset your password.",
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
                    if (!_otpSent) ...[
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
                                  onPressed: _isLoading ? null : _sendOTP,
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
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                              AppColors.white,
                                            ),
                                          ),
                                        )
                                      : Text(
                                          'Send OTP',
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
                      // OTP Input Form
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
                            // OTP Input Fields
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: List.generate(6, (index) {
                                return SizedBox(
                                  width: isSmallScreen ? 45.0 : 50.0,
                                  height: isSmallScreen ? 50.0 : 56.0,
                                  child: TextFormField(
                                    controller: _otpControllers[index],
                                    focusNode: _otpFocusNodes[index],
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    maxLength: 1,
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 20.0 : 24.0,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryNavy,
                                    ),
                                    decoration: InputDecoration(
                                      counterText: '',
                                      filled: true,
                                      fillColor: AppColors.lightGrey,
                                      border: OutlineInputBorder(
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
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    onChanged: (value) {
                                      if (value.isNotEmpty && index < 5) {
                                        _otpFocusNodes[index + 1].requestFocus();
                                      } else if (value.isEmpty && index > 0) {
                                        _otpFocusNodes[index - 1].requestFocus();
                                      }
                                    },
                                  ),
                                );
                              }),
                            ),
                            SizedBox(height: largeSpacing),

                            // Timer and Resend
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  size: isSmallScreen ? 16.0 : 18.0,
                                  color: _countdown > 0 
                                      ? AppColors.primaryNavy 
                                      : AppColors.mediumGrey,
                                ),
                                SizedBox(width: smallSpacing),
                                Text(
                                  _countdown > 0
                                      ? 'Resend OTP in ${_countdown}s'
                                      : 'OTP Expired',
                                  style: TextStyle(
                                    fontSize: bodyFontSize,
                                    color: _countdown > 0
                                        ? AppColors.primaryNavy
                                        : AppColors.error,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: xlargeSpacing),

                            // Verify Button
                            SizedBox(
                              width: double.infinity,
                              height: isSmallScreen ? 50.0 : 56.0,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _verifyOTP,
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
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            AppColors.white,
                                          ),
                                        ),
                                      )
                                    : Text(
                                        'Verify OTP',
                                        style: TextStyle(
                                          fontSize: buttonFontSize,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.white,
                                        ),
                                      ),
                              ),
                            ),
                            SizedBox(height: mediumSpacing),

                            // Action Buttons Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                TextButton.icon(
                                  onPressed: _changeEmail,
                                  icon: Icon(
                                    Icons.edit_outlined,
                                    size: isSmallScreen ? 16.0 : 18.0,
                                    color: AppColors.primaryNavy,
                                  ),
                                  label: Text(
                                    'Change Email',
                                    style: TextStyle(
                                      fontSize: bodyFontSize,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryNavy,
                                    ),
                                  ),
                                ),
                                Container(
                                  height: 20,
                                  width: 1,
                                  color: AppColors.mediumGrey,
                                ),
                                TextButton.icon(
                                  onPressed: _countdown == 0 && !_isLoading
                                      ? _resendOTP
                                      : null,
                                  icon: Icon(
                                    Icons.refresh,
                                    size: isSmallScreen ? 16.0 : 18.0,
                                    color: _countdown == 0
                                        ? AppColors.primaryNavy
                                        : AppColors.mediumGrey,
                                  ),
                                  label: Text(
                                    'Resend OTP',
                                    style: TextStyle(
                                      fontSize: bodyFontSize,
                                      fontWeight: FontWeight.w600,
                                      color: _countdown == 0
                                          ? AppColors.primaryNavy
                                          : AppColors.mediumGrey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: xlargeSpacing),

                    // Remember Password Section
                    if (!_otpSent)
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
                              _otpSent
                                  ? 'The OTP is valid for 60 seconds. If you don\'t receive it, check your spam folder or resend.'
                                  : 'The OTP will expire in 60 seconds. If you don\'t receive the email, check your spam folder.',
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