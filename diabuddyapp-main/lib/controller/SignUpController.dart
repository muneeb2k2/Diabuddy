import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../Model/sign_up_data.dart';
import '../const/api_constants.dart';

class SignUpController extends GetxController {
  // Observable variables
  var currentStep = 0.obs;
  var isLoading = false.obs;
  var isPasswordVisible = false.obs;
  var isConfirmPasswordVisible = false.obs;
  var emailError = ''.obs;
  var passwordMatchError = ''.obs;
  var agreeToTerms = false.obs;

  // Observable copies of text fields so UI can react via Obx safely
  var passwordText = ''.obs;
  var confirmPasswordText = ''.obs;

  // Password strength indicators
  var hasMinLength = false.obs;
  var hasUppercase = false.obs;
  var hasLowercase = false.obs;
  var hasDigit = false.obs;
  var hasSpecialChar = false.obs;

  // Conversion flags to prevent infinite loops
  bool isUpdatingWeight = false;
  bool isUpdatingHeight = false;

  // Sign up data model
  final signUpData = SignUpData();

  // Getters
  bool get isPasswordValid =>
      hasMinLength.value &&
          hasUppercase.value &&
          hasLowercase.value &&
          hasDigit.value &&
          hasSpecialChar.value;

  bool get canCreateAccount =>
      signUpData.username.isNotEmpty &&
          signUpData.fullName.isNotEmpty &&
          signUpData.fatherName.isNotEmpty &&
          signUpData.dateOfBirth != null &&
          signUpData.weightKg != null &&
          signUpData.heightCm != null &&
          signUpData.phone.isNotEmpty &&
          signUpData.email.isNotEmpty &&
          emailError.value.isEmpty &&
          isPasswordValid &&
          signUpData.password.isNotEmpty &&
          signUpData.password == signUpData.confirmPassword &&
          signUpData.agreeToTerms;

  // Step navigation
  void nextStep() {
    if (currentStep.value < 2) {
      currentStep.value++;
    }
  }

  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
    }
  }

  // WEIGHT CONVERSION METHODS
  void convertWeightKgToLbs(String kgValue) {
    if (kgValue.isEmpty) {
      signUpData.weightKg = null;
      signUpData.weightLbs = null;
      return;
    }

    try {
      final kg = double.parse(kgValue);
      signUpData.weightKg = kg;
      // 1 kg = 2.20462 lbs
      signUpData.weightLbs = kg * 2.20462;
    } catch (e) {
      signUpData.weightKg = null;
      signUpData.weightLbs = null;
    }
  }

  void convertWeightLbsToKg(String lbsValue) {
    if (lbsValue.isEmpty) {
      signUpData.weightKg = null;
      signUpData.weightLbs = null;
      return;
    }

    try {
      final lbs = double.parse(lbsValue);
      signUpData.weightLbs = lbs;
      // 1 lbs = 0.453592 kg
      signUpData.weightKg = lbs * 0.453592;
    } catch (e) {
      signUpData.weightKg = null;
      signUpData.weightLbs = null;
    }
  }

  // HEIGHT CONVERSION METHODS
  void convertHeightCmToFeetInches(String cmValue) {
    if (cmValue.isEmpty) {
      signUpData.heightCm = null;
      signUpData.heightFt = null;
      signUpData.heightIn = null;
      return;
    }

    try {
      final cm = double.parse(cmValue);
      signUpData.heightCm = cm;

      // Convert cm to inches first (1 cm = 0.393701 inches)
      final totalInches = cm * 0.393701;

      // Calculate feet and remaining inches
      signUpData.heightFt = (totalInches / 12).floor().toDouble();
      signUpData.heightIn = totalInches % 12;
    } catch (e) {
      signUpData.heightCm = null;
      signUpData.heightFt = null;
      signUpData.heightIn = null;
    }
  }

  void convertHeightFeetInchesToCm(String ftValue, String inValue) {
    try {
      final feet = ftValue.isEmpty ? 0.0 : double.parse(ftValue);
      final inches = inValue.isEmpty ? 0.0 : double.parse(inValue);

      if (feet == 0.0 && inches == 0.0) {
        signUpData.heightCm = null;
        signUpData.heightFt = null;
        signUpData.heightIn = null;
        return;
      }

      signUpData.heightFt = feet;
      signUpData.heightIn = inches;

      // Convert to total inches first
      final totalInches = (feet * 12) + inches;

      // Convert inches to cm (1 inch = 2.54 cm)
      signUpData.heightCm = totalInches * 2.54;
    } catch (e) {
      signUpData.heightCm = null;
      signUpData.heightFt = null;
      signUpData.heightIn = null;
    }
  }

  // VALIDATION METHODS
  String? validateName(String value, String fieldName) {
    if (value.isEmpty) {
      return '$fieldName is required';
    }
    if (value.length < 2) {
      return '$fieldName must be at least 2 characters';
    }
    if (!RegExp(r"^[a-zA-Z\s.'-]+$").hasMatch(value)) {
      return '$fieldName contains invalid characters';
    }
    return null;
  }

  String? validatePhone(String value) {
    if (value.isEmpty) {
      return 'Phone number is required';
    }
    if (!value.startsWith('+92')) {
      return 'Phone number must start with +92';
    }
    if (value.length != 13) {
      return 'Phone number must be 13 digits including +92';
    }
    return null;
  }

  void validateEmail(String value) {
    if (value.isEmpty) {
      emailError.value = '';
      return;
    }

    final emailRegex = RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    );

    if (!emailRegex.hasMatch(value)) {
      emailError.value = 'Please enter a valid email address';
    } else {
      emailError.value = '';
    }
  }

  String? validateEmailField(String value) {
    if (value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  void checkPasswordStrength(String password) {
    hasMinLength.value = password.length >= 8;
    hasUppercase.value = password.contains(RegExp(r'[A-Z]'));
    hasLowercase.value = password.contains(RegExp(r'[a-z]'));
    hasDigit.value = password.contains(RegExp(r'[0-9]'));
    hasSpecialChar.value = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  }

  void checkPasswordMatch(String confirmPassword) {
    if (confirmPassword.isEmpty) {
      passwordMatchError.value = '';
      return;
    }

    if (signUpData.password != confirmPassword) {
      passwordMatchError.value = 'Passwords do not match';
    } else {
      passwordMatchError.value = '';
    }
  }

  @override
  void onClose() {
    // Clean up if needed
    super.onClose();
  }

  /// Send signup data to backend. Returns a map with `success` and `message`.
  Future<Map<String, dynamic>> createAccount() async {
    final url = Uri.parse(ApiConstants.userCreate());

    // Prepare payload matching backend expected keys (see Postman screenshot)
    final payload = {
      'username': signUpData.username,
      'fullname': signUpData.fullName,
      'father_name': signUpData.fatherName,
      // dob format: YYYY-MM-DD (fallback to ISO if present)
      'dob': signUpData.dateOfBirth != null
          ? '${signUpData.dateOfBirth!.year}-${signUpData.dateOfBirth!.month.toString().padLeft(2, '0')}-${signUpData.dateOfBirth!.day.toString().padLeft(2, '0')}'
          : null,
      'weight': signUpData.weightKg?.toString(),
      'height': signUpData.heightCm?.toString(),
      'phone_num': signUpData.phone,
      'email': signUpData.email,
      'password': signUpData.password,
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true, 'message': 'Account created successfully'};
      }

      // Try to parse error message from backend
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body['error'] != null) {
          return {'success': false, 'message': body['error'].toString()};
        }
        if (body is Map && body['detail'] != null) {
          return {'success': false, 'message': body['detail'].toString()};
        }
      } catch (_) {
        // ignore parse errors
      }

      return {'success': false, 'message': 'Server returned ${response.statusCode}'};
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }
}