import 'package:flutter/material.dart';
import '../const/AppColors.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 300 && !_showScrollToTop) {
        setState(() => _showScrollToTop = true);
      } else if (_scrollController.offset <= 300 && _showScrollToTop) {
        setState(() => _showScrollToTop = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Privacy Policy',
          style: TextStyle(
            color: AppColors.white,
            // Responsive font size for app bar title
            fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          ListView(
            controller: _scrollController,
            // Responsive padding for entire list
            padding: EdgeInsets.all(screenWidth * 0.05),
            children: [
              // Header Icon
              _buildHeaderIcon(screenWidth, scaleFactor),

              SizedBox(height: screenHeight * 0.03),

              // Introduction
              _buildIntroduction(screenWidth, scaleFactor),

              SizedBox(height: screenHeight * 0.03),

              // Section 1: Information We Collect
              _buildSection(
                context,
                number: '1',
                title: 'Information We Collect',
                icon: Icons.info_outline_rounded,
                children: [
                  _buildSubSection(
                    context,
                    title: 'a. Personal Information',
                    content: 'Information you provide voluntarily, such as:',
                    items: [
                      'Name',
                      'Email address',
                      'Phone number',
                      'Account details',
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  _buildSubSection(
                    context,
                    title: 'b. Non-Personal Information',
                    content: 'Automatically collected data such as:',
                    items: [
                      'Device type',
                      'Operating system',
                      'App performance data',
                      'Usage statistics',
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  _buildSubSection(
                    context,
                    title: 'c. Permissions',
                    content: 'Depending on the features you use, the app may request access to:',
                    items: [
                      'Storage',
                      'Camera',
                      'Microphone',
                      'Location',
                    ],
                    footer: 'You may allow or deny these permissions.',
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 2: How We Use Your Information
              _buildSection(
                context,
                number: '2',
                title: 'How We Use Your Information',
                icon: Icons.verified_user_outlined,
                children: [
                  _buildSubSection(
                    context,
                    content: 'Your information may be used to:',
                    items: [
                      'Improve app performance and user experience',
                      'Provide core app features',
                      'Personalize content or settings',
                      'Communicate updates or important notifications',
                      'Maintain security and prevent misuse',
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildHighlightBox(
                    context,
                    'We do not sell or rent your personal data to any third party.',
                    AppColors.success,
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 3: Data Storage & Security
              _buildSection(
                context,
                number: '3',
                title: 'Data Storage & Security',
                icon: Icons.lock_outline_rounded,
                children: [
                  _buildSubSection(
                    context,
                    content: 'We take reasonable measures to protect your data from:',
                    items: [
                      'Unauthorized access',
                      'Data loss',
                      'Misuse',
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildHighlightBox(
                    context,
                    'However, no method of transmission or storage is 100% secure.',
                    AppColors.warning,
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 4: Third-Party Services
              _buildSection(
                context,
                number: '4',
                title: 'Third-Party Services',
                icon: Icons.share_outlined,
                children: [
                  _buildSubSection(
                    context,
                    content: 'Our app may use third-party tools such as:',
                    items: [
                      'Analytics services',
                      'Cloud storage services',
                      'Authentication providers',
                    ],
                    footer: 'These services have their own privacy policies, and we recommend reviewing them.',
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 5: Children's Privacy
              _buildSection(
                context,
                number: '5',
                title: 'Children\'s Privacy',
                icon: Icons.child_care_outlined,
                children: [
                  _buildSubSection(
                    context,
                    content: 'We do not knowingly collect personal information from children under the age of 13. If such information is discovered, it will be deleted immediately.',
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 6: Your Rights
              _buildSection(
                context,
                number: '6',
                title: 'Your Rights',
                icon: Icons.gavel_rounded,
                children: [
                  _buildSubSection(
                    context,
                    content: 'You may:',
                    items: [
                      'Access your data',
                      'Request deletion',
                      'Update or correct your information',
                      'Withdraw permissions at any time',
                    ],
                    footer: 'You can manage permissions directly from your device settings.',
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 7: Changes to This Policy
              _buildSection(
                context,
                number: '7',
                title: 'Changes to This Policy',
                icon: Icons.update_rounded,
                children: [
                  _buildSubSection(
                    context,
                    content: 'We may update this Privacy Policy from time to time. Changes will be posted within the app.',
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.04),

              // Last Updated
              _buildLastUpdated(context),

              SizedBox(height: screenHeight * 0.025),
            ],
          ),

          // Scroll to Top Button - Responsive positioning
          if (_showScrollToTop)
            Positioned(
              right: screenWidth * 0.05,
              bottom: screenHeight * 0.025,
              child: FloatingActionButton(
                onPressed: _scrollToTop,
                backgroundColor: AppColors.primaryNavy,
                // Responsive FAB size
                mini: screenWidth < 360,
                child: Icon(
                  Icons.arrow_upward,
                  color: AppColors.white,
                  size: screenWidth < 360 ? 20 : 24,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderIcon(double screenWidth, double scaleFactor) {
    return Center(
      child: Container(
        // Responsive icon container size
        width: (100 * scaleFactor).clamp(80.0, 120.0),
        height: (100 * scaleFactor).clamp(80.0, 120.0),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryNavy.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Icon(
          Icons.privacy_tip_rounded,
          // Responsive icon size
          size: (50 * scaleFactor).clamp(40.0, 60.0),
          color: AppColors.white,
        ),
      ),
    );
  }

  Widget _buildIntroduction(double screenWidth, double scaleFactor) {
    return Container(
      // Responsive padding
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.lightBlue,
            AppColors.softSkyBlue.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primarySkyBlue.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            'Privacy Policy',
            style: TextStyle(
              // Responsive title font size
              fontSize: (24 * scaleFactor).clamp(20.0, 28.0),
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenWidth * 0.03),
          Text(
            'We respect your privacy and are committed to protecting your personal information. This Privacy Policy explains how our app collects, uses, and safeguards your data.',
            textAlign: TextAlign.center,
            style: TextStyle(
              // Responsive body font size
              fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
              color: AppColors.darkGrey,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
      BuildContext context, {
        required String number,
        required String title,
        required IconData icon,
        required List<Widget> children,
      }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            // Responsive padding for section header
            padding: EdgeInsets.all(screenWidth * 0.05),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryNavy,
                  AppColors.primaryNavy.withOpacity(0.8),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  // Responsive number badge size
                  width: (40 * scaleFactor).clamp(35.0, 45.0),
                  height: (40 * scaleFactor).clamp(35.0, 45.0),
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      number,
                      style: TextStyle(
                        // Responsive number font size
                        fontSize: (18 * scaleFactor).clamp(16.0, 20.0),
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      // Responsive section title font size
                      fontSize: (18 * scaleFactor).clamp(16.0, 20.0),
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                ),
                Icon(
                  icon,
                  color: AppColors.white,
                  // Responsive icon size
                  size: (24 * scaleFactor).clamp(20.0, 28.0),
                ),
              ],
            ),
          ),

          // Section Content
          Padding(
            // Responsive content padding
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubSection(
      BuildContext context, {
        String? title,
        String? content,
        List<String>? items,
        String? footer,
      }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title,
            style: TextStyle(
              // Responsive subsection title font size
              fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
              fontWeight: FontWeight.w600,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenWidth * 0.02),
        ],
        if (content != null) ...[
          Text(
            content,
            style: TextStyle(
              // Responsive content font size
              fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
              color: AppColors.darkGrey,
              height: 1.6,
            ),
          ),
          if (items != null) SizedBox(height: screenWidth * 0.02),
        ],
        if (items != null)
          ...items.map((item) => Padding(
            // Responsive bullet point indent
            padding: EdgeInsets.only(
              left: screenWidth * 0.04,
              bottom: screenWidth * 0.015,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.only(top: screenWidth * 0.02),
                  // Responsive bullet size
                  width: (6 * scaleFactor).clamp(5.0, 7.0),
                  height: (6 * scaleFactor).clamp(5.0, 7.0),
                  decoration: BoxDecoration(
                    color: AppColors.primarySkyBlue,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      // Responsive bullet text font size
                      fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                      color: AppColors.darkGrey,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          )),
        if (footer != null) ...[
          SizedBox(height: screenWidth * 0.02),
          Text(
            footer,
            style: TextStyle(
              // Responsive footer font size
              fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
              color: AppColors.mediumGrey,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHighlightBox(BuildContext context, String text, Color color) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Container(
      // Responsive padding for highlight box
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: color,
            // Responsive icon size
            size: (20 * scaleFactor).clamp(18.0, 22.0),
          ),
          SizedBox(width: screenWidth * 0.03),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                // Responsive highlight text font size
                fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
                color: AppColors.darkGrey,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastUpdated(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Center(
      child: Container(
        // Responsive padding for last updated badge
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.05,
          vertical: screenWidth * 0.03,
        ),
        decoration: BoxDecoration(
          color: AppColors.lightBlue,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.primarySkyBlue.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_today_rounded,
              color: AppColors.primaryNavy,
              // Responsive calendar icon size
              size: (16 * scaleFactor).clamp(14.0, 18.0),
            ),
            SizedBox(width: screenWidth * 0.02),
            Text(
              'Last Updated: November 2024',
              style: TextStyle(
                // Responsive date font size
                fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
                color: AppColors.primaryNavy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}