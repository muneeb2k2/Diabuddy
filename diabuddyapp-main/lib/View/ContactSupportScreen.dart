import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../const/AppColors.dart';

class ContactSupportScreen extends StatefulWidget {
  const ContactSupportScreen({super.key});

  @override
  State<ContactSupportScreen> createState() => _ContactSupportScreenState();
}

class _ContactSupportScreenState extends State<ContactSupportScreen> {
  String? _selectedIssue;
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _supportOptions = [
    {
      'title': 'I can\'t log in',
      'icon': Icons.login_outlined,
      'color': AppColors.error,
    },
    {
      'title': 'I forgot my password',
      'icon': Icons.lock_reset_outlined,
      'color': AppColors.primaryNavy,
    },
    {
      'title': 'I want to report a bug',
      'icon': Icons.bug_report_outlined,
      'color': AppColors.pastelOrange,
    },
    {
      'title': 'I need help understanding a feature',
      'icon': Icons.help_outline,
      'color': AppColors.pastelPurple,
    },
    {
      'title': 'Other (general help)',
      'icon': Icons.support_agent_outlined,
      'color': AppColors.success,
    },
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleSubmit() async {
    if (_selectedIssue == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select an issue type'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() => _isSubmitting = false);

    // Show success dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success, size: 28),
            const SizedBox(width: 12),
            const Text('Request Submitted'),
          ],
        ),
        content: const Text(
          'Thank you for contacting us! Our support team will get back to you within 24 hours.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to login
            },
            child: Text(
              'OK',
              style: TextStyle(
                color: AppColors.primaryNavy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth * 0.06;
    final scaleFactor = screenWidth / 375;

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
          'Contact Support',
          style: TextStyle(
            color: AppColors.white,
            fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Banner Section
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(screenWidth * 0.08),
                  bottomRight: Radius.circular(screenWidth * 0.08),
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: screenHeight * 0.04,
              ),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.support_agent,
                      size: screenWidth * 0.15,
                      color: AppColors.white,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    'We\'re Here to Help!',
                    style: TextStyle(
                      fontSize: (24 * scaleFactor).clamp(20.0, 28.0),
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'If you\'re facing any issue with logging in, using the app, or understanding any feature, we\'re here to help.',
                    style: TextStyle(
                      fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                      color: AppColors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            SizedBox(height: screenHeight * 0.03),

            // Main Content
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // How can we assist you section
                  Text(
                    'How can we assist you?',
                    style: TextStyle(
                      fontSize: (20 * scaleFactor).clamp(18.0, 24.0),
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'Select the issue you\'re experiencing',
                    style: TextStyle(
                      fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                      color: AppColors.mediumGrey,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  // Support Options List
                  ..._supportOptions.map((option) => _buildSupportOption(
                    context,
                    title: option['title'],
                    icon: option['icon'],
                    color: option['color'],
                    screenWidth: screenWidth,
                    screenHeight: screenHeight,
                    scaleFactor: scaleFactor,
                  )),

                  SizedBox(height: screenHeight * 0.03),

                  // Additional Message (Optional)
                  Text(
                    'Additional Details (Optional)',
                    style: TextStyle(
                      fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    controller: _messageController,
                    maxLines: 4,
                    style: TextStyle(
                      fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Describe your issue in detail...',
                      hintStyle: TextStyle(
                        fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                        color: AppColors.mediumGrey,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.lightGrey),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.lightGrey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.primaryNavy,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: AppColors.lightBlue,
                      contentPadding: EdgeInsets.all(screenWidth * 0.04),
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.03),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryNavy,
                        foregroundColor: AppColors.white,
                        disabledBackgroundColor: AppColors.mediumGrey,
                        padding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: _isSubmitting
                          ? SizedBox(
                        height: (20 * scaleFactor).clamp(18.0, 22.0),
                        width: (20 * scaleFactor).clamp(18.0, 22.0),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.white,
                          ),
                        ),
                      )
                          : Text(
                        'Submit Request',
                        style: TextStyle(
                          fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.04),

                  // Support Channels Section
                  Container(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.pastelMint.withOpacity(0.3),
                          AppColors.lightBlue.withOpacity(0.3),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.pastelMint,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.contact_support_outlined,
                              color: AppColors.primaryNavy,
                              size: (24 * scaleFactor).clamp(20.0, 28.0),
                            ),
                            SizedBox(width: screenWidth * 0.02),
                            Text(
                              'Support Channels',
                              style: TextStyle(
                                fontSize: (18 * scaleFactor).clamp(16.0, 20.0),
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.02),

                        // Email Support
                        _buildContactMethod(
                          context,
                          icon: Icons.email_outlined,
                          title: 'Email Support',
                          value: 'support@diabuddy.com',
                          onTap: () => _copyToClipboard(
                            'support@diabuddy.com',
                            'Email',
                          ),
                          screenWidth: screenWidth,
                          scaleFactor: scaleFactor,
                        ),

                        Divider(height: screenHeight * 0.03),

                        // Phone Support
                        _buildContactMethod(
                          context,
                          icon: Icons.phone_outlined,
                          title: 'Phone Support',
                          value: '+92 300 0000000',
                          onTap: () => _copyToClipboard(
                            '+92 300 0000000',
                            'Phone number',
                          ),
                          screenWidth: screenWidth,
                          scaleFactor: scaleFactor,
                        ),

                        Divider(height: screenHeight * 0.03),

                        // Chat Support
                        _buildContactMethod(
                          context,
                          icon: Icons.chat_bubble_outline,
                          title: 'Live Chat',
                          value: 'Available inside the app',
                          subtitle: 'Tap to start chatting',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Chat support coming soon!'),
                                backgroundColor: AppColors.primaryNavy,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          screenWidth: screenWidth,
                          scaleFactor: scaleFactor,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.03),

                  // Response Time Info
                  Container(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    decoration: BoxDecoration(
                      color: AppColors.pastelYellow.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.pastelYellow,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          color: AppColors.pastelOrange,
                          size: (24 * scaleFactor).clamp(20.0, 28.0),
                        ),
                        SizedBox(width: screenWidth * 0.03),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Response Time',
                                style: TextStyle(
                                  fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkGrey,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'We usually reply within 24 hours',
                                style: TextStyle(
                                  fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
                                  color: AppColors.darkGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.04),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportOption(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Color color,
        required double screenWidth,
        required double screenHeight,
        required double scaleFactor,
      }) {
    final isSelected = _selectedIssue == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIssue = title;
        });
      },
      child: Container(
        margin: EdgeInsets.only(bottom: screenHeight * 0.015),
        padding: EdgeInsets.all(screenWidth * 0.04),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.1)
              : AppColors.lightBlue.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : AppColors.lightGrey,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(screenWidth * 0.025),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: (24 * scaleFactor).clamp(20.0, 28.0),
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: (15 * scaleFactor).clamp(13.0, 17.0),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? color : AppColors.darkGrey,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: color,
                size: (24 * scaleFactor).clamp(20.0, 28.0),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactMethod(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String value,
        String? subtitle,
        required VoidCallback onTap,
        required double screenWidth,
        required double scaleFactor,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: screenWidth * 0.01),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(screenWidth * 0.025),
              decoration: BoxDecoration(
                color: AppColors.primaryNavy.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: AppColors.primaryNavy,
                size: (22 * scaleFactor).clamp(18.0, 26.0),
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: (11 * scaleFactor).clamp(9.0, 13.0),
                        color: AppColors.mediumGrey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.content_copy,
              color: AppColors.mediumGrey,
              size: (18 * scaleFactor).clamp(16.0, 20.0),
            ),
          ],
        ),
      ),
    );
  }
}