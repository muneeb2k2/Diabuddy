import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../const/AppColors.dart';
import '../const/api_constants.dart';
import '../controller/AuthController.dart';
import '../controller/HomeController.dart';
import 'BottomNavBarNavigation.dart';

class ForgotInChangePassword extends StatefulWidget {
  const ForgotInChangePassword({super.key});

  @override
  State<ForgotInChangePassword> createState() => _ForgotInChangePasswordScreenState();
}

class _ForgotInChangePasswordScreenState extends State<ForgotInChangePassword> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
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
  bool _showResetForm = false;
  String? _resetToken;
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _hasMinLength = false;
  bool _hasUppercase = false;
  bool _hasLowercase = false;
  bool _hasDigit = false;
  bool _hasSpecial = false;
  int _countdown = 60;
  Timer? _timer;

  @override
  void dispose() {
    emailController.dispose();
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
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final uri = Uri.parse(ApiConstants.sendForgotPasswordOTP());
    final body = {'email': emailController.text.trim()};
    try {
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));

      setState(() => _isLoading = false);

      print('[OTP-CLIENT] SEND Response: status=${resp.statusCode} body=${resp.body}');

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        setState(() => _otpSent = true);
        _startCountdown();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP sent to your email.'), backgroundColor: AppColors.success),
        );
        return;
      }

      final bodyJson = resp.body.isNotEmpty ? jsonDecode(resp.body) : {};
      if (resp.statusCode == 429) {
        final retry = bodyJson['retry_after_seconds'] ?? 60;
        final debugOtp = bodyJson['otp'];
        if (debugOtp != null) print('[OTP-CLIENT] Debug OTP (server returned cached): $debugOtp');
        setState(() {
          _countdown = retry;
        });
        _startCountdown();
        _showErrorSnackBar('OTP already sent. Retry in ${retry}s');
        return;
      }

      final err = bodyJson['error'] ?? bodyJson['message'] ?? 'Failed to send OTP';
      _showErrorSnackBar(err.toString());
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Network error: $e');
    }
  }

  Future<void> _resendOTP() async {
    if (_countdown > 0) return;
    setState(() => _isLoading = true);

    // Clear OTP fields locally (ready for new code)
    for (var controller in _otpControllers) {
      controller.clear();
    }

    final uri = Uri.parse(ApiConstants.sendForgotPasswordOTP());
    final body = {'email': emailController.text.trim()};
    try {
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));

      setState(() => _isLoading = false);

      print('[OTP-CLIENT] RESEND Response: status=${resp.statusCode} body=${resp.body}');

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        _startCountdown();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP resent successfully!'), backgroundColor: AppColors.success),
        );
        setState(() => _otpSent = true);
        return;
      }

      final bodyJson = resp.body.isNotEmpty ? jsonDecode(resp.body) : {};
      if (resp.statusCode == 429) {
        final retry = bodyJson['retry_after_seconds'] ?? 60;
        final debugOtp = bodyJson['otp'];
        if (debugOtp != null) print('[OTP-CLIENT] Debug OTP (server returned cached): $debugOtp');
        setState(() {
          _countdown = retry;
        });
        _startCountdown();
        _showErrorSnackBar('OTP already sent. Retry in ${retry}s');
        return;
      }

      final err = bodyJson['error'] ?? bodyJson['message'] ?? 'Failed to resend OTP';
      _showErrorSnackBar(err.toString());
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Network error: $e');
    }
  }

  Future<void> _verifyOTP() async {
    // Build OTP from individual fields and trim each box
    String otp = _otpControllers.map((c) => c.text.trim()).join();

    // Basic validation: length and digits only
    if (otp.length != 6 || !RegExp(r'^\d{6}$').hasMatch(otp)) {
      _showErrorSnackBar('Please enter a valid 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uri = Uri.parse(ApiConstants.verifyForgotPasswordOTP());
      final reqBody = {'email': emailController.text.trim(), 'otp': otp};
      print('[OTP-CLIENT] POST ${uri.toString()} body=${jsonEncode(reqBody)}');

      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode(reqBody),
      ).timeout(const Duration(seconds: 10));

      setState(() => _isLoading = false);

      print('[OTP-CLIENT] Response: status=${resp.statusCode} body=${resp.body}');

      if (resp.statusCode == 200) {
        final body = resp.body.isNotEmpty ? jsonDecode(resp.body) as Map<String, dynamic> : {};
        final token = body['token']?.toString();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(body['message'] ?? 'OTP verified'), backgroundColor: AppColors.success),
        );

        setState(() {
          _resetToken = token;
          _showResetForm = true;
        });
        return;
      }

      // Try to decode server message when non-200
      try {
        final body = resp.body.isNotEmpty ? jsonDecode(resp.body) as Map<String, dynamic> : {};
        final msg = body['error'] ?? body['message'] ?? 'Verification failed';
        _showErrorSnackBar(msg);
      } catch (_) {
        _showErrorSnackBar('Verification failed (status ${resp.statusCode})');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Network error: $e');
    }
  }

  void _checkPasswordStrength(String pw) {
    _hasMinLength = pw.length >= 8;
    _hasUppercase = pw.contains(RegExp(r'[A-Z]'));
    _hasLowercase = pw.contains(RegExp(r'[a-z]'));
    _hasDigit = pw.contains(RegExp(r'[0-9]'));
    _hasSpecial = pw.contains(RegExp(r'[^A-Za-z0-9]'));
    setState(() {});
  }

  Future<void> _submitNewPassword() async {
    final newPw = newPasswordController.text;
    final confirmPw = confirmPasswordController.text;
    if (newPw.isEmpty || confirmPw.isEmpty) {
      _showErrorSnackBar('Please fill both password fields');
      return;
    }
    if (newPw != confirmPw) {
      _showErrorSnackBar('Passwords do not match');
      return;
    }

    if (!(_hasMinLength && _hasUppercase && _hasLowercase && _hasDigit && _hasSpecial)) {
      _showErrorSnackBar('Password does not meet complexity requirements');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uri = Uri.parse(ApiConstants.resetPasswordWithOTP());
      final headers = {'Content-Type': 'application/json'};
      if (_resetToken != null && _resetToken!.isNotEmpty) {
        headers['Authorization'] = 'Bearer ${_resetToken!}';
      }

      final Map<String, dynamic> bodyMap = {
        'email': emailController.text.trim(),
        'newPassword': newPw,
        'confirmPassword': confirmPw,
      };
      if (_resetToken != null) bodyMap['token'] = _resetToken;

      final resp = await http.post(uri, headers: headers, body: jsonEncode(bodyMap)).timeout(const Duration(seconds: 10));

      setState(() => _isLoading = false);

      if (resp.statusCode == 200) {
        final body = resp.body.isNotEmpty ? jsonDecode(resp.body) as Map<String, dynamic> : {};
        final token = body['token']?.toString();
        final user = body['user'] is Map ? Map<String, dynamic>.from(body['user']) : null;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(body['message'] ?? 'Password changed successfully'), backgroundColor: AppColors.success),
        );

        try {
          final auth = Get.find<AuthController>();
          if (token != null && user != null) {
            await auth.saveSession(user, cookie: token);
          }
          try {
            final homeCtrl = Get.find<HomeController>();
            await homeCtrl.fetchMetricsData();
          } catch (_) {}
        } catch (_) {}

        // Navigate into main app
        Get.offAll(() => const BottomNavBarNavigation());
        return;
      }

      final msg = resp.body.isNotEmpty ? (jsonDecode(resp.body)['error'] ?? 'Failed to reset password') : 'Failed to reset password';
      _showErrorSnackBar(msg);
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Network error: $e');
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
          _otpSent ? 'Verify OTP' : 'Forgot Password',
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

                    // OTP Input, Reset Form or Email Input
                    if (_showResetForm)
                      _buildResetPasswordForm(screenWidth, screenHeight)
                    else if (_otpSent)
                      _buildOTPInput(screenWidth, screenHeight)
                    else
                      _buildEmailInput(screenWidth, screenHeight),

                    if (!_otpSent && !_showResetForm) ...[
                      SizedBox(height: screenHeight * 0.04),

                      // Send OTP Button
                      _buildSendOTPButton(screenWidth, screenHeight),
                    ] else if (!_showResetForm) ...[
                      SizedBox(height: screenHeight * 0.02),

                      // Timer Display
                      _buildTimerDisplay(screenWidth),

                      SizedBox(height: screenHeight * 0.03),

                      // Verify OTP Button
                      _buildVerifyOTPButton(screenWidth, screenHeight),

                      SizedBox(height: screenHeight * 0.02),

                      // Action Buttons (Change Email & Resend)
                      _buildActionButtons(screenWidth, screenHeight),
                    ] else ...[
                      SizedBox(height: screenHeight * 0.03),
                      _buildResetSubmitButton(screenWidth, screenHeight),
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
          _otpSent ? Icons.verified_user_rounded : Icons.lock_open_rounded,
          size: screenWidth * 0.12,
          color: AppColors.white,
        ),
      ),
    );
  }

  Widget _buildTitle(double screenWidth) {
    return Text(
      _otpSent ? 'Enter OTP Code' : 'Reset Your Password',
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
      _otpSent
          ? 'Enter the 6-digit code sent to\n${emailController.text}'
          : 'Enter your email address and we\'ll send you an OTP to reset your password.',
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
          final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
          if (!emailRegex.hasMatch(value)) {
            return 'Please enter a valid email address';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildOTPInput(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.05),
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
      child: Column(
        children: [
          Text(
            'Enter OTP',
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              fontWeight: FontWeight.w600,
              color: AppColors.darkGrey,
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(6, (index) {
              return SizedBox(
                width: screenWidth * 0.12,
                height: screenWidth * 0.14,
                child: TextFormField(
                  controller: _otpControllers[index],
                  focusNode: _otpFocusNodes[index],
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  style: TextStyle(
                    fontSize: screenWidth * 0.06,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryNavy,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.lightGrey,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.02),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.02),
                      borderSide: const BorderSide(
                        color: AppColors.primaryNavy,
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
        ],
      ),
    );
  }

  Widget _buildResetPasswordForm(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.05),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set New Password',
            style: TextStyle(
              fontSize: screenWidth * 0.045,
              fontWeight: FontWeight.w600,
              color: AppColors.darkGrey,
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
          TextFormField(
            controller: newPasswordController,
            obscureText: !_isPasswordVisible,
            onChanged: _checkPasswordStrength,
            decoration: InputDecoration(
              labelText: 'New Password',
              prefixIcon: Icon(Icons.lock_outline, color: AppColors.primaryNavy),
              suffixIcon: IconButton(
                icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility, color: AppColors.mediumGrey),
                onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
              ),
            ),
          ),
          SizedBox(height: screenHeight * 0.015),
          TextFormField(
            controller: confirmPasswordController,
            obscureText: !_isConfirmPasswordVisible,
            decoration: InputDecoration(
              labelText: 'Confirm New Password',
              prefixIcon: Icon(Icons.lock_outline, color: AppColors.primaryNavy),
              suffixIcon: IconButton(
                icon: Icon(_isConfirmPasswordVisible ? Icons.visibility_off : Icons.visibility, color: AppColors.mediumGrey),
                onPressed: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
              ),
            ),
          ),
          SizedBox(height: screenHeight * 0.02),

          // Strength indicators
          Container(
            padding: EdgeInsets.all(screenWidth * 0.035),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Password must contain:', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryNavy)),
                SizedBox(height: screenHeight * 0.01),
                _buildStrengthRow('At least 8 characters', _hasMinLength),
                _buildStrengthRow('Uppercase letter (A-Z)', _hasUppercase),
                _buildStrengthRow('Lowercase letter (a-z)', _hasLowercase),
                _buildStrengthRow('Number (0-9)', _hasDigit),
                _buildStrengthRow('Special character (!@#\$%)', _hasSpecial),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStrengthRow(String text, bool ok) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle : Icons.radio_button_unchecked, color: ok ? AppColors.success : AppColors.mediumGrey, size: 18),
          SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: ok ? AppColors.darkGrey : AppColors.mediumGrey))),
        ],
      ),
    );
  }

  Widget _buildResetSubmitButton(double screenWidth, double screenHeight) {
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
        onPressed: _isLoading ? null : _submitNewPassword,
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
                'Set New Password',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildTimerDisplay(double screenWidth) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenWidth * 0.025,
      ),
      decoration: BoxDecoration(
        color: _countdown > 0 ? AppColors.lightBlue : AppColors.lightGrey,
        borderRadius: BorderRadius.circular(screenWidth * 0.02),
        border: Border.all(
          color: _countdown > 0 
              ? AppColors.primarySkyBlue.withOpacity(0.3)
              : AppColors.error.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.timer_outlined,
            size: screenWidth * 0.05,
            color: _countdown > 0 ? AppColors.primaryNavy : AppColors.error,
          ),
          SizedBox(width: screenWidth * 0.02),
          Text(
            _countdown > 0
                ? 'Resend OTP in ${_countdown}s'
                : 'OTP Expired',
            style: TextStyle(
              fontSize: screenWidth * 0.038,
              color: _countdown > 0 ? AppColors.primaryNavy : AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSendOTPButton(double screenWidth, double screenHeight) {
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
        onPressed: _isLoading ? null : _sendOTP,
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
                'Send OTP',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildVerifyOTPButton(double screenWidth, double screenHeight) {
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
        onPressed: _isLoading ? null : _verifyOTP,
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
                'Verify OTP',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildActionButtons(double screenWidth, double screenHeight) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _changeEmail,
            icon: Icon(
              Icons.edit_outlined,
              color: AppColors.primaryNavy,
              size: screenWidth * 0.05,
            ),
            label: Text(
              'Change Email',
              style: TextStyle(
                fontSize: screenWidth * 0.035,
                color: AppColors.primaryNavy,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.015,
              ),
              side: const BorderSide(color: AppColors.primaryNavy, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
              ),
            ),
          ),
        ),
        SizedBox(width: screenWidth * 0.03),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _countdown == 0 && !_isLoading ? _resendOTP : null,
            icon: Icon(
              Icons.refresh_rounded,
              color: _countdown == 0 ? AppColors.white : AppColors.mediumGrey,
              size: screenWidth * 0.05,
            ),
            label: Text(
              'Resend OTP',
              style: TextStyle(
                fontSize: screenWidth * 0.035,
                color: _countdown == 0 ? AppColors.white : AppColors.mediumGrey,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.015,
              ),
              backgroundColor: _countdown == 0 
                  ? AppColors.primaryNavy 
                  : AppColors.lightGrey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
              ),
              elevation: 0,
            ),
          ),
        ),
      ],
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
                Icons.info_outline_rounded,
                size: screenWidth * 0.05,
                color: AppColors.primaryNavy,
              ),
              SizedBox(width: screenWidth * 0.02),
              Text(
                _otpSent ? 'OTP Information' : 'Need Help?',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryNavy,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          if (_otpSent) ...[
            Text(
              '• The OTP is valid for 60 seconds\n• Check your spam folder if not received\n• Use "Resend OTP" after timer expires',
              style: TextStyle(
                fontSize: screenWidth * 0.033,
                color: AppColors.darkGrey,
                height: 1.5,
              ),
            ),
          ] else ...[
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