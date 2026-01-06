import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../const/AppColors.dart';

class TermsConditionsScreen extends StatefulWidget {
  const TermsConditionsScreen({super.key});

  @override
  State<TermsConditionsScreen> createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen> {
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
          'Terms & Conditions',
          style: TextStyle(
            color: AppColors.white,
            // Responsive app bar title font size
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
            // Responsive list padding
            padding: EdgeInsets.all(screenWidth * 0.05),
            children: [
              // Header Icon
              _buildHeaderIcon(screenWidth, scaleFactor),

              SizedBox(height: screenHeight * 0.03),

              // Introduction
              _buildIntroduction(screenWidth, scaleFactor),

              SizedBox(height: screenHeight * 0.03),

              // Section 1: Acceptance of Terms
              _buildSection(
                context,
                number: '1',
                title: 'Acceptance of Terms',
                icon: Icons.check_circle_outline,
                children: [
                  _buildParagraph(
                    context,
                    'By downloading, accessing, or using this app, you agree to follow these Terms & Conditions. If you do not agree, please discontinue use of the app.',
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 2: Use of the App
              _buildSection(
                context,
                number: '2',
                title: 'Use of the App',
                icon: Icons.phonelink_setup_rounded,
                children: [
                  _buildSubSection(
                    context,
                    content: 'You agree to use the app only for:',
                    items: [
                      'Legal purposes',
                      'Personal and non-commercial use',
                      'Activities that do not violate any laws or regulations',
                    ],
                    isPositive: true,
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  _buildSubSection(
                    context,
                    content: 'You must not:',
                    items: [
                      'Modify, copy, or distribute app content',
                      'Attempt to hack, reverse engineer, or disrupt the app',
                      'Use the app to upload harmful, abusive, or illegal content',
                    ],
                    isPositive: false,
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 3: User Accounts
              _buildSection(
                context,
                number: '3',
                title: 'User Accounts',
                icon: Icons.account_circle_outlined,
                children: [
                  _buildParagraph(
                    context,
                    'If the app requires you to create an account:',
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildSubSection(
                    context,
                    items: [
                      'You are responsible for keeping your login information secure',
                      'You must provide accurate and up-to-date information',
                      'You must notify us immediately if you suspect unauthorized access',
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildHighlightBox(
                    context,
                    'We reserve the right to suspend or terminate accounts that violate our policies.',
                    AppColors.warning,
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 4: Intellectual Property
              _buildSection(
                context,
                number: '4',
                title: 'Intellectual Property',
                icon: Icons.copyright_outlined,
                children: [
                  _buildParagraph(
                    context,
                    'All content, logos, design, text, and features within the app are owned by us or our licensors. You may not reuse or reproduce any part of the app without permission.',
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 5: Third-Party Services
              _buildSection(
                context,
                number: '5',
                title: 'Third-Party Services',
                icon: Icons.extension_outlined,
                children: [
                  _buildSubSection(
                    context,
                    content: 'The app may use third-party services such as:',
                    items: [
                      'Analytics tools',
                      'Advertisements',
                      'Cloud storage',
                      'Authentication services',
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildParagraph(
                    context,
                    'These services have their own terms and privacy policies. We are not responsible for their content or practices.',
                    style: TextStyle(
                      fontSize: (13 * scaleFactor).clamp(11.0, 15.0),
                      color: AppColors.mediumGrey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 6: Limitation of Liability
              _buildSection(
                context,
                number: '6',
                title: 'Limitation of Liability',
                icon: Icons.warning_amber_outlined,
                children: [
                  _buildSubSection(
                    context,
                    content: 'We are not responsible for:',
                    items: [
                      'Any damages or losses caused by the use of the app',
                      'Inaccurate information',
                      'Service interruptions',
                      'Unauthorized access by third parties',
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildHighlightBox(
                    context,
                    'You use the app at your own risk.',
                    AppColors.error,
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 7: Changes to the App
              _buildSection(
                context,
                number: '7',
                title: 'Changes to the App',
                icon: Icons.update_rounded,
                children: [
                  _buildParagraph(
                    context,
                    'We may update, improve, or remove features at any time without notice. We may also modify these Terms & Conditions when necessary.',
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildHighlightBox(
                    context,
                    'Continued use of the app means you accept the updated terms.',
                    AppColors.primaryNavy,
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 8: Termination
              _buildSection(
                context,
                number: '8',
                title: 'Termination',
                icon: Icons.cancel_outlined,
                children: [
                  _buildSubSection(
                    context,
                    content: 'We may suspend or terminate your access to the app if:',
                    items: [
                      'You violate these terms',
                      'You misuse features',
                      'You engage in harmful or illegal activity',
                    ],
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 9: Governing Law
              _buildSection(
                context,
                number: '9',
                title: 'Governing Law',
                icon: Icons.gavel_rounded,
                children: [
                  _buildParagraph(
                    context,
                    'These Terms & Conditions are governed by applicable local laws. Any disputes will be handled according to legal guidelines in your region.',
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.03),

              // Section 10: Contact Us
              _buildSection(
                context,
                number: '10',
                title: 'Contact Us',
                icon: Icons.contact_support_outlined,
                children: [
                  _buildParagraph(
                    context,
                    'If you have any questions about these Terms & Conditions, please contact us at:',
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  _buildContactInfo(context),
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
          Icons.description_rounded,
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
            'Terms & Conditions',
            style: TextStyle(
              // Responsive title font size
              fontSize: (24 * scaleFactor).clamp(20.0, 28.0),
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenWidth * 0.03),
          Text(
            'Welcome to our app. By using our application, you agree to the terms outlined below. Please read them carefully before using the app.',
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

  Widget _buildParagraph(BuildContext context, String text, {TextStyle? style}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Text(
      text,
      style: style ??
          TextStyle(
            // Responsive paragraph font size
            fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
            color: AppColors.darkGrey,
            height: 1.6,
          ),
    );
  }

  Widget _buildSubSection(
      BuildContext context, {
        String? content,
        List<String>? items,
        bool? isPositive,
      }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
            // Responsive bullet indent
            padding: EdgeInsets.only(
              left: screenWidth * 0.04,
              bottom: screenWidth * 0.015,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.only(top: screenWidth * 0.02),
                  child: Icon(
                    isPositive == true
                        ? Icons.check_circle
                        : isPositive == false
                        ? Icons.cancel
                        : Icons.circle,
                    // Responsive icon size
                    size: isPositive != null
                        ? (16 * scaleFactor).clamp(14.0, 18.0)
                        : (6 * scaleFactor).clamp(5.0, 7.0),
                    color: isPositive == true
                        ? AppColors.success
                        : isPositive == false
                        ? AppColors.error
                        : AppColors.primarySkyBlue,
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      // Responsive item text font size
                      fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                      color: AppColors.darkGrey,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          )),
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
                color: color == AppColors.primaryNavy ? color : AppColors.darkGrey,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfo(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      children: [
        _buildContactCard(
          context,
          icon: Icons.email_outlined,
          label: 'Email',
          value: 'yourappsupport@email.com',
          onTap: () => _copyToClipboard('yourappsupport@email.com', 'Email'),
        ),
        SizedBox(height: screenHeight * 0.015),
        _buildContactCard(
          context,
          icon: Icons.phone_outlined,
          label: 'Phone',
          value: '+000-000-0000',
          onTap: () => _copyToClipboard('+000-000-0000', 'Phone number'),
        ),
      ],
    );
  }

  Widget _buildContactCard(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
        required VoidCallback onTap,
      }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        // Responsive padding for contact card
        padding: EdgeInsets.all(screenWidth * 0.04),
        decoration: BoxDecoration(
          color: AppColors.lightBlue,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primarySkyBlue.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              // Responsive icon container padding
              padding: EdgeInsets.all(screenWidth * 0.025),
              decoration: BoxDecoration(
                color: AppColors.primaryNavy.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: AppColors.primaryNavy,
                // Responsive icon size
                size: (20 * scaleFactor).clamp(18.0, 22.0),
              ),
            ),
            SizedBox(width: screenWidth * 0.04),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      // Responsive label font size
                      fontSize: (12 * scaleFactor).clamp(10.0, 14.0),
                      color: AppColors.mediumGrey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: screenWidth * 0.005),
                  Text(
                    value,
                    style: TextStyle(
                      // Responsive value font size
                      fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.content_copy_rounded,
              color: AppColors.primaryNavy,
              // Responsive copy icon size
              size: (18 * scaleFactor).clamp(16.0, 20.0),
            ),
          ],
        ),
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