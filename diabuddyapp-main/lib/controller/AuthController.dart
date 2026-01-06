import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final username = ''.obs;
  final fullName = ''.obs;
  final fatherName = ''.obs;
  final dob = ''.obs; // store as YYYY-MM-DD string if provided
  final weight = ''.obs;
  final height = ''.obs;
  final phone = ''.obs;
  final email = ''.obs;
  final profileImageUrl = ''.obs;
  // Store session cookie or auth token if server uses session auth
  final sessionCookie = ''.obs;
  Timer? _expiryTimer;

  static const _kPrefsUserKey = 'diary_user_map';
  static const _kPrefsSessionKey = 'diary_session_cookie';
  static const _kPrefsLoginTimeKey = 'diary_login_time';
  // session valid duration in milliseconds (5 minutes)
  static const int _sessionDurationMs = 5 * 60 * 1000;

  void setUserFromMap(Map<String, dynamic> user) {
    try {
      username.value = (user['username'] ?? user['user_name'] ?? '').toString();
      // Accept common name keys returned by different backends
      final nameFromParts = ('${user['first_name'] ?? ''} ${user['last_name'] ?? ''}').trim();
      fullName.value = (user['name'] ?? user['fullname'] ?? user['fullName'] ?? nameFromParts ?? '').toString();
      fatherName.value = (user['father_name'] ?? user['fatherName'] ?? '').toString();
      dob.value = (user['dob'] ?? user['dateOfBirth'] ?? '').toString();
      weight.value = (user['weight'] ?? '').toString();
      height.value = (user['height'] ?? '').toString();
      phone.value = (user['phone_num'] ?? user['phone'] ?? '').toString();
      email.value = (user['email'] ?? '').toString();
      // Accept multiple possible keys for image URL returned by backend
      var img = (user['profile_image'] ?? user['avatar'] ?? user['image_url'] ?? user['imageUrl'] ?? user['profileImage'] ?? '').toString();
      img = img.trim();
      if (img.isNotEmpty) {
        // If server returned a relative path, convert to absolute assuming localhost:8000
        // TO:
      if (!img.startsWith('http')) {
        if (img.startsWith('/')) {
          img = 'http://127.0.0.1:8000$img';
        } else {
          img = 'http://127.0.0.1:8000/$img';
        }
  }
        // append cache-busting timestamp so UI picks up new uploads immediately
        final ts = DateTime.now().millisecondsSinceEpoch;
        profileImageUrl.value = img.contains('?') ? '$img&t=$ts' : '$img?t=$ts';
      } else {
        // fallback: if username is available, point to the image GET endpoint
        final uname = username.value.isNotEmpty ? username.value : (email.value.isNotEmpty ? email.value.split('@')[0] : '');
        if (uname.isNotEmpty) {
          final base = 'http://127.0.0.1:8000/api/user/$uname/image/';
          profileImageUrl.value = '$base?t=${DateTime.now().millisecondsSinceEpoch}';
        } else {
          profileImageUrl.value = '';
        }
      }
      // Debug log to trace loaded values
      try {
        // ignore: avoid_print
        print('AuthController.setUserFromMap -> username=${username.value}, fullName=${fullName.value}, email=${email.value}, profileImageUrl=${profileImageUrl.value}');
      } catch (_) {}
    } catch (_) {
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
  }

  @override
  void onInit() {
    super.onInit();
    _loadSessionIfValid();
  }

  /// Public initializer to allow callers (e.g. `main`) to await session restore.
  Future<void> init() async {
    await _loadSessionIfValid();
  }

  Future<void> saveSession(Map<String, dynamic> user, {String? cookie}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefsUserKey, jsonEncode(user));
      if (cookie != null && cookie.trim().isNotEmpty) {
        await prefs.setString(_kPrefsSessionKey, cookie);
      }
      await prefs.setInt(_kPrefsLoginTimeKey, DateTime.now().millisecondsSinceEpoch);
      // start expiry timer
      _startExpiryTimer(_sessionDurationMs);
      // apply to current controller too
      setUserFromMap(user);
      if (cookie != null) sessionCookie.value = cookie;
    } catch (_) {}
  }

  Future<void> _loadSessionIfValid() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginTs = prefs.getInt(_kPrefsLoginTimeKey) ?? 0;
      if (loginTs == 0) return;
      final now = DateTime.now().millisecondsSinceEpoch;
      final elapsed = now - loginTs;
      if (elapsed <= _sessionDurationMs) {
        final userJson = prefs.getString(_kPrefsUserKey);
        final cookie = prefs.getString(_kPrefsSessionKey) ?? '';
        if (userJson != null && userJson.trim().isNotEmpty) {
          try {
            final Map<String, dynamic> user = jsonDecode(userJson);
            setUserFromMap(user);
            sessionCookie.value = cookie;
            // start timer for remaining time
            _startExpiryTimer(_sessionDurationMs - elapsed);
            // debug
            try {
              // ignore: avoid_print
              print('AuthController: restored session, expires in ${_sessionDurationMs - elapsed} ms');
            } catch (_) {}
          } catch (_) {}
        }
      } else {
        // expired — clear stored session
        await clearSession();
      }
    } catch (_) {}
  }

  void _startExpiryTimer(int ms) {
    _expiryTimer?.cancel();
    _expiryTimer = Timer(Duration(milliseconds: ms), () async {
      await clearSession();
      try {
        // ignore: avoid_print
        print('AuthController: session expired (cleared)');
      } catch (_) {}
    });
  }

  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kPrefsUserKey);
      await prefs.remove(_kPrefsSessionKey);
      await prefs.remove(_kPrefsLoginTimeKey);
    } catch (_) {}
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
}
