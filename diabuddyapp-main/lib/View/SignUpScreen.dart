import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../const/AppColors.dart';
import '../controller/SignUpController.dart';
import '../Widgets/SignUpWidgets.dart';
import 'LoginScreen.dart';
import 'PrivacyPolicySignUpScreen.dart';
import 'TermsConditionsScreen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final SignUpController controller = Get.put(SignUpController());
  final PageController _pageController = PageController();

  // Controllers for text fields
  final _usernameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _dobController = TextEditingController();
  final _weightKgController = TextEditingController();
  final _weightLbsController = TextEditingController();
  final _heightCmController = TextEditingController();
  final _heightFtController = TextEditingController();
  final _heightInController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _phoneController.text = '+92';
    _setupTextControllers();
  }

  void _setupTextControllers() {
    // Weight conversion listeners - FIXED
    _weightKgController.addListener(() {
      if (!controller.isUpdatingWeight) {
        controller.isUpdatingWeight = true;
        final text = _weightKgController.text;

        if (text.isEmpty) {
          controller.signUpData.weightKg = null;
          controller.signUpData.weightLbs = null;
          _weightLbsController.clear();
        } else {
          controller.convertWeightKgToLbs(text);
          if (controller.signUpData.weightLbs != null) {
            _weightLbsController.text = controller.signUpData.weightLbs!.toStringAsFixed(2);
          }
        }

        controller.isUpdatingWeight = false;
      }
    });

    _weightLbsController.addListener(() {
      if (!controller.isUpdatingWeight) {
        controller.isUpdatingWeight = true;
        final text = _weightLbsController.text;

        if (text.isEmpty) {
          controller.signUpData.weightKg = null;
          controller.signUpData.weightLbs = null;
          _weightKgController.clear();
        } else {
          controller.convertWeightLbsToKg(text);
          if (controller.signUpData.weightKg != null) {
            _weightKgController.text = controller.signUpData.weightKg!.toStringAsFixed(2);
          }
        }

        controller.isUpdatingWeight = false;
      }
    });

    // Height conversion listeners - FIXED
    _heightCmController.addListener(() {
      if (!controller.isUpdatingHeight) {
        controller.isUpdatingHeight = true;
        final text = _heightCmController.text;

        if (text.isEmpty) {
          controller.signUpData.heightCm = null;
          controller.signUpData.heightFt = null;
          controller.signUpData.heightIn = null;
          _heightFtController.clear();
          _heightInController.clear();
        } else {
          controller.convertHeightCmToFeetInches(text);
          if (controller.signUpData.heightFt != null) {
            _heightFtController.text = controller.signUpData.heightFt!.toStringAsFixed(0);
          }
          if (controller.signUpData.heightIn != null) {
            _heightInController.text = controller.signUpData.heightIn!.toStringAsFixed(1);
          }
        }

        controller.isUpdatingHeight = false;
      }
    });

    _heightFtController.addListener(() {
      if (!controller.isUpdatingHeight) {
        _updateHeightFromFeetInches();
      }
    });

    _heightInController.addListener(() {
      if (!controller.isUpdatingHeight) {
        _updateHeightFromFeetInches();
      }
    });

    // Password validation listeners
    _passwordController.addListener(() {
      controller.checkPasswordStrength(_passwordController.text);
      controller.signUpData.password = _passwordController.text;
      controller.passwordText.value = _passwordController.text; // keep observable in sync
    });

    _emailController.addListener(() {
      controller.validateEmail(_emailController.text);
      controller.signUpData.email = _emailController.text;
    });

    _confirmPasswordController.addListener(() {
      controller.checkPasswordMatch(_confirmPasswordController.text);
      controller.signUpData.confirmPassword = _confirmPasswordController.text;
      controller.confirmPasswordText.value = _confirmPasswordController.text; // keep observable in sync
    });
  }

  void _updateHeightFromFeetInches() {
    controller.isUpdatingHeight = true;

    final ftText = _heightFtController.text;
    final inText = _heightInController.text;

    if (ftText.isEmpty && inText.isEmpty) {
      controller.signUpData.heightCm = null;
      controller.signUpData.heightFt = null;
      controller.signUpData.heightIn = null;
      _heightCmController.clear();
    } else {
      controller.convertHeightFeetInchesToCm(ftText, inText);
      if (controller.signUpData.heightCm != null) {
        _heightCmController.text = controller.signUpData.heightCm!.toStringAsFixed(1);
      }
    }

    controller.isUpdatingHeight = false;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _fullNameController.dispose();
    _fatherNameController.dispose();
    _dobController.dispose();
    _weightKgController.dispose();
    _weightLbsController.dispose();
    _heightCmController.dispose();
    _heightFtController.dispose();
    _heightInController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryNavy,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.darkGrey,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = "${picked.day}/${picked.month}/${picked.year}";
        controller.signUpData.dateOfBirth = picked;
      });
    }
  }

  void _nextStep() {
    if (controller.currentStep.value == 0) {
      // Validate Step 1
      final usernameError = _usernameController.text.isEmpty
          ? 'Username is required'
          : null;
      final fullNameError = controller.validateName(
          _fullNameController.text, 'Full name');
      final fatherNameError = controller.validateName(
          _fatherNameController.text, 'Father\'s name');
      final dobError = _dobController.text.isEmpty
          ? 'Date of birth is required'
          : null;

      if (usernameError != null || fullNameError != null ||
          fatherNameError != null || dobError != null) {
        _showErrorSnackBar(
            usernameError ?? fullNameError ?? fatherNameError ?? dobError ??
                'Please fill all required fields correctly');
        return;
      }
    } else if (controller.currentStep.value == 1) {
      // Validate Step 2
      if (_weightKgController.text.isEmpty ||
          _heightCmController.text.isEmpty) {
        _showErrorSnackBar('Please fill weight and height fields');
        return;
      }

      final phoneError = controller.validatePhone(_phoneController.text);
      if (phoneError != null) {
        _showErrorSnackBar(phoneError);
        return;
      }
    } else if (controller.currentStep.value == 2) {
      // Validate Step 3
      final emailError = controller.validateEmailField(_emailController.text);
      if (emailError != null) {
        _showErrorSnackBar(emailError);
        return;
      }

      if (_passwordController.text.isEmpty) {
        _showErrorSnackBar('Password is required');
        return;
      }

      if (!controller.isPasswordValid) {
        _showErrorSnackBar('Password does not meet all requirements');
        return;
      }

      if (_confirmPasswordController.text.isEmpty) {
        _showErrorSnackBar('Please confirm your password');
        return;
      }

      if (_passwordController.text != _confirmPasswordController.text) {
        _showErrorSnackBar('Passwords do not match');
        return;
      }

      if (!controller.signUpData.agreeToTerms) {
        _showErrorSnackBar('Please agree to terms and conditions');
        return;
      }
    }

    if (controller.currentStep.value < 2) {
      controller.nextStep();
      _pageController.animateToPage(
        controller.currentStep.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (controller.currentStep.value > 0) {
      controller.previousStep();
      _pageController.animateToPage(
        controller.currentStep.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _navigateToTermsAndConditions() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TermsConditionsScreen()),
    );
  }

  void _navigateToPrivacyPolicy() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PrivacyPolicySignUpScreen()),
    );
  }

  Future<void> _handleSignUp() async {
    if (!controller.canCreateAccount) {
      _showErrorSnackBar('Please complete all required fields correctly');
      return;
    }

    controller.isLoading.value = true;

    final result = await controller.createAccount();

    controller.isLoading.value = false;

    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Account created successfully!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Get.to(() => const LoginScreen(), transition: Transition.rightToLeftWithFade);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to create account'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Create Account',
          style: TextStyle(
            color: AppColors.white,
            fontSize: (20 * (screenWidth / 375)).clamp(18.0, 22.0),
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Progress Indicator
          _buildProgressIndicator(context),

          // Form Content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildPersonalInfoStep(context, screenWidth, screenHeight),
                _buildHealthInfoStep(context, screenWidth, screenHeight),
                _buildSecurityStep(context, screenWidth, screenHeight),
              ],
            ),
          ),

          // Navigation Buttons
          _buildNavigationButtons(context, screenWidth, screenHeight),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: screenHeight * 0.025,
        horizontal: screenWidth * 0.06,
      ),
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Obx(() => Row(
        children: [
          StepIndicator(
            currentStep: controller.currentStep.value,
            step: 0,
            label: 'Personal',
            icon: Icons.person,
          ),
          _buildStepLine(context, 0),
          StepIndicator(
            currentStep: controller.currentStep.value,
            step: 1,
            label: 'Health',
            icon: Icons.favorite,
          ),
          _buildStepLine(context, 1),
          StepIndicator(
            currentStep: controller.currentStep.value,
            step: 2,
            label: 'Security',
            icon: Icons.lock,
          ),
        ],
      )),
    );
  }

  Widget _buildStepLine(BuildContext context, int step) {
    final screenWidth = MediaQuery.of(context).size.width;
    

    return Obx(() {
      final isActive = controller.currentStep.value > step;

      return Expanded(
        child: Container(
          height: 2,
          margin: EdgeInsets.only(
            bottom: screenWidth * 0.08,
            left: screenWidth * 0.02,
            right: screenWidth * 0.02,
          ),
          color: isActive ? AppColors.white : AppColors.white.withOpacity(0.3),
        ),
      );
    });
  }

  Widget _buildPersonalInfoStep(BuildContext context, double screenWidth, double screenHeight) {
    final scaleFactor = screenWidth / 375;

    return SingleChildScrollView(
      padding: EdgeInsets.all(screenWidth * 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Information',
            style: TextStyle(
              fontSize: (24 * scaleFactor).clamp(20.0, 28.0),
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            'Let\'s get to know you better',
            style: TextStyle(
              fontSize: (15 * scaleFactor).clamp(13.0, 17.0),
              color: AppColors.mediumGrey,
            ),
          ),
          SizedBox(height: screenHeight * 0.03),

          CustomTextField(
            controller: _usernameController,
            label: 'Username',
            hint: 'Choose a unique username',
            icon: Icons.account_circle_outlined,
            onChanged: (value) => controller.signUpData.username = value,
          ),
          SizedBox(height: screenHeight * 0.02),

          CustomTextField(
            controller: _fullNameController,
            label: 'Full Name',
            hint: 'Enter your full name',
            icon: Icons.person_outline,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z\s.'-]")),
            ],
            onChanged: (value) => controller.signUpData.fullName = value,
          ),
          SizedBox(height: screenHeight * 0.02),

          CustomTextField(
            controller: _fatherNameController,
            label: 'Father\'s Name',
            hint: 'Enter father\'s name',
            icon: Icons.family_restroom,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z\s.'-]")),
            ],
            onChanged: (value) => controller.signUpData.fatherName = value,
          ),
          SizedBox(height: screenHeight * 0.02),

          GestureDetector(
            onTap: () => _selectDate(context),
            child: AbsorbPointer(
              child: CustomTextField(
                controller: _dobController,
                label: 'Date of Birth',
                hint: 'DD/MM/YYYY',
                icon: Icons.calendar_today_outlined,
                suffixIcon: Icons.arrow_drop_down,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthInfoStep(BuildContext context, double screenWidth, double screenHeight) {
    final scaleFactor = screenWidth / 375;

    return SingleChildScrollView(
      padding: EdgeInsets.all(screenWidth * 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Health Information',
            style: TextStyle(
              fontSize: (24 * scaleFactor).clamp(20.0, 28.0),
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            'Help us personalize your experience',
            style: TextStyle(
              fontSize: (15 * scaleFactor).clamp(13.0, 17.0),
              color: AppColors.mediumGrey,
            ),
          ),
          SizedBox(height: screenHeight * 0.03),

          // Weight Section
          Text(
            'Weight',
            style: TextStyle(
              fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
              fontWeight: FontWeight.w600,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _weightKgController,
                  label: 'Kilograms (KG)',
                  hint: 'e.g., 70',
                  icon: Icons.monitor_weight_outlined,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: CustomTextField(
                  controller: _weightLbsController,
                  label: 'Pounds (LBS)',
                  hint: 'e.g., 154',
                  icon: Icons.monitor_weight_outlined,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.03),

          // Height Section
          Text(
            'Height',
            style: TextStyle(
              fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
              fontWeight: FontWeight.w600,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _heightCmController,
                  label: 'Centimeters (CM)',
                  hint: 'e.g., 170',
                  icon: Icons.height,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,1}')),
                  ],
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomTextField(
                                controller: _heightFtController,
                                label: 'Feet',
                                hint: '5',
                                icon: Icons.straighten,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(1),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.02),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomTextField(
                                controller: _heightInController,
                                label: 'Inches',
                                hint: '7',
                                icon: Icons.straighten,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,1}')),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.03),

          CustomTextField(
            controller: _phoneController,
            label: 'Phone Number',
            hint: '+92XXXXXXXXXX',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d+]')),
              LengthLimitingTextInputFormatter(13),
            ],
            onChanged: (value) => controller.signUpData.phone = value,
          ),

          SizedBox(height: screenHeight * 0.03),

          Container(
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color: AppColors.pastelMint.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.pastelMint),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppColors.success,
                  size: (24 * scaleFactor).clamp(20.0, 28.0),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Text(
                    'This information helps us provide better health tracking and recommendations.',
                    style: TextStyle(
                      fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
                      color: AppColors.darkGrey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Replace the _buildSecurityStep method in your SignUpScreen with this fixed version:

  // COMPLETE FIX - Replace the entire _buildSecurityStep method in SignUpScreen

  // COMPLETE FIX - Replace the entire _buildSecurityStep method in SignUpScreen

  Widget _buildSecurityStep(BuildContext context, double screenWidth, double screenHeight) {
    final scaleFactor = screenWidth / 375;

    return SingleChildScrollView(
      padding: EdgeInsets.all(screenWidth * 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Security Setup',
            style: TextStyle(
              fontSize: (24 * scaleFactor).clamp(20.0, 28.0),
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            'Secure your account with a strong password',
            style: TextStyle(
              fontSize: (15 * scaleFactor).clamp(13.0, 17.0),
              color: AppColors.mediumGrey,
            ),
          ),
          SizedBox(height: screenHeight * 0.03),

          // Email field with real-time validation
          Obx(() => CustomTextField(
            controller: _emailController,
            label: 'Email Address',
            hint: 'your.email@example.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            errorText: controller.emailError.value.isEmpty
                ? null
                : controller.emailError.value,
          )),
          SizedBox(height: screenHeight * 0.02),

          Obx(() => CustomTextField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Create a strong password',
            icon: Icons.lock_outline,
            obscureText: !controller.isPasswordVisible.value,
            suffixIcon: controller.isPasswordVisible.value
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            onSuffixIconTap: () {
              controller.isPasswordVisible.value = !controller.isPasswordVisible.value;
            },
          )),
          SizedBox(height: screenHeight * 0.02),

          // Password Requirements Indicator - ensure we access observables
          Obx(() {
            // Access observables first so Obx registers dependencies
            final pwd       = controller.passwordText.value;
            final hasMin = controller.hasMinLength.value;
            final hasUpper = controller.hasUppercase.value;
            final hasLower = controller.hasLowercase.value;
            final hasDigit = controller.hasDigit.value;
            final hasSpecial = controller.hasSpecialChar.value;

            // if password is empty, hide the box
            if (pwd.isEmpty) {
              return const SizedBox.shrink();
            }
            
            // If password is empty and no requirement flags are true, hide the box
            if (_passwordController.text.isEmpty &&
                !hasMin && !hasUpper && !hasLower && !hasDigit && !hasSpecial) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: EdgeInsets.only(bottom: screenHeight * 0.02),
              child: Container(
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
                    _buildRequirement('At least 8 characters', hasMin, scaleFactor),
                    _buildRequirement('One uppercase letter (A-Z)', hasUpper, scaleFactor),
                    _buildRequirement('One lowercase letter (a-z)', hasLower, scaleFactor),
                    _buildRequirement('One number (0-9)', hasDigit, scaleFactor),
                    _buildRequirement('One special character (!@#\$%)', hasSpecial, scaleFactor),
                  ],
                ),
              ),
            );
          }),

          // Confirm Password with real-time validation
          Obx(() => CustomTextField(
            controller: _confirmPasswordController,
            label: 'Confirm Password',
            hint: 'Re-enter your password',
            icon: Icons.lock_outline,
            obscureText: !controller.isConfirmPasswordVisible.value,
            suffixIcon: controller.isConfirmPasswordVisible.value
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            onSuffixIconTap: () {
              controller.isConfirmPasswordVisible.value = !controller.isConfirmPasswordVisible.value;
            },
          )),

          // Password match validation messages
          Obx(() {
            if (controller.passwordMatchError.value.isNotEmpty &&
                _confirmPasswordController.text.isNotEmpty) {
              return Padding(
                padding: EdgeInsets.only(top: 6, left: screenWidth * 0.04),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: (14 * scaleFactor).clamp(12.0, 16.0),
                      color: AppColors.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      controller.passwordMatchError.value,
                      style: TextStyle(
                        fontSize: (12 * scaleFactor).clamp(10.0, 14.0),
                        color: AppColors.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (controller.passwordMatchError.value.isEmpty &&
                _confirmPasswordController.text.isNotEmpty &&
                _passwordController.text.isNotEmpty) {
              return Padding(
                padding: EdgeInsets.only(top: 6, left: screenWidth * 0.04),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: (14 * scaleFactor).clamp(12.0, 16.0),
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Passwords match',
                      style: TextStyle(
                        fontSize: (12 * scaleFactor).clamp(10.0, 14.0),
                        color: AppColors.success,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          }),

          SizedBox(height: screenHeight * 0.03),

          // Terms and Conditions
          Container(
            padding: EdgeInsets.all(screenWidth * 0.03),
            decoration: BoxDecoration(
              border: Border.all(
                color: controller.signUpData.agreeToTerms
                    ? AppColors.success
                    : AppColors.lightGrey,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(12),
              color: controller.signUpData.agreeToTerms
                  ? AppColors.success.withOpacity(0.05)
                  : AppColors.white,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: (24 * scaleFactor).clamp(20.0, 28.0),
                  width: (24 * scaleFactor).clamp(20.0, 28.0),
                  child: Checkbox(
                    value: controller.signUpData.agreeToTerms,
                    onChanged: (value) {
                      setState(() {
                        controller.signUpData.agreeToTerms = value ?? false;
                      });
                    },
                    activeColor: AppColors.primaryNavy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            color: AppColors.darkGrey,
                            fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                          ),
                          children: [
                            const TextSpan(text: 'I agree to the '),
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: _navigateToTermsAndConditions,
                                child: Text(
                                  'Terms & Conditions',
                                  style: TextStyle(
                                    color: AppColors.primaryNavy,
                                    fontWeight: FontWeight.bold,
                                    fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                            const TextSpan(text: ' and '),
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: _navigateToPrivacyPolicy,
                                child: Text(
                                  'Privacy Policy',
                                  style: TextStyle(
                                    color: AppColors.primaryNavy,
                                    fontWeight: FontWeight.bold,
                                    fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.bold,
                                fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Please read and accept our terms and privacy policy to continue',
                        style: TextStyle(
                          color: AppColors.mediumGrey,
                          fontSize: (12 * scaleFactor).clamp(10.0, 14.0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Validation Summary
          SizedBox(height: screenHeight * 0.02),
          Obx(() {
            if (!controller.canCreateAccount &&
                (_emailController.text.isNotEmpty ||
                    _passwordController.text.isNotEmpty)) {
              return Container(
                padding: EdgeInsets.all(screenWidth * 0.03),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.error,
                      size: (20 * scaleFactor).clamp(18.0, 24.0),
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Expanded(
                      child: Text(
                        'Please complete all required fields correctly to create your account',
                        style: TextStyle(
                          fontSize: (12 * scaleFactor).clamp(10.0, 14.0),
                          color: AppColors.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

// Helper method for password requirements - ADD THIS to your _SignUpScreenState class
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
  Widget _buildNavigationButtons(BuildContext context, double screenWidth, double screenHeight) {
    final scaleFactor = screenWidth / 375;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.06),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Obx(() => Row(
        children: [
          if (controller.currentStep.value > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryNavy,
                  side: const BorderSide(color: AppColors.primaryNavy),
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Back',
                  style: TextStyle(
                    fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          if (controller.currentStep.value > 0) SizedBox(width: screenWidth * 0.04),
          Expanded(
            flex: controller.currentStep.value > 0 ? 1 : 1,
            child: ElevatedButton(
              onPressed: (controller.isLoading.value || (controller.currentStep.value == 2 && !controller.canCreateAccount))
                  ? null
                  : (controller.currentStep.value < 2 ? _nextStep : _handleSignUp),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryNavy,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: AppColors.mediumGrey,
                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: controller.isLoading.value
                  ? SizedBox(
                height: (20 * scaleFactor).clamp(18.0, 22.0),
                width: (20 * scaleFactor).clamp(18.0, 22.0),
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                ),
              )
                  : Text(
                controller.currentStep.value < 2 ? 'Next' : 'Create Account',
                style: TextStyle(
                  fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      )),
    );
  }
}