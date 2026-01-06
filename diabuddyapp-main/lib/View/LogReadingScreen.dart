import 'package:flutter/material.dart';

import '../const/AppColors.dart';

class LogReadingScreen extends StatelessWidget {
  const LogReadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions for responsive design
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Calculate responsive sizes based on screen width
    // Base width is 375 (iPhone SE), scaling factor adjusts for larger/smaller screens
    final scaleFactor = screenWidth / 375;

    return Scaffold(
      backgroundColor: AppColors.lightBlue,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: Text(
          'Log a Reading',
          style: TextStyle(
            color: AppColors.white,
            // Responsive font size: min 18, max 22
            fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            // Responsive padding: increases on larger screens
            padding: EdgeInsets.all(screenWidth * 0.05),
            decoration: const BoxDecoration(
              color: AppColors.primaryNavy,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Text(
              'Select what you want to add:',
              style: TextStyle(
                color: AppColors.softSkyBlue,
                // Responsive font size based on screen width
                fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              // Responsive padding for the list
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.02,
              ),
              children: [
                _buildCategoryCard(
                  context,
                  icon: Icons.water_drop,
                  title: 'Glucose',
                  color: AppColors.pastelPeach,
                  onTap: () => _showGlucoseDialog(context),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.favorite,
                  title: 'Blood Pressure',
                  color: AppColors.error.withOpacity(0.2),
                  onTap: () => _showBloodPressureDialog(context),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.monitor_weight,
                  title: 'Weight',
                  color: AppColors.pastelLavender,
                  onTap: () => _showWeightDialog(context),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.restaurant,
                  title: 'Diet',
                  color: AppColors.pastelMint,
                  onTap: () => _showDietDialog(context),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.medication,
                  title: 'Medication',
                  color: AppColors.softSkyBlue,
                  onTap: () => _showMedicationDialog(context),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.directions_run,
                  title: 'Exercise',
                  color: AppColors.success.withOpacity(0.2),
                  onTap: () => _showExerciseDialog(context),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.edit_note,
                  title: 'Notes',
                  color: AppColors.lightGrey,
                  onTap: () => _showNotesDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required Color color,
        required VoidCallback onTap,
      }) {
    // Get screen width for responsive sizing
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Container(
      // Responsive margin: adjusts based on screen height
      margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height * 0.015),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 2,
        shadowColor: AppColors.primaryNavy.withOpacity(0.1),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            // Responsive padding: scales with screen size
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Row(
              children: [
                Container(
                  // Responsive icon container padding
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primaryNavy,
                    // Responsive icon size
                    size: (28 * scaleFactor).clamp(24.0, 32.0),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Text(
                  title,
                  style: TextStyle(
                    // Responsive font size for title
                    fontSize: (18 * scaleFactor).clamp(16.0, 20.0),
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkGrey,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.mediumGrey,
                  // Responsive arrow icon size
                  size: (18 * scaleFactor).clamp(16.0, 20.0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Glucose Dialog
  void _showGlucoseDialog(BuildContext context) {
    final controller = TextEditingController();
    bool isMmol = true;

    // Get screen dimensions for responsive dialog
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          // Responsive content padding
          contentPadding: EdgeInsets.all(screenWidth * 0.05),
          title: Text(
            'Log Glucose',
            style: TextStyle(
              color: AppColors.primaryNavy,
              fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
                decoration: InputDecoration(
                  labelText: 'Glucose Level',
                  labelStyle: TextStyle(fontSize: (14 * scaleFactor).clamp(12.0, 16.0)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primarySkyBlue, width: 2),
                  ),
                ),
              ),
              SizedBox(height: screenWidth * 0.04),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildUnitToggle(context, 'mmol/L', isMmol, () => setState(() => isMmol = true)),
                  SizedBox(width: screenWidth * 0.03),
                  _buildUnitToggle(context, 'mg/dL', !isMmol, () => setState(() => isMmol = false)),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.mediumGrey,
                  fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                // Save logic here
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Glucose reading saved!')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryNavy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.05,
                  vertical: screenWidth * 0.03,
                ),
              ),
              child: Text(
                'Save',
                style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Blood Pressure Dialog
  void _showBloodPressureDialog(BuildContext context) {
    final systolicCtrl = TextEditingController();
    final diastolicCtrl = TextEditingController();
    final pulseCtrl = TextEditingController();

    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.all(screenWidth * 0.05),
        title: Text(
          'Log Blood Pressure',
          style: TextStyle(
            color: AppColors.primaryNavy,
            fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextField(context, systolicCtrl, 'Systolic'),
            SizedBox(height: screenWidth * 0.03),
            _buildTextField(context, diastolicCtrl, 'Diastolic'),
            SizedBox(height: screenWidth * 0.03),
            _buildTextField(context, pulseCtrl, 'Pulse'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.mediumGrey,
                fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Blood pressure saved!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryNavy,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenWidth * 0.03,
              ),
            ),
            child: Text(
              'Save',
              style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
            ),
          ),
        ],
      ),
    );
  }

  // Weight Dialog
  void _showWeightDialog(BuildContext context) {
    final weightCtrl = TextEditingController();
    final bodyFatCtrl = TextEditingController();
    bool isKg = true;

    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          contentPadding: EdgeInsets.all(screenWidth * 0.05),
          title: Text(
            'Log Weight',
            style: TextStyle(
              color: AppColors.primaryNavy,
              fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(context, weightCtrl, 'Weight'),
              SizedBox(height: screenWidth * 0.03),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildUnitToggle(context, 'kg', isKg, () => setState(() => isKg = true)),
                  SizedBox(width: screenWidth * 0.03),
                  _buildUnitToggle(context, 'lb', !isKg, () => setState(() => isKg = false)),
                ],
              ),
              SizedBox(height: screenWidth * 0.03),
              _buildTextField(context, bodyFatCtrl, 'Body Fat % (Optional)'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.mediumGrey,
                  fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Weight saved!')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryNavy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.05,
                  vertical: screenWidth * 0.03,
                ),
              ),
              child: Text(
                'Save',
                style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Diet Dialog
  void _showDietDialog(BuildContext context) {
    final controller = TextEditingController();

    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.all(screenWidth * 0.05),
        title: Text(
          'Log Diet',
          style: TextStyle(
            color: AppColors.primaryNavy,
            fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
          ),
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
          decoration: InputDecoration(
            labelText: 'What did you eat?',
            labelStyle: TextStyle(fontSize: (14 * scaleFactor).clamp(12.0, 16.0)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primarySkyBlue, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.mediumGrey,
                fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Diet entry saved!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryNavy,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenWidth * 0.03,
              ),
            ),
            child: Text(
              'Save',
              style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
            ),
          ),
        ],
      ),
    );
  }

  // Medication Dialog
  void _showMedicationDialog(BuildContext context) {
    final controller = TextEditingController();

    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.all(screenWidth * 0.05),
        title: Text(
          'Log Medication',
          style: TextStyle(
            color: AppColors.primaryNavy,
            fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
          ),
        ),
        content: _buildTextField(context, controller, 'Medicine name'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.mediumGrey,
                fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Medication logged!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryNavy,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenWidth * 0.03,
              ),
            ),
            child: Text(
              'Save',
              style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
            ),
          ),
        ],
      ),
    );
  }

  // Exercise Dialog
  void _showExerciseDialog(BuildContext context) {
    final stepsCtrl = TextEditingController();
    final timeCtrl = TextEditingController();

    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.all(screenWidth * 0.05),
        title: Text(
          'Log Exercise',
          style: TextStyle(
            color: AppColors.primaryNavy,
            fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextField(context, stepsCtrl, 'Steps'),
            SizedBox(height: screenWidth * 0.03),
            _buildTextField(context, timeCtrl, 'Exercise time (minutes)'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.mediumGrey,
                fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Exercise logged!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryNavy,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenWidth * 0.03,
              ),
            ),
            child: Text(
              'Save',
              style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
            ),
          ),
        ],
      ),
    );
  }

  // Notes Dialog
  void _showNotesDialog(BuildContext context) {
    final controller = TextEditingController();

    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.all(screenWidth * 0.05),
        title: Text(
          'Log Notes',
          style: TextStyle(
            color: AppColors.primaryNavy,
            fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
          ),
        ),
        content: TextField(
          controller: controller,
          maxLines: 5,
          style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
          decoration: InputDecoration(
            labelText: 'Your notes',
            labelStyle: TextStyle(fontSize: (14 * scaleFactor).clamp(12.0, 16.0)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primarySkyBlue, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.mediumGrey,
                fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notes saved!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryNavy,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenWidth * 0.03,
              ),
            ),
            child: Text(
              'Save',
              style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
            ),
          ),
        ],
      ),
    );
  }

  // Responsive TextField builder
  Widget _buildTextField(BuildContext context, TextEditingController controller, String label) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: (14 * scaleFactor).clamp(12.0, 16.0)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primarySkyBlue, width: 2),
        ),
      ),
    );
  }

  // Responsive Unit Toggle builder
  Widget _buildUnitToggle(BuildContext context, String label, bool isSelected, VoidCallback onTap) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.05,
          vertical: screenWidth * 0.025,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryNavy : AppColors.lightGrey,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.white : AppColors.darkGrey,
            fontWeight: FontWeight.w600,
            fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
          ),
        ),
      ),
    );
  }
}