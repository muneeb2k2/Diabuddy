// Responsive Login Screen with MediaQuery - FIXED VERSION

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../controller/AuthController.dart';
import '../const/api_constants.dart';

import '../const/AppColors.dart';
import 'BottomNavBarNavigation.dart';
import 'ForgotPasswordScreen.dart';
import 'SignUpScreen.dart';
import 'ContactSupportScreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: '');
  final _passwordController = TextEditingController(text: '');
  bool _isPasswordVisible = false;
  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final url = Uri.parse(ApiConstants.userLogin());
      final payload = {
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
      };

      try {
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        );

        setState(() => _isLoading = false);

        // Require explicit 200 OK and a 'user' object in response to consider login successful
        final bodyText = response.body;
        if (response.statusCode == 200) {
          final body = jsonDecode(bodyText);
          if (body is Map && body['user'] is Map) {
            final user = Map<String, dynamic>.from(body['user']);

            // Save user to AuthController so other screens can display name/email
            try {
              final auth = Get.find<AuthController>();
              auth.setUserFromMap(user);
            } catch (_) {}

            // Capture session cookie or token from response headers or body
            try {
              final auth = Get.find<AuthController>();
              // Prefer Set-Cookie header
              final setCookie = response.headers['set-cookie'];
              if (setCookie != null && setCookie.trim().isNotEmpty) {
                auth.sessionCookie.value = setCookie;
                // ignore: avoid_print
                print('Login: captured Set-Cookie -> $setCookie');
              } else {
                // Fallback: check common token keys in JSON body
                final tokenKeys = ['token', 'access', 'auth_token', 'session', 'jwt'];
                String? found;
                for (final k in tokenKeys) {
                  if (body[k] != null) {
                    found = body[k].toString();
                    break;
                  }
                  // also check nested 'auth' or 'data'
                  if (body['auth'] is Map && body['auth'][k] != null) {
                    found = body['auth'][k].toString();
                    break;
                  }
                  if (body['data'] is Map && body['data'][k] != null) {
                    found = body['data'][k].toString();
                    break;
                  }
                }
                if (found != null && found.trim().isNotEmpty) {
                  // If it's likely a bearer token, store as-is or prefix with Bearer
                  if (found.startsWith('Bearer ')) {
                    auth.sessionCookie.value = found;
                  } else if (found.contains('.') || found.length > 40) {
                    auth.sessionCookie.value = 'Bearer $found';
                  } else {
                    // otherwise store raw value; later requests will try to treat it as cookie or token
                    auth.sessionCookie.value = found;
                  }
                  // ignore: avoid_print
                  print('Login: captured token -> ${auth.sessionCookie.value}');
                }
              }
            } catch (_) {}

            // Persist session (user + cookie) for short-lived session window
            try {
              final auth = Get.find<AuthController>();
              // Save user map and cookie to shared preferences so a refresh can restore
              auth.saveSession(user, cookie: auth.sessionCookie.value.trim().isNotEmpty ? auth.sessionCookie.value : null);
            } catch (_) {}

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Login successful!'),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
              ),
            );

            Get.offAll(() => const BottomNavBarNavigation(),
                transition: Transition.rightToLeftWithFade,
                duration: const Duration(milliseconds: 500));
            return;
          }

          // If body doesn't contain expected user object, treat as failure
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Login failed: invalid server response'),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        } else if (response.statusCode == 401) {
          // Unauthorized - show backend message if available
          String message = 'Invalid credentials';
          try {
            final body = jsonDecode(bodyText);
            if (body is Map && body['error'] != null) {
              message = body['error'].toString();
            } else if (body is Map && body['detail'] != null) message = body['detail'].toString();
          } catch (_) {}

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        } else {
          // Try to extract error message from backend
          String message = 'Login failed';
          try {
            final body = jsonDecode(response.body);
            if (body is Map && body['error'] != null) {
              message = body['error'].toString();
            } else if (body is Map && body['detail'] != null) message = body['detail'].toString();
          } catch (_) {}

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Network error: ${e.toString()}'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // Calculate responsive padding (6% of screen width, clamped)
    final horizontalPadding = (screenWidth * 0.06).clamp(20.0, 40.0);

    // Calculate scale factor based on standard width of 375 (iPhone standard)
    final scaleFactor = screenWidth / 375;

    // Determine if device is a tablet
    final isTablet = screenWidth > 600;

    // Maximum width for content on tablets
    final maxContentWidth = isTablet ? 500.0 : screenWidth;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: maxContentWidth,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Top Section with Gradient
                  Container(
                    height: (screenHeight * 0.28).clamp(180.0, 250.0),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular((screenWidth * 0.1).clamp(30.0, 50.0)),
                        bottomRight: Radius.circular((screenWidth * 0.1).clamp(30.0, 50.0)),
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // App Icon/Logo
                          Container(
                            padding: EdgeInsets.all((screenWidth * 0.05).clamp(15.0, 25.0)),
                            decoration: BoxDecoration(
                              color: AppColors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.favorite_border,
                              size: (screenWidth * 0.15).clamp(45.0, 70.0),
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(height: (screenHeight * 0.02).clamp(12.0, 20.0)),
                          Text(
                            'DiaBuddy',
                            style: TextStyle(
                              fontSize: (32 * scaleFactor).clamp(28.0, 38.0),
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                              letterSpacing: 1.2,
                            ),
                          ),
                          SizedBox(height: (screenHeight * 0.008).clamp(4.0, 8.0)),
                          Text(
                            'Your Diabetes Care Companion',
                            style: TextStyle(
                              fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                              color: AppColors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Login Form Section
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: (screenHeight * 0.03).clamp(15.0, 30.0),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: (screenHeight * 0.02).clamp(10.0, 20.0)),

                          // Welcome Text
                          Text(
                            'Welcome Back!',
                            style: TextStyle(
                              fontSize: (26 * scaleFactor).clamp(22.0, 32.0),
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                          SizedBox(height: (screenHeight * 0.008).clamp(4.0, 8.0)),
                          Text(
                            'Log in to continue tracking your health',
                            style: TextStyle(
                              fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                              color: AppColors.mediumGrey,
                            ),
                          ),
                          SizedBox(height: (screenHeight * 0.03).clamp(15.0, 30.0)),

                          // Email Field
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: TextStyle(
                              fontSize: (15 * scaleFactor).clamp(13.0, 17.0),
                            ),
                            decoration: InputDecoration(
                              labelText: 'Email',
                              labelStyle: TextStyle(
                                fontSize: (15 * scaleFactor).clamp(13.0, 17.0),
                              ),
                              prefixIcon: Icon(
                                Icons.email_outlined,
                                color: AppColors.primaryNavy,
                                size: (22 * scaleFactor).clamp(20.0, 26.0),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular((screenWidth * 0.03).clamp(10.0, 15.0)),
                                borderSide: BorderSide(color: AppColors.lightGrey),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular((screenWidth * 0.03).clamp(10.0, 15.0)),
                                borderSide: BorderSide(color: AppColors.lightGrey),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular((screenWidth * 0.03).clamp(10.0, 15.0)),
                                borderSide: BorderSide(
                                  color: AppColors.primaryNavy,
                                  width: 2,
                                ),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: (screenWidth * 0.04).clamp(12.0, 20.0),
                                vertical: (screenHeight * 0.02).clamp(12.0, 20.0),
                              ),
                              filled: true,
                              fillColor: AppColors.lightBlue,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!value.contains('@')) {
                                return 'Please enter a valid email';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: (screenHeight * 0.02).clamp(12.0, 20.0)),

                          // Password Field
                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            style: TextStyle(
                              fontSize: (15 * scaleFactor).clamp(13.0, 17.0),
                            ),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              labelStyle: TextStyle(
                                fontSize: (15 * scaleFactor).clamp(13.0, 17.0),
                              ),
                              prefixIcon: Icon(
                                Icons.lock_outline,
                                color: AppColors.primaryNavy,
                                size: (22 * scaleFactor).clamp(20.0, 26.0),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppColors.mediumGrey,
                                  size: (22 * scaleFactor).clamp(20.0, 26.0),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular((screenWidth * 0.03).clamp(10.0, 15.0)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular((screenWidth * 0.03).clamp(10.0, 15.0)),
                                borderSide: BorderSide(color: AppColors.lightGrey),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular((screenWidth * 0.03).clamp(10.0, 15.0)),
                                borderSide: BorderSide(
                                  color: AppColors.primaryNavy,
                                  width: 2,
                                ),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: (screenWidth * 0.04).clamp(12.0, 20.0),
                                vertical: (screenHeight * 0.02).clamp(12.0, 20.0),
                              ),
                              filled: true,
                              fillColor: AppColors.lightBlue,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: (screenHeight * 0.015).clamp(8.0, 15.0)),

                          // Remember Me & Forgot Password Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  SizedBox(
                                    height: (20 * scaleFactor).clamp(18.0, 24.0),
                                    width: (20 * scaleFactor).clamp(18.0, 24.0),
                                    child: Checkbox(
                                      value: _rememberMe,
                                      onChanged: (value) {
                                        setState(() {
                                          _rememberMe = value ?? false;
                                        });
                                      },
                                      activeColor: AppColors.primaryNavy,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: (screenWidth * 0.02).clamp(6.0, 10.0)),
                                  Text(
                                    'Remember me',
                                    style: TextStyle(
                                      color: AppColors.darkGrey,
                                      fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
                                    ),
                                  ),
                                ],
                              ),
                              TextButton(
                                onPressed: () {
                                  Get.to(
                                        () => ForgotPasswordScreen(),
                                    transition: Transition.rightToLeft,
                                  );
                                },
                                child: Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: AppColors.primaryNavy,
                                    fontWeight: FontWeight.w600,
                                    fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: (screenHeight * 0.025).clamp(15.0, 25.0)),

                          // Login Button
                          ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryNavy,
                              foregroundColor: AppColors.white,
                              padding: EdgeInsets.symmetric(
                                vertical: (screenHeight * 0.02).clamp(14.0, 20.0),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular((screenWidth * 0.03).clamp(10.0, 15.0)),
                              ),
                              elevation: 2,
                            ),
                            child: _isLoading
                                ? SizedBox(
                              height: (20 * scaleFactor).clamp(18.0, 24.0),
                              width: (20 * scaleFactor).clamp(18.0, 24.0),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.white,
                                ),
                              ),
                            )
                                : Text(
                              'Log In',
                              style: TextStyle(
                                fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(height: (screenHeight * 0.025).clamp(15.0, 25.0)),

                          // OR Divider
                          Row(
                            children: [
                              Expanded(
                                child: Divider(color: AppColors.mediumGrey),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: (screenWidth * 0.04).clamp(12.0, 20.0),
                                ),
                                child: Text(
                                  'OR',
                                  style: TextStyle(
                                    color: AppColors.mediumGrey,
                                    fontWeight: FontWeight.w500,
                                    fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(color: AppColors.mediumGrey),
                              ),
                            ],
                          ),
                          SizedBox(height: (screenHeight * 0.025).clamp(15.0, 25.0)),

                          // Sign Up Button
                          OutlinedButton(
                            onPressed: () {
                              Get.to(
                                    () => SignUpScreen(),
                                transition: Transition.rightToLeft,
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryNavy,
                              side: BorderSide(
                                color: AppColors.primaryNavy,
                                width: 2,
                              ),
                              padding: EdgeInsets.symmetric(
                                vertical: (screenHeight * 0.02).clamp(14.0, 20.0),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular((screenWidth * 0.03).clamp(10.0, 15.0)),
                              ),
                            ),
                            child: Text(
                              'Create New Account',
                              style: TextStyle(
                                fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(height: (screenHeight * 0.025).clamp(15.0, 25.0)),

                          // Support Text
                          Center(
                            child: TextButton.icon(
                              onPressed: () {
                                Get.to(
                                      () => const ContactSupportScreen(),
                                  transition: Transition.rightToLeft,
                                );
                              },
                              icon: Icon(
                                Icons.help_outline,
                                size: (18 * scaleFactor).clamp(16.0, 22.0),
                                color: AppColors.mediumGrey,
                              ),
                              label: Text(
                                'Need help? Contact Support',
                                style: TextStyle(
                                  color: AppColors.mediumGrey,
                                  fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}