class ApiConstants {
  static const String baseUrl = 'http://127.0.0.1:8000/api/';
  
  // User endpoints
  static String userLogin() => '${baseUrl}user/login/';
  static String userCreate() => '${baseUrl}user/create/';
  static String getUser(String username) => '${baseUrl}user/$username/';
  static String updateUser(String username) => '${baseUrl}user/$username/update/';
  static String getUserImage(String username) => '${baseUrl}user/$username/image/';
  static String uploadUserImage(String username) => '${baseUrl}user/$username/image/upload/';
  static String userDiary(String username) => '${baseUrl}user/$username/diary/';
  static String getDiary(String username) => '${baseUrl}user/$username/diary/get/';
  
  // Chat endpoint
  static String chat() => '${baseUrl}chat/';
    static String getMetrics(String username) => '${baseUrl}user/$username/metrics/';
  static String changePassword() => '${baseUrl}auth/change-password/';
  static String deleteAccount() => '${baseUrl}auth/delete-account/';
  static String sendForgotPasswordOTP() => '${baseUrl}auth/forgot-password/send-otp/';
  static String verifyForgotPasswordOTP() => '${baseUrl}auth/forgot-password/verify-otp/';
  static String resetPasswordWithOTP() => '${baseUrl}auth/forgot-password/reset/';
}