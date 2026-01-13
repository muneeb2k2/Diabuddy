import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../controller/AuthController.dart';
import '../const/api_constants.dart';
import '../const/AppColors.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
        strengthColor = const Color.fromARGB(255, 6, 15, 9);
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
      final auth = Get.find<AuthController>();
      
      // FIXED: Ensure session is loaded before checking token
      await auth.init();
      
      final rawToken = auth.sessionCookie.value;
      final cleanToken = rawToken.replaceAll(RegExp(r'[\n\r\t]'), '').trim();

      if (cleanToken.isEmpty) {
        setState(() => _isLoading = false);
        
        // Check if user data exists but token is missing
        if (auth.username.value.isNotEmpty) {
          _showErrorSnackBar('Session token missing. Please try logging in again.');
        } else {
          _showErrorSnackBar('Your session has expired. Please log in again.');
        }
        
        // Navigate to login after a delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            auth.logout(); // This will clear session and navigate to login
          }
        });
        return;
      }

      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': cleanToken.startsWith('Bearer ') ? cleanToken : 'Bearer $cleanToken',
      };

      try {
        print('ChangePassword: Sending Token -> ${headers['Authorization']?.substring(0, 20)}...');
      } catch (_) {}

      final url = Uri.parse(ApiConstants.changePassword());
      final Map<String, dynamic> bodyMap = {
        'currentPassword': currentPasswordController.text,
        'newPassword': newPasswordController.text,
      };
      
      // Add token to body as fallback
      if (cleanToken.isNotEmpty && !cleanToken.contains('=')) {
        var tokenForBody = cleanToken.startsWith('Bearer ') 
            ? cleanToken.replaceFirst(RegExp(r'^Bearer\s+'), '') 
            : cleanToken;
        bodyMap['token'] = tokenForBody;
      }
      
      final body = jsonEncode(bodyMap);

      final response = await http.post(url, headers: headers, body: body)
          .timeout(const Duration(seconds: 10));

      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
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
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) Navigator.pop(context);
        });
        return;
      }

      // Handle error responses
      String message = 'Failed to change password';
      try {
        final Map<String, dynamic> bodyJson = jsonDecode(response.body);
        if (bodyJson.containsKey('error')) {
          message = bodyJson['error'].toString();
        } else if (bodyJson.containsKey('detail')) {
          message = bodyJson['detail'].toString();
        } else if (bodyJson.containsKey('message')) {
          message = bodyJson['message'].toString();
        }
      } catch (_) {}

      if (response.statusCode == 401) {
        // Only force logout for 401 if the response indicates an auth/token problem
        final lower = message.toLowerCase();
        final authErrorKeywords = ['expired', 'token', 'authorization', 'credentials', 'invalid', 'login', 'unauth'];
        final shouldLogout = authErrorKeywords.any((k) => lower.contains(k));

        if (shouldLogout) {
          message = message.isNotEmpty ? message : 'Unauthorized. Please login again.';
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              auth.logout();
            }
          });
        } else {
          // It's likely a domain-specific error (e.g., incorrect current password).
          // Do not logout; just show the message to the user.
          // Keep the message as-is.
        }
      }

      _showErrorSnackBar(message);
    } catch (e) {
      setState(() => _isLoading = false);
      print('Change password error: $e');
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
        actions: [
          IconButton(
            tooltip: 'Auth debug',
            icon: Icon(Icons.bug_report_outlined, color: AppColors.white, size: screenWidth * 0.06),
            onPressed: _showAuthDebugDialog,
          ),
        ],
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

  Future<void> _showAuthDebugDialog() async {
    final auth = Get.find<AuthController>();
    final raw = auth.sessionCookie.value;
    final masked = raw.isEmpty ? '<empty>' : (raw.length <= 8 ? '${raw[0]}***' : '${raw.substring(0,4)}...${raw.substring(raw.length-4)}');

    // Read persisted prefs for deeper debugging
    String persistedToken = '<none>';
    bool loggedOutFlag = false;
    int loginTs = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      persistedToken = prefs.getString('diary_session_cookie') ?? '<none>';
      loggedOutFlag = prefs.getBool('diary_logged_out') ?? false;
      loginTs = prefs.getInt('diary_login_time') ?? 0;
      // ignore: avoid_print
      print('Auth Debug -> in-memory token: $raw');
      // ignore: avoid_print
      print('Auth Debug -> persisted token: $persistedToken');
      // ignore: avoid_print
      print('Auth Debug -> logged_out flag: $loggedOutFlag, loginTs: $loginTs');
    } catch (e) {
      // ignore: avoid_print
      print('Auth Debug read prefs error: $e');
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Auth Debug'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Stored sessionCookie (masked):'),
            const SizedBox(height: 8),
            SelectableText(masked),
            const SizedBox(height: 12),
            Text('Persisted sessionCookie (masked):'),
            const SizedBox(height: 8),
            SelectableText(persistedToken == '<none>' ? persistedToken : (persistedToken.length <= 8 ? '${persistedToken[0]}***' : '${persistedToken.substring(0,4)}...${persistedToken.substring(persistedToken.length-4)}')),
            const SizedBox(height: 12),
            Text('Logged out flag: $loggedOutFlag'),
            const SizedBox(height: 4),
            Text('Login timestamp: ${loginTs == 0 ? '<none>' : DateTime.fromMillisecondsSinceEpoch(loginTs).toIso8601String()}'),
            const SizedBox(height: 12),
            Text('You can run a quick auth test against the change-password endpoint.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _testAuthHeader();
            },
            child: const Text('Run Test'),
          ),
        ],
      ),
    );
  }

  Future<void> _testAuthHeader() async {
    final auth = Get.find<AuthController>();
    final rawToken = auth.sessionCookie.value;
    final cleanToken = rawToken.replaceAll(RegExp(r'[\n\r\t]'), '').trim();

    if (cleanToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No token stored')));
      return;
    }

    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Authorization': cleanToken.startsWith('Bearer ') ? cleanToken : 'Bearer $cleanToken',
    };

    try {
      // ignore: avoid_print
      print('Auth test -> Authorization: ${headers['Authorization']}');
    } catch (_) {}

    final url = Uri.parse(ApiConstants.changePassword());
    final body = jsonEncode({'currentPassword': 'x', 'newPassword': 'Xx@123456'});

    try {
      // ignore: avoid_print
      print('Auth test -> headers: ${headers.toString()}');
      final resp = await http.post(url, headers: headers, body: body).timeout(const Duration(seconds: 8));
      // ignore: avoid_print
      print('Auth test response: status=${resp.statusCode}, body=${resp.body}');
      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Auth test succeeded (200)')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Auth test failed: ${resp.statusCode}')));
      }
    } catch (e) {
      // ignore: avoid_print
      print('Auth test error: $e');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Auth test error (see console)')));
    }
  }

  Future<void> _debugTokenState() async {
    final auth = Get.find<AuthController>();
    final prefs = await SharedPreferences.getInstance();
    
    print('=== TOKEN DEBUG ===');
    print('In-memory token: ${auth.sessionCookie.value.isEmpty ? "EMPTY" : "EXISTS (${auth.sessionCookie.value.length} chars)"}');
    print('Persisted token: ${prefs.getString('diary_session_cookie') ?? "NONE"}');
    print('Username: ${auth.username.value}');
    print('Login timestamp: ${prefs.getInt('diary_login_time')}');
    print('Logged out flag: ${prefs.getBool('diary_logged_out')}');
    print('==================');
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