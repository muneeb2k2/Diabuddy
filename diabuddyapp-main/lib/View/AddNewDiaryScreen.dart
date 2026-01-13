import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../const/AppColors.dart';
import '../controller/AuthController.dart';
import '../controller/DiaryController.dart';

class AddNewDiaryScreen extends StatefulWidget {
  const AddNewDiaryScreen({super.key});

  @override
  State<AddNewDiaryScreen> createState() => _AddNewDiaryScreenState();
}

class _AddNewDiaryScreenState extends State<AddNewDiaryScreen> {
  String? expandedCategory;

  // Controllers for inputs
  final TextEditingController glucoseController = TextEditingController();
  final TextEditingController systolicController = TextEditingController();
  final TextEditingController diastolicController = TextEditingController();
  final TextEditingController pulseController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController bodyFatController = TextEditingController();
  final TextEditingController dietController = TextEditingController();
  final TextEditingController medicationController = TextEditingController();
  final TextEditingController stepsController = TextEditingController();
  final TextEditingController exerciseTimeController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  // Unit toggles
  bool isGlucoseMmol = true; // true = mmol/L, false = mg/dL
  bool isWeightKg = true; // true = kg, false = lb
  bool isSubmitting = false;

  @override
  void dispose() {
    glucoseController.dispose();
    systolicController.dispose();
    diastolicController.dispose();
    pulseController.dispose();
    weightController.dispose();
    bodyFatController.dispose();
    dietController.dispose();
    medicationController.dispose();
    stepsController.dispose();
    exerciseTimeController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> _saveEntry() async {
    // Allow saving entries composed from any combination of fields across
    // categories (user may fill multiple fields without expanding a single
    // category). Do not require `expandedCategory`.
    final auth = Get.find<AuthController>();
    // Determine username: prefer explicit username, fallback to email prefix
    String username = auth.username.value.trim();
    if (username.isEmpty && auth.email.value.trim().isNotEmpty) {
      final email = auth.email.value.trim();
      if (email.contains('@')) username = email.split('@')[0];
    }

    if (username.isEmpty) {
      // Debug: show helpful message so caller knows why POST isn't attempted
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to determine username (not logged in?)')),
      );
      // Also print debug info to console
      try {
        // ignore: avoid_print
        print('AddNewDiary: missing username and email in AuthController');
      } catch (_) {}
      return;
    }

    // Build body with only non-empty fields
    final Map<String, dynamic> body = {};
    // date must always be sent in YYYY-MM-DD
    body['date'] = DateTime.now().toIso8601String().split('T').first;
    // include client timezone offset (minutes) so server can return local timestamps
    try {
      body['tz_offset'] = DateTime.now().timeZoneOffset.inMinutes;
    } catch (_) {}

    dynamic tryParseNumber(String? s) {
      if (s == null) return null;
      final trimmed = s.trim();
      if (trimmed.isEmpty) return null;
      // Try int first, then double
      final i = int.tryParse(trimmed);
      if (i != null) return i;
      final d = double.tryParse(trimmed);
      if (d != null) return d;
      return trimmed;
    }

    void addIfNotEmpty(String key, String? value, {bool parseNumber = false}) {
      if (value != null && value.trim().isNotEmpty) {
        body[key] = parseNumber ? tryParseNumber(value) : value.trim();
      }
    }

    // Collect values from ALL fields (only add non-empty ones)
    addIfNotEmpty('glucose_level', glucoseController.text);
    if ((glucoseController.text.trim()).isNotEmpty) {
      body['glucose_unit'] = isGlucoseMmol ? 'mmol/L' : 'mg/dL';
    }

    addIfNotEmpty('systolic', systolicController.text, parseNumber: true);
    addIfNotEmpty('diastolic', diastolicController.text, parseNumber: true);
    addIfNotEmpty('pulse_rate', pulseController.text, parseNumber: true);

    addIfNotEmpty('weight', weightController.text, parseNumber: true);
    if ((weightController.text.trim()).isNotEmpty) {
      body['weight_unit'] = isWeightKg ? 'kg' : 'lb';
    }
    addIfNotEmpty('body_fat_percentage', bodyFatController.text, parseNumber: true);

    addIfNotEmpty('diet', dietController.text);
    addIfNotEmpty('medication', medicationController.text);

    addIfNotEmpty('exercise_steps', stepsController.text, parseNumber: true);
    addIfNotEmpty('exercise_time_minutes', exerciseTimeController.text, parseNumber: true);

    addIfNotEmpty('notes', notesController.text);

    // If only date was sent (no user input), warn the user
    if (body.keys.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least one value to save')), 
      );
      return;
    }

    // Choose correct host depending on platform/emulator so requests reach the
    // development backend running on the host machine.
    // - Android emulator uses 10.0.2.2 to reach host localhost
    // - iOS simulator, desktop and web can use localhost
    String host = 'http://127.0.0.1:8000';
  if (!kIsWeb) {
    try {
      if (Platform.isAndroid) {
        host = 'http://10.0.2.2:8000';
      }
    } catch (_) {
      // Platform not available, keep default
    }
  }

    final url = Uri.parse('$host/api/user/$username/diary/');

    // Debug: show which URL will be called and the username used
    try {
      // ignore: avoid_print
      print('AddNewDiary: will POST to $url with username=$username');
    } catch (_) {}

    setState(() => isSubmitting = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saving entry...')),
    );

    try {
      // Debug: print request
      try {
        // ignore: avoid_print
        print('POST $url -> ${jsonEncode(body)}');
      } catch (_) {}

      // Prepare headers and include session cookie or token if present
      final headers = <String, String>{'Content-Type': 'application/json', 'Accept': 'application/json'};
      try {
        final s = auth.sessionCookie.value.trim();
        if (s.isNotEmpty) {
          if (s.toLowerCase().startsWith('bearer ')) {
            headers['Authorization'] = s;
          } else if (s.contains('=')) {
            headers['Cookie'] = s;
          } else if (s.contains('.') || s.length > 40) {
            headers['Authorization'] = 'Bearer $s';
          } else {
            headers['Cookie'] = s;
          }
        }
      } catch (_) {}
      try {
        if (!kIsWeb) headers['X-TZ-Offset-Minutes'] = DateTime.now().timeZoneOffset.inMinutes.toString();
      } catch (_) {}

      final resp = await http.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );

      // Debug: print response
      try {
        // ignore: avoid_print
        print('Response: ${resp.statusCode} ${resp.body}');
      } catch (_) {}

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Entry saved successfully!'),
            backgroundColor: AppColors.primaryNavy,
            duration: Duration(seconds: 2),
          ),
        );

        // Clear all fields and collapse UI
        setState(() {
          _clearAllFields();
          expandedCategory = null;
        });
        try {
          final parsed = jsonDecode(resp.body);
          try {
            final dc = Get.find<DiaryController>();
            if (parsed is Map && parsed['diaries'] is List) {
              try {
                (dc as dynamic).setFromServer(List<Map<String, dynamic>>.from(parsed['diaries']));
              } catch (_) {
                dc.triggerRefresh();
              }
            } else {
              dc.triggerRefresh();
            }
          } catch (e) {
            try {
              Get.put(DiaryController()).triggerRefresh();
            } catch (_) {}
          }
        } catch (_) {
          try {
            Get.find<DiaryController>().triggerRefresh();
          } catch (_) {}
        }
      } else {
        String message = 'Failed to save entry (${resp.statusCode})';
        try {
          final parsed = jsonDecode(resp.body);
          if (parsed is Map && parsed['detail'] != null) message = parsed['detail'].toString();
        } catch (_) {}
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving entry: $e')),
      );
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  void _clearCurrentCategoryFields() {
    switch (expandedCategory) {
      case 'Glucose':
        glucoseController.clear();
        break;
      case 'Blood Pressure':
        systolicController.clear();
        diastolicController.clear();
        pulseController.clear();
        break;
      case 'Weight':
        weightController.clear();
        bodyFatController.clear();
        break;
      case 'Diet':
        dietController.clear();
        break;
      case 'Medication':
        medicationController.clear();
        break;
      case 'Exercise':
        stepsController.clear();
        exerciseTimeController.clear();
        break;
      case 'Notes':
        notesController.clear();
        break;
    }
  }

  void _clearAllFields() {
    glucoseController.clear();
    systolicController.clear();
    diastolicController.clear();
    pulseController.clear();
    weightController.clear();
    bodyFatController.clear();
    dietController.clear();
    medicationController.clear();
    stepsController.clear();
    exerciseTimeController.clear();
    notesController.clear();
    // Reset toggles to defaults
    isGlucoseMmol = true;
    isWeightKg = true;
  }

  void _cancelEntry() {
    if (expandedCategory != null) {
      _clearCurrentCategoryFields();
      setState(() {
        expandedCategory = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions for responsive design
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // Calculate responsive values
    final horizontalPadding = screenWidth * 0.04; // 4% of screen width
    final isTablet = screenWidth > 600;
    final maxContentWidth = isTablet ? 600.0 : screenWidth;

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        title: Text(
          'Add New Diary',
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
            // Responsive font size for app bar title
            fontSize: screenWidth * 0.05,
          ),
        ),
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
      ),
      body: Center(
        // Center content on tablets
        child: SizedBox(
          width: maxContentWidth,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.all(horizontalPadding),
                  children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: screenHeight * 0.02),
                      child: Text(
                        'Categories',
                        style: TextStyle(
                          // Responsive heading font size
                          fontSize: screenWidth * 0.06,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ),
                    _buildExpandableCategory(
                      'Glucose',
                      Icons.bloodtype,
                      AppColors.pastelPeach,
                      screenWidth,
                      screenHeight,
                    ),
                    _buildExpandableCategory(
                      'Blood Pressure',
                      Icons.favorite,
                      AppColors.pastelMint,
                      screenWidth,
                      screenHeight,
                    ),
                    _buildExpandableCategory(
                      'Weight',
                      Icons.monitor_weight,
                      AppColors.pastelLavender,
                      screenWidth,
                      screenHeight,
                    ),
                    _buildExpandableCategory(
                      'Diet',
                      Icons.restaurant,
                      AppColors.softSkyBlue,
                      screenWidth,
                      screenHeight,
                    ),
                    _buildExpandableCategory(
                      'Medication',
                      Icons.medication,
                      AppColors.pastelPeach,
                      screenWidth,
                      screenHeight,
                    ),
                    _buildExpandableCategory(
                      'Exercise',
                      Icons.directions_run,
                      AppColors.pastelMint,
                      screenWidth,
                      screenHeight,
                    ),
                    _buildExpandableCategory(
                      'Notes',
                      Icons.note_alt,
                      AppColors.pastelLavender,
                      screenWidth,
                      screenHeight,
                    ),
                  ],
                ),
              ),
              _buildBottomButtons(screenWidth, screenHeight),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpandableCategory(
      String name,
      IconData icon,
      Color color,
      double screenWidth,
      double screenHeight,
      ) {
    final isExpanded = expandedCategory == name;

    return Card(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      elevation: isExpanded ? 4 : 2,
      shape: RoundedRectangleBorder(
        // Responsive border radius
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                expandedCategory = isExpanded ? null : name;
              });
            },
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.04),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(screenWidth * 0.03),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    child: Icon(
                      icon,
                      color: AppColors.primaryNavy,
                      // Responsive icon size
                      size: screenWidth * 0.07,
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.04),
                  Text(
                    name,
                    style: TextStyle(
                      // Responsive category name font size
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.mediumGrey,
                    size: screenWidth * 0.06,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Container(
              padding: EdgeInsets.fromLTRB(
                screenWidth * 0.04,
                0,
                screenWidth * 0.04,
                screenWidth * 0.04,
              ),
              child: _buildCategoryInputs(name, screenWidth, screenHeight),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryInputs(
      String category,
      double screenWidth,
      double screenHeight,
      ) {
    switch (category) {
      case 'Glucose':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(height: 1),
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('Glucose Level', screenWidth),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: glucoseController,
                    hint: 'Enter value',
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    screenWidth: screenWidth,
                    screenHeight: screenHeight,
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                _buildUnitToggle(
                  value: isGlucoseMmol,
                  label1: 'mmol/L',
                  label2: 'mg/dL',
                  onToggle: (val) => setState(() => isGlucoseMmol = val),
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                ),
              ],
            ),
          ],
        );

      case 'Blood Pressure':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(height: 1),
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('Systolic', screenWidth),
            _buildTextField(
              controller: systolicController,
              hint: 'e.g., 120',
              keyboardType: TextInputType.number,
              screenWidth: screenWidth,
              screenHeight: screenHeight,
            ),
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('Diastolic', screenWidth),
            _buildTextField(
              controller: diastolicController,
              hint: 'e.g., 80',
              keyboardType: TextInputType.number,
              screenWidth: screenWidth,
              screenHeight: screenHeight,
            ),
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('Pulse Rate', screenWidth),
            _buildTextField(
              controller: pulseController,
              hint: 'e.g., 72',
              keyboardType: TextInputType.number,
              screenWidth: screenWidth,
              screenHeight: screenHeight,
            ),
          ],
        );

      case 'Weight':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(height: 1),
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('Weight', screenWidth),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: weightController,
                    hint: 'Enter weight',
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    screenWidth: screenWidth,
                    screenHeight: screenHeight,
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                _buildUnitToggle(
                  value: isWeightKg,
                  label1: 'kg',
                  label2: 'lb',
                  onToggle: (val) => setState(() => isWeightKg = val),
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('Body Fat Percentage (optional)', screenWidth),
            _buildTextField(
              controller: bodyFatController,
              hint: 'e.g., 18.5',
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              screenWidth: screenWidth,
              screenHeight: screenHeight,
            ),
          ],
        );

      case 'Diet':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(height: 1),
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('What did you eat?', screenWidth),
            _buildTextField(
              controller: dietController,
              hint: 'Describe your meal...',
              maxLines: 5,
              screenWidth: screenWidth,
              screenHeight: screenHeight,
            ),
          ],
        );

      case 'Medication':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(height: 1),
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('Name of Medicine', screenWidth),
            _buildTextField(
              controller: medicationController,
              hint: 'Enter medication name',
              screenWidth: screenWidth,
              screenHeight: screenHeight,
            ),
          ],
        );

      case 'Exercise':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(height: 1),
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('Steps Count', screenWidth),
            _buildTextField(
              controller: stepsController,
              hint: 'e.g., 8000',
              keyboardType: TextInputType.number,
              screenWidth: screenWidth,
              screenHeight: screenHeight,
            ),
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('Exercise Time (minutes)', screenWidth),
            _buildTextField(
              controller: exerciseTimeController,
              hint: 'e.g., 30',
              keyboardType: TextInputType.number,
              screenWidth: screenWidth,
              screenHeight: screenHeight,
            ),
          ],
        );

      case 'Notes':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(height: 1),
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('Notes', screenWidth),
            _buildTextField(
              controller: notesController,
              hint: 'Enter your notes...',
              maxLines: 6,
              screenWidth: screenWidth,
              screenHeight: screenHeight,
            ),
          ],
        );

      default:
        return const SizedBox();
    }
  }

  Widget _buildLabel(String text, double screenWidth) {
    return Padding(
      padding: EdgeInsets.only(bottom: screenWidth * 0.02),
      child: Text(
        text,
        style: TextStyle(
          // Responsive label font size
          fontSize: screenWidth * 0.04,
          fontWeight: FontWeight.w600,
          color: AppColors.darkGrey,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    required double screenWidth,
    required double screenHeight,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(
        // Responsive input text size
        fontSize: screenWidth * 0.04,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: AppColors.mediumGrey,
          fontSize: screenWidth * 0.04,
        ),
        filled: true,
        fillColor: AppColors.lightGrey,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.02),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.02),
          borderSide: const BorderSide(color: AppColors.primarySkyBlue, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.015,
        ),
      ),
    );
  }

  Widget _buildUnitToggle({
    required bool value,
    required String label1,
    required String label2,
    required Function(bool) onToggle,
    required double screenWidth,
    required double screenHeight,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(screenWidth * 0.02),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton(label1, value, () => onToggle(true), screenWidth, screenHeight),
          _buildToggleButton(label2, !value, () => onToggle(false), screenWidth, screenHeight),
        ],
      ),
    );
  }

  Widget _buildToggleButton(
      String label,
      bool isSelected,
      VoidCallback onTap,
      double screenWidth,
      double screenHeight,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.012,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(screenWidth * 0.02),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.white : AppColors.darkGrey,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            // Responsive toggle button font size
            fontSize: screenWidth * 0.035,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButtons(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _cancelEntry,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                  side: const BorderSide(color: AppColors.mediumGrey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.02),
                  ),
                ),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    // Responsive button text size
                    fontSize: screenWidth * 0.04,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkGrey,
                  ),
                ),
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: ElevatedButton(
                onPressed: isSubmitting ? null : _saveEntry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryNavy,
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.02),
                  ),
                  elevation: 2,
                ),
                child: isSubmitting
                    ? SizedBox(
                        height: screenHeight * 0.03,
                        width: screenHeight * 0.03,
                        child: const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        'Done',
                        style: TextStyle(
                          fontSize: screenWidth * 0.04,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}