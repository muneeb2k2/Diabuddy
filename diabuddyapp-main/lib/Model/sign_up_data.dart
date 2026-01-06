class SignUpData {
  // Personal Information
  String username = '';
  String fullName = '';
  String fatherName = '';
  DateTime? dateOfBirth;

  // Health Information
  double? weightKg;
  double? weightLbs;
  double? heightCm;
  double? heightFt;
  double? heightIn;
  String phone = '';

  // Security Information
  String email = '';
  String password = '';
  String confirmPassword = '';
  bool agreeToTerms = false;

  // Constructor
  SignUpData({
    this.username = '',
    this.fullName = '',
    this.fatherName = '',
    this.dateOfBirth,
    this.weightKg,
    this.weightLbs,
    this.heightCm,
    this.heightFt,
    this.heightIn,
    this.phone = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.agreeToTerms = false,
  });

  // Getters for validation
  bool get hasUsername => username.isNotEmpty;
  bool get hasFullName => fullName.isNotEmpty;
  bool get hasFatherName => fatherName.isNotEmpty;
  bool get hasDateOfBirth => dateOfBirth != null;
  bool get hasWeight => weightKg != null;
  bool get hasHeight => heightCm != null;
  bool get hasPhone => phone.isNotEmpty && phone.length >= 13;
  bool get hasEmail => email.isNotEmpty;
  bool get hasPassword => password.isNotEmpty;
  bool get hasConfirmPassword => confirmPassword.isNotEmpty;
  bool get passwordsMatch => password == confirmPassword && password.isNotEmpty;
  bool get hasAgreedToTerms => agreeToTerms;

  // Check if all required fields are filled
  bool get isPersonalInfoComplete {
    return hasUsername && hasFullName && hasFatherName && hasDateOfBirth;
  }

  bool get isHealthInfoComplete {
    return hasWeight && hasHeight && hasPhone;
  }

  bool get isSecurityInfoComplete {
    return hasEmail && hasPassword && hasConfirmPassword &&
        passwordsMatch && hasAgreedToTerms;
  }

  bool get isComplete {
    return isPersonalInfoComplete && isHealthInfoComplete && isSecurityInfoComplete;
  }

  // Calculate age from date of birth
  int? get age {
    if (dateOfBirth == null) return null;
    final today = DateTime.now();
    int age = today.year - dateOfBirth!.year;
    if (today.month < dateOfBirth!.month ||
        (today.month == dateOfBirth!.month && today.day < dateOfBirth!.day)) {
      age--;
    }
    return age;
  }

  // Calculate BMI if weight and height are available
  double? get bmi {
    if (weightKg == null || heightCm == null) return null;
    final heightInMeters = heightCm! / 100;
    return weightKg! / (heightInMeters * heightInMeters);
  }

  // Get BMI category
  String? get bmiCategory {
    final bmiValue = bmi;
    if (bmiValue == null) return null;

    if (bmiValue < 18.5) return 'Underweight';
    if (bmiValue < 25) return 'Normal weight';
    if (bmiValue < 30) return 'Overweight';
    return 'Obese';
  }

  // Convert to JSON (useful for API calls)
  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'fullName': fullName,
      'fatherName': fatherName,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'weightKg': weightKg,
      'weightLbs': weightLbs,
      'heightCm': heightCm,
      'heightFt': heightFt,
      'heightIn': heightIn,
      'phone': phone,
      'email': email,
      'password': password,
      'agreeToTerms': agreeToTerms,
    };
  }

  // Create from JSON (useful for API responses)
  factory SignUpData.fromJson(Map<String, dynamic> json) {
    return SignUpData(
      username: json['username'] ?? '',
      fullName: json['fullName'] ?? '',
      fatherName: json['fatherName'] ?? '',
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'])
          : null,
      weightKg: json['weightKg']?.toDouble(),
      weightLbs: json['weightLbs']?.toDouble(),
      heightCm: json['heightCm']?.toDouble(),
      heightFt: json['heightFt']?.toDouble(),
      heightIn: json['heightIn']?.toDouble(),
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      confirmPassword: json['confirmPassword'] ?? '',
      agreeToTerms: json['agreeToTerms'] ?? false,
    );
  }

  // Copy with method (useful for immutability)
  SignUpData copyWith({
    String? username,
    String? fullName,
    String? fatherName,
    DateTime? dateOfBirth,
    double? weightKg,
    double? weightLbs,
    double? heightCm,
    double? heightFt,
    double? heightIn,
    String? phone,
    String? email,
    String? password,
    String? confirmPassword,
    bool? agreeToTerms,
  }) {
    return SignUpData(
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      fatherName: fatherName ?? this.fatherName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      weightKg: weightKg ?? this.weightKg,
      weightLbs: weightLbs ?? this.weightLbs,
      heightCm: heightCm ?? this.heightCm,
      heightFt: heightFt ?? this.heightFt,
      heightIn: heightIn ?? this.heightIn,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      agreeToTerms: agreeToTerms ?? this.agreeToTerms,
    );
  }

  // Reset all data
  void reset() {
    username = '';
    fullName = '';
    fatherName = '';
    dateOfBirth = null;
    weightKg = null;
    weightLbs = null;
    heightCm = null;
    heightFt = null;
    heightIn = null;
    phone = '';
    email = '';
    password = '';
    confirmPassword = '';
    agreeToTerms = false;
  }

  // Print formatted data (useful for debugging)
  @override
  String toString() {
    return '''
SignUpData:
  Username: $username
  Full Name: $fullName
  Father's Name: $fatherName
  Date of Birth: ${dateOfBirth?.toString() ?? 'Not set'}
  Age: ${age ?? 'Unknown'}
  Weight: ${weightKg != null ? '$weightKg kg ($weightLbs lbs)' : 'Not set'}
  Height: ${heightCm != null ? '$heightCm cm ($heightFt ft $heightIn in)' : 'Not set'}
  BMI: ${bmi?.toStringAsFixed(1) ?? 'N/A'} ${bmiCategory != null ? '($bmiCategory)' : ''}
  Phone: $phone
  Email: $email
  Terms Agreed: $agreeToTerms
  Complete: $isComplete
    ''';
  }
}