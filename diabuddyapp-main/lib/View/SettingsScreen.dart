import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/AuthController.dart';
import '../const/AppColors.dart';
import 'LoginScreen.dart';
import 'ChangePasswordScreen.dart';
import 'HelpSupportScreen.dart';
import 'PrivacyPolicyScreen.dart';
import 'TermsConditionsScreen.dart';
import 'UserProfileScreen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final bool _notificationsEnabled = true;
  final bool _darkModeEnabled = false;
  final bool _biometricsEnabled = false;
  String _selectedLanguage = 'English';
  final String _selectedUnits = 'Metric (mg/dL, kg)';
  final AuthController _auth = Get.find();

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions for responsive design
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final scaleFactor = screenWidth / 375;

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryNavy,
        title: Text(
          'Settings',
          style: TextStyle(
            color: AppColors.white,
            // Responsive app bar title font size
            fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header Section
            Obx(() => Container(
              width: double.infinity,
              // Responsive vertical padding
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.04),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(screenWidth * 0.01),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.white,
                        width: 3,
                      ),
                    ),
                     child: CircleAvatar(
                       key: ValueKey(_auth.profileImageUrl.value),
                       // Responsive avatar radius
                       radius: (50 * scaleFactor).clamp(40.0, 60.0),
                       backgroundColor: AppColors.softSkyBlue,
                       backgroundImage: _auth.profileImageUrl.value.isNotEmpty
                           ? NetworkImage(_auth.profileImageUrl.value)
                           : null,
                       child: _auth.profileImageUrl.value.isEmpty
                           ? Text(
                               // Use first letter of name if available, otherwise fallback to 'M'
                               ((_auth.fullName.value.isNotEmpty ? _auth.fullName.value : _auth.username.value).isNotEmpty
                                       ? (_auth.fullName.value.isNotEmpty ? _auth.fullName.value[0] : _auth.username.value[0])
                                       : 'M')
                                   .toUpperCase(),
                               style: TextStyle(
                                 // Responsive avatar letter size
                                 fontSize: (36 * scaleFactor).clamp(30.0, 42.0),
                                 fontWeight: FontWeight.bold,
                                 color: AppColors.primaryNavy,
                               ),
                             )
                           : null,
                     ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    // Show actual user full name if set, otherwise fallback to username or empty
                    _auth.fullName.value.isNotEmpty
                      ? _auth.fullName.value
                      : (_auth.username.value.isNotEmpty ? _auth.username.value : ''),
                    style: TextStyle(
                      // Responsive name font size
                      fontSize: (24 * scaleFactor).clamp(20.0, 28.0),
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.005),
                  Text(
                    _auth.email.value.isNotEmpty ? _auth.email.value : '',
                    style: TextStyle(
                      // Responsive email font size
                      fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                      color: AppColors.softSkyBlue,
                    ),
                  ),
                ],
              ),
            )),
            

            SizedBox(height: screenHeight * 0.03),

            // Settings Menu Items
            Padding(
              // Responsive horizontal padding
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Column(
                children: [
                  _buildMenuSection(
                    context,
                    title: 'Account',
                    items: [
                      _SettingsItem(
                        icon: Icons.person_outline_rounded,
                        title: 'User Profile',
                        subtitle: 'View and edit your profile',
                        color: AppColors.primarySkyBlue,
                        onTap: () {
                          Get.to(
                                  ()=>  UserProfileScreen(),
                              transition:  Transition.rightToLeft
                          );
                        },
                      ),
                      _SettingsItem(
                        icon: Icons.lock_outline_rounded,
                        title: 'Change Password',
                        subtitle: 'Update your password',
                        color: AppColors.warning,
                        onTap: () {
                          Get.to(
                                  ()=>  ChangePasswordScreen(),
                              transition:  Transition.rightToLeft
                          );
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: screenHeight * 0.03),

                  _buildMenuSection(
                    context,
                    title: 'Preferences',
                    items: [
                      _SettingsItem(
                        icon: Icons.language_rounded,
                        title: 'Language',
                        subtitle: _selectedLanguage,
                        color: AppColors.primarySkyBlue,
                        onTap: () {
                          _showLanguageDialog(context);
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: screenHeight * 0.03),

                  _buildMenuSection(
                    context,
                    title: 'Support',
                    items: [
                      _SettingsItem(
                        icon: Icons.help_outline_rounded,
                        title: 'Help & Support',
                        subtitle: 'Get help and contact us',
                        color: AppColors.primarySkyBlue,
                        onTap: () {
                          Get.to(
                                  ()=>  HelpSupportScreen(),
                              transition:  Transition.rightToLeft
                          );
                        },
                      ),
                      _SettingsItem(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Privacy Policy',
                        subtitle: 'Read our privacy policy',
                        color: const Color(0xFF06B6D4),
                        onTap: () {
                          Get.to(
                                  ()=>  PrivacyPolicyScreen(),
                              transition:  Transition.rightToLeft
                          );
                        },
                      ),
                      _SettingsItem(
                        icon: Icons.description_outlined,
                        title: 'Terms of Service',
                        subtitle: 'View terms and conditions',
                        color: AppColors.mediumGrey,
                        onTap: () {
                          Get.to(
                                  ()=>  TermsConditionsScreen(),
                              transition:  Transition.rightToLeft
                          );
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: screenHeight * 0.03),

                  _buildMenuSection(
                    context,
                    title: 'Danger Zone',
                    items: [
                      _SettingsItem(
                        icon: Icons.delete_outline_rounded,
                        title: 'Delete Account',
                        subtitle: 'Permanently delete your account',
                        color: AppColors.error,
                        onTap: () {
                          _showDeleteAccountDialog(context);
                        },
                      ),
                      _SettingsItem(
                        icon: Icons.logout_rounded,
                        title: 'Logout',
                        subtitle: 'Sign out of your account',
                        color: AppColors.mediumGrey,
                        onTap: () {
                          _showLogoutDialog(context);
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: screenHeight * 0.05),

                  // App Version
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(
                      color: AppColors.mediumGrey,
                      // Responsive version text font size
                      fontSize: (12 * scaleFactor).clamp(10.0, 14.0),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;
    final languages = ['English', 'Urdu', 'Arabic', 'Spanish', 'French'];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          // Responsive content padding
          contentPadding: EdgeInsets.all(screenWidth * 0.05),
          title: Text(
            'Select Language',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
              // Responsive dialog title font size
              fontSize: (18 * scaleFactor).clamp(16.0, 20.0),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: languages.map((lang) {
              return RadioListTile<String>(
                title: Text(
                  lang,
                  style: TextStyle(
                    // Responsive radio option font size
                    fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                  ),
                ),
                value: lang,
                groupValue: _selectedLanguage,
                activeColor: AppColors.primaryNavy,
                onChanged: (value) {
                  setState(() {
                    _selectedLanguage = value!;
                  });
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildMenuSection(
      BuildContext context, {
        required String title,
        required List<_SettingsItem> items,
      }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          // Responsive section title padding
          padding: EdgeInsets.only(
            left: screenWidth * 0.01,
            bottom: screenWidth * 0.03,
          ),
          child: Text(
            title,
            style: TextStyle(
              // Responsive section title font size
              fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
              fontWeight: FontWeight.w600,
              color: AppColors.darkGrey,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkGrey.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == items.length - 1;

              return Column(
                children: [
                  _buildMenuItem(context, item),
                  if (!isLast)
                    Divider(
                      height: 1,
                      // Responsive divider indent
                      indent: screenWidth * 0.19,
                      color: AppColors.lightGrey,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(BuildContext context, _SettingsItem item) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        // Responsive menu item padding
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenWidth * 0.04,
        ),
        child: Row(
          children: [
            Container(
              // Responsive icon container padding
              padding: EdgeInsets.all(screenWidth * 0.025),
              decoration: BoxDecoration(
                color: item.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                item.icon,
                color: item.color,
                // Responsive icon size
                size: (24 * scaleFactor).clamp(20.0, 28.0),
              ),
            ),
            SizedBox(width: screenWidth * 0.04),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      // Responsive menu item title font size
                      fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  SizedBox(height: screenWidth * 0.005),
                  Text(
                    item.subtitle,
                    style: TextStyle(
                      // Responsive menu item subtitle font size
                      fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
                      color: AppColors.mediumGrey,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.mediumGrey,
              // Responsive chevron size
              size: (24 * scaleFactor).clamp(20.0, 28.0),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          // Responsive dialog padding
          contentPadding: EdgeInsets.all(screenWidth * 0.05),
          titlePadding: EdgeInsets.fromLTRB(
            screenWidth * 0.05,
            screenWidth * 0.05,
            screenWidth * 0.05,
            0,
          ),
          title: Text(
            'Logout',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
              // Responsive dialog title font size
              fontSize: (18 * scaleFactor).clamp(16.0, 20.0),
            ),
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyle(
              color: AppColors.darkGrey,
              // Responsive dialog content font size
              fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.mediumGrey,
                  fontWeight: FontWeight.w600,
                  // Responsive button text font size
                  fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _auth.logout();
                Get.offAll(()=> LoginScreen(),
                    transition: Transition.fade
                );
              },
              child: Text(
                'Logout',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                  // Responsive button text font size
                  fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final TextEditingController passwordController = TextEditingController();
    bool isDeleting = false;
    bool obscurePassword = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    color: AppColors.error,
                    size: 28,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Delete Account',
                      style: TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Are you sure you want to delete your account?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkGrey,
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.error.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'This action will:',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.error,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: 8),
                          _buildWarningItem('Permanently delete all your data'),
                          _buildWarningItem('Remove your health records'),
                          _buildWarningItem('Delete your diary entries'),
                          _buildWarningItem('Cannot be undone'),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Enter your password to confirm:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkGrey,
                      ),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        hintText: 'Enter your password',
                        prefixIcon: Icon(Icons.lock_outline, color: AppColors.error),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: AppColors.mediumGrey,
                          ),
                          onPressed: () {
                            setState(() {
                              obscurePassword = !obscurePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.error),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.error, width: 2),
                        ),
                        filled: true,
                        fillColor: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isDeleting
                      ? null
                      : () {
                          passwordController.dispose();
                          Navigator.of(dialogContext).pop();
                        },
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppColors.mediumGrey,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: isDeleting
                      ? null
                      : () async {
                          final password = passwordController.text.trim();

                          if (password.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Please enter your password'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }

                          setState(() {
                            isDeleting = true;
                          });

                          try {
                            final auth = Get.find<AuthController>();
                            final success = await auth.deleteAccount(password: password);

                            if (success) {
                              passwordController.dispose();
                              Navigator.of(dialogContext).pop();

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(Icons.check_circle, color: AppColors.white),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Account deleted successfully',
                                          style: TextStyle(fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: AppColors.success,
                                  duration: Duration(seconds: 3),
                                ),
                              );

                              Future.delayed(Duration(milliseconds: 500), () {
                                Get.offAll(() => LoginScreen(), transition: Transition.fade);
                              });
                            } else {
                              setState(() {
                                isDeleting = false;
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(Icons.error_outline, color: AppColors.white),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Failed to delete account. Please check your password.',
                                          style: TextStyle(fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: AppColors.error,
                                  duration: Duration(seconds: 3),
                                ),
                              );
                            }
                          } catch (e) {
                            setState(() {
                              isDeleting = false;
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: ${e.toString()}'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: AppColors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: isDeleting
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                          ),
                        )
                      : Text(
                          'Delete Forever',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

// Helper widget for warning items
Widget _buildWarningItem(String text) {
  return Padding(
    padding: EdgeInsets.only(bottom: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.close_rounded,
          size: 16,
          color: AppColors.error,
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.darkGrey,
            ),
          ),
        ),
      ],
    ),
  );
}
}

// Toggle Item Model
class _ToggleItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool value;
  final ValueChanged<bool> onChanged;

  _ToggleItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.value,
    required this.onChanged,
  });
}

// Settings Item Model
class _SettingsItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  _SettingsItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}