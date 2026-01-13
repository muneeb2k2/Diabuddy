import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../const/api_constants.dart';
import '../View/LoginScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final username = ''.obs;
  final fullName = ''.obs;
  final fatherName = ''.obs;
  final dob = ''.obs;
  final weight = ''.obs;
  final height = ''.obs;
  final phone = ''.obs;
  final email = ''.obs;
  final profileImageUrl = ''.obs;
  final sessionCookie = ''.obs;

  Timer? _expiryTimer;
  bool _isInitialized = false;

  static const _kPrefsUserKey = 'diary_user_map';
  static const _kPrefsSessionKey = 'diary_session_cookie';
  static const _kPrefsLoginTimeKey = 'diary_login_time';
  static const _kPrefsLoggedOutKey = 'diary_logged_out';
  static const int _sessionDurationMs = 30 * 24 * 60 * 60 * 1000;

  void setUserFromMap(Map<String, dynamic> user) {
    try {
      username.value = (user['username'] ?? user['user_name'] ?? '').toString();
      final nameFromParts = ('${user['first_name'] ?? ''} ${user['last_name'] ?? ''}').trim();
      fullName.value = (user['name'] ?? user['fullname'] ?? user['fullName'] ?? nameFromParts ?? '').toString();
      fatherName.value = (user['father_name'] ?? user['fatherName'] ?? '').toString();
      dob.value = (user['dob'] ?? user['dateOfBirth'] ?? '').toString();
      weight.value = (user['weight'] ?? '').toString();
      height.value = (user['height'] ?? '').toString();
      phone.value = (user['phone_num'] ?? user['phone'] ?? '').toString();
      email.value = (user['email'] ?? '').toString();

      var img = (user['profile_image'] ?? user['avatar'] ?? user['image_url'] ?? user['imageUrl'] ?? user['profileImage'] ?? '').toString();
      img = img.trim();

      if (img.isNotEmpty) {
        if (!img.startsWith('http')) {
          if (img.startsWith('/')) {
            img = 'http://127.0.0.1:8000$img';
          } else {
            img = 'http://127.0.0.1:8000/$img';
          }
        }
        final ts = DateTime.now().millisecondsSinceEpoch;
        profileImageUrl.value = img.contains('?') ? '$img&t=$ts' : '$img?t=$ts';
      } else {
        final uname = username.value.isNotEmpty ? username.value : (email.value.isNotEmpty ? email.value.split('@')[0] : '');
        if (uname.isNotEmpty) {
          final base = 'http://127.0.0.1:8000/api/user/$uname/image/';
          profileImageUrl.value = '$base?t=${DateTime.now().millisecondsSinceEpoch}';
        } else {
          profileImageUrl.value = '';
        }
      }

      try {
        print('AuthController.setUserFromMap -> username=${username.value}, fullName=${fullName.value}, email=${email.value}');
      } catch (_) {}
    } catch (_) {
      clear();
    }
  }


  Future<void> init() async {
    if (_isInitialized) {
      print('AuthController: Already initialized, skipping');
      return;
    }
    _isInitialized = true;
    print('AuthController: Initializing...');
    await _loadSessionIfValid();
  }

  Future<void> saveSession(Map<String, dynamic> user, {String? cookie}) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setBool(_kPrefsLoggedOutKey, false);
      await prefs.setString(_kPrefsUserKey, jsonEncode(user));
      if (cookie != null && cookie.trim().isNotEmpty) {
        await prefs.setString(_kPrefsSessionKey, cookie);
        sessionCookie.value = cookie;
      }

      final loginTime = DateTime.now().millisecondsSinceEpoch;
      await prefs.setInt(_kPrefsLoginTimeKey, loginTime);

      print('AuthController.saveSession: Session saved successfully');
      print('AuthController.saveSession: Token length: ${cookie?.length ?? 0}');

      setUserFromMap(user);

      _expiryTimer?.cancel();
      _startExpiryTimer(_sessionDurationMs);
    } catch (e) {
      print('AuthController.saveSession ERROR: $e');
    }
  }

  Future<void> _loadSessionIfValid() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final wasExplicitlyLoggedOut = prefs.getBool(_kPrefsLoggedOutKey) ?? false;
      if (wasExplicitlyLoggedOut) {
        print('AuthController: User was explicitly logged out, not restoring session');
        return;
      }

      final loginTs = prefs.getInt(_kPrefsLoginTimeKey) ?? 0;
      if (loginTs == 0) {
        print('AuthController: No login timestamp found');
        return;
      }

      final now = DateTime.now().millisecondsSinceEpoch;
      final elapsed = now - loginTs;

      print('AuthController: Login timestamp: $loginTs');
      print('AuthController: Current time: $now');
      print('AuthController: Elapsed time: ${elapsed ~/ 1000} seconds');
      print('AuthController: Session duration: ${_sessionDurationMs ~/ 1000} seconds');

      if (elapsed <= _sessionDurationMs) {
        final userJson = prefs.getString(_kPrefsUserKey);
        final cookie = prefs.getString(_kPrefsSessionKey) ?? '';

        if (userJson != null && userJson.trim().isNotEmpty) {
          try {
            final Map<String, dynamic> user = jsonDecode(userJson);
            setUserFromMap(user);
            sessionCookie.value = cookie;

            final remainingMs = _sessionDurationMs - elapsed;
            print('AuthController: Session restored. Expires in ${remainingMs ~/ 1000} seconds');

            _expiryTimer?.cancel();
            _startExpiryTimer(remainingMs);
          } catch (e) {
            print('AuthController: Error parsing user data: $e');
            await clearSession();
          }
        } else {
          print('AuthController: No user data found in preferences');
        }
      } else {
        print('AuthController: Session expired (elapsed > duration)');
        await clearSession();
      }
    } catch (e) {
      print('AuthController._loadSessionIfValid ERROR: $e');
    }
  }

  void _startExpiryTimer(int ms) {
    _expiryTimer?.cancel();

    // Some platforms (web/JS) use 32-bit signed integers for timers
    // so very large millisecond durations (e.g., 30 days) may overflow
    // or fire immediately. To be safe, split into chunks no larger
    // than `_maxTimerMs` and reschedule remaining time when a chunk
    // finishes.
    const int maxTimerMs = 0x7FFFFFFF; // 2_147_483_647 ms (~24.8 days)

    final int msToSchedule = ms > maxTimerMs ? maxTimerMs : ms;

    print('AuthController: Starting expiry timer for ${ms ~/ 1000} seconds (scheduling ${msToSchedule ~/ 1000}s chunk)');

    _expiryTimer = Timer(Duration(milliseconds: msToSchedule), () async {
      // If there is remaining time, schedule the next chunk instead of expiring
      final remaining = ms - msToSchedule;
      if (remaining > 0) {
        print('AuthController: Timer chunk completed, ${remaining ~/ 1000} seconds remaining; scheduling next chunk');
        _startExpiryTimer(remaining);
        return;
      }

      // Final expiry
      print('AuthController: Session timer expired, clearing session');
      await clearSession();

      try {
        if (Get.context != null) {
          Get.offAll(() => LoginScreen(), transition: Transition.fade);
        }
      } catch (e) {
        print('AuthController: Navigation error: $e');
      }
    });
  }

  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kPrefsUserKey);
      await prefs.remove(_kPrefsSessionKey);
      await prefs.remove(_kPrefsLoginTimeKey);
      await prefs.setBool(_kPrefsLoggedOutKey, true);

      print('AuthController.clearSession: Session cleared and logged_out flag set');
    } catch (e) {
      print('AuthController.clearSession ERROR: $e');
    }

    _expiryTimer?.cancel();
    _expiryTimer = null;
    clear();
    sessionCookie.value = '';
  }

  void clear() {
    username.value = '';
    fullName.value = '';
    fatherName.value = '';
    dob.value = '';
    weight.value = '';
    height.value = '';
    phone.value = '';
    email.value = '';
    profileImageUrl.value = '';
  }

  Future<bool> logout() async {
    final endpoint = '${ApiConstants.baseUrl}user/logout/';

    try {
      final uri = Uri.parse(endpoint);
      final headers = <String, String>{'Content-Type': 'application/json'};
      final tokenRaw = sessionCookie.value.trim();

      if (tokenRaw.isNotEmpty) {
        if (tokenRaw.contains('=')) {
          headers['Cookie'] = tokenRaw;
        } else {
          headers['Authorization'] = tokenRaw.startsWith('Bearer ') ? tokenRaw : 'Bearer $tokenRaw';
        }
      }

      await http.post(uri, headers: headers).timeout(const Duration(seconds: 5));
      print('AuthController.logout: Server logout successful');
    } catch (e) {
      print('AuthController.logout: Server logout failed (proceeding anyway): $e');
    }

    await clearSession();

    try {
      Get.offAll(() => LoginScreen(), transition: Transition.fade);
    } catch (e) {
      print('AuthController.logout: Navigation error: $e');
    }

    return true;
  }

  /// Delete account permanently from backend and clear local session
  Future<bool> deleteAccount({String? password}) async {
    final endpoint = ApiConstants.deleteAccount();

    try {
      final uri = Uri.parse(endpoint);
      final tokenRaw = sessionCookie.value.trim();

      if (tokenRaw.isEmpty) {
        print('AuthController.deleteAccount: No token found');
        return false;
      }

      final cleanToken = tokenRaw.replaceAll(RegExp(r'[\n\r\t]'), '').trim();

      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Authorization': cleanToken.startsWith('Bearer ') ? cleanToken : 'Bearer $cleanToken',
      };

      final Map<String, dynamic> bodyMap = {};

      if (!cleanToken.contains('=')) {
        final tokenForBody = cleanToken.startsWith('Bearer ') ? cleanToken.replaceFirst(RegExp(r'^Bearer\s+'), '') : cleanToken;
        bodyMap['token'] = tokenForBody;
      }

      if (password != null && password.isNotEmpty) {
        bodyMap['password'] = password;
      }

      final body = jsonEncode(bodyMap);

      print('AuthController.deleteAccount: Sending delete request');

      final response = await http.post(uri, headers: headers, body: body).timeout(const Duration(seconds: 10));

      print('AuthController.deleteAccount: Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('AuthController.deleteAccount: Account deleted successfully');
        await clearSession();
        return true;
      } else {
        print('AuthController.deleteAccount: Failed with status ${response.statusCode}');
        print('AuthController.deleteAccount: Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('AuthController.deleteAccount ERROR: $e');
      return false;
    }
  }

  bool get isLoggedIn => sessionCookie.value.isNotEmpty && username.value.isNotEmpty;

  Future<void> refreshSession() async {
    if (!isLoggedIn) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final loginTs = prefs.getInt(_kPrefsLoginTimeKey) ?? 0;
      if (loginTs == 0) return;

      final now = DateTime.now().millisecondsSinceEpoch;
      final elapsed = now - loginTs;

      if (elapsed <= _sessionDurationMs) {
        final remainingMs = _sessionDurationMs - elapsed;
        _startExpiryTimer(remainingMs);
        print('AuthController.refreshSession: Timer refreshed, ${remainingMs ~/ 1000}s remaining');
      }
    } catch (e) {
      print('AuthController.refreshSession ERROR: $e');
    }
  }
}

