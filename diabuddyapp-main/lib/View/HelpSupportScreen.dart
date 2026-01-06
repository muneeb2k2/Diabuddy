import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../const/AppColors.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final List<FAQItem> faqs = [
    FAQItem(
      question: 'How do I add a new diary entry?',
      answer:
      'Go to Add (+) in the bottom menu and select the category (glucose, weight, diet, etc.). After filling the details, tap Done.',
      icon: Icons.add_circle_outline,
    ),
    FAQItem(
      question: 'How can I edit my profile?',
      answer:
      'Go to Settings → User Profile to update your name, profile photo, height, or weight.',
      icon: Icons.person_outline,
    ),
    FAQItem(
      question: 'How do I change my password?',
      answer:
      'Open Settings → Change Password. Enter your old password and create a new one.',
      icon: Icons.lock_outline,
    ),
    FAQItem(
      question: 'Can I delete my account?',
      answer:
      'Yes. Go to Settings → Delete Account. Please note: this action is permanent.',
      icon: Icons.delete_outline,
    ),
    FAQItem(
      question: 'How do I talk to the chatbot?',
      answer:
      'Tap the Chatbot icon from the bottom navigation bar. Type your question and press send.',
      icon: Icons.chat_bubble_outline,
    ),
  ];

  int? expandedFAQIndex;

  @override
  Widget build(BuildContext context) {
    // 🎯 Get screen dimensions for responsive design
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // 📱 Determine device type based on width
    final bool isTablet = screenWidth > 600;
    final bool isLargeTablet = screenWidth > 900;

    // 📐 Calculate responsive padding (smaller on phones, larger on tablets)
    final horizontalPadding = screenWidth * 0.05; // 5% of screen width
    final verticalPadding = screenHeight * 0.025; // 2.5% of screen height

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryNavy,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppColors.white,
            size: screenWidth * 0.06, // Responsive icon size (6% of width)
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Help & Support',
          style: TextStyle(
            color: AppColors.white,
            fontSize: screenWidth * 0.05, // Responsive font (5% of width)
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        // 📏 Responsive padding that adapts to screen size
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding.clamp(16.0, 40.0), // Min 16, Max 40
          vertical: verticalPadding.clamp(16.0, 30.0),
        ),
        children: [
          // Header Icon - Responsive size
          _buildHeaderIcon(screenWidth, screenHeight),

          SizedBox(height: screenHeight * 0.03), // 3% of screen height

          // FAQs Section
          _buildSectionTitle(
            'Frequently Asked Questions',
            Icons.help_outline_rounded,
            screenWidth,
          ),
          SizedBox(height: screenHeight * 0.02),
          _buildFAQsList(screenWidth, screenHeight, isTablet),

          SizedBox(height: screenHeight * 0.04),

          // Contact Support Section
          _buildSectionTitle(
            'Contact Support',
            Icons.support_agent_rounded,
            screenWidth,
          ),
          SizedBox(height: screenHeight * 0.02),
          _buildContactSupportCard(screenWidth, screenHeight, isTablet),

          SizedBox(height: screenHeight * 0.04),

          // Report a Problem Section
          _buildSectionTitle(
            'Report a Problem',
            Icons.report_problem_outlined,
            screenWidth,
          ),
          SizedBox(height: screenHeight * 0.02),
          _buildReportProblemButton(screenWidth, screenHeight),

          SizedBox(height: screenHeight * 0.04),

          // Community Guidelines Section
          _buildSectionTitle(
            'Community Guidelines',
            Icons.gavel_rounded,
            screenWidth,
          ),
          SizedBox(height: screenHeight * 0.02),
          _buildCommunityGuidelines(screenWidth, screenHeight),

          SizedBox(height: screenHeight * 0.04),

          // App Version
          _buildAppVersion(screenWidth),

          SizedBox(height: screenHeight * 0.025),
        ],
      ),
    );
  }

  // 🎨 Responsive Header Icon
  Widget _buildHeaderIcon(double screenWidth, double screenHeight) {
    // Icon size scales with screen width (10-15% range)
    final iconContainerSize = (screenWidth * 0.25).clamp(80.0, 140.0);
    final iconSize = iconContainerSize * 0.5; // Icon is 50% of container

    return Center(
      child: Container(
        width: iconContainerSize,
        height: iconContainerSize,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryNavy.withOpacity(0.3),
              blurRadius: screenWidth * 0.05, // Responsive blur
              offset: Offset(0, screenHeight * 0.015),
            ),
          ],
        ),
        child: Icon(
          Icons.help_center_rounded,
          size: iconSize,
          color: AppColors.white,
        ),
      ),
    );
  }

  // 📑 Responsive Section Title
  Widget _buildSectionTitle(String title, IconData icon, double screenWidth) {
    final fontSize = (screenWidth * 0.045).clamp(16.0, 22.0);
    final iconSize = (screenWidth * 0.05).clamp(18.0, 24.0);

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(screenWidth * 0.02),
          decoration: BoxDecoration(
            color: AppColors.primaryNavy.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primaryNavy, size: iconSize),
        ),
        SizedBox(width: screenWidth * 0.03),
        Flexible(
          child: Text(
            title,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
        ),
      ],
    );
  }

  // 📋 Responsive FAQs List
  Widget _buildFAQsList(double screenWidth, double screenHeight, bool isTablet) {
    // On tablets, show 2 columns if space allows
    if (isTablet && screenWidth > 900) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 3.5, // Adjust card height
        ),
        itemCount: faqs.length,
        itemBuilder: (context, index) {
          return _buildFAQCard(faqs[index], index, screenWidth, screenHeight);
        },
      );
    }

    // Default list view for phones and smaller tablets
    return Column(
      children: List.generate(faqs.length, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: screenHeight * 0.015),
          child: _buildFAQCard(faqs[index], index, screenWidth, screenHeight),
        );
      }),
    );
  }

  // 💬 Responsive FAQ Card
  Widget _buildFAQCard(FAQItem faq, int index, double screenWidth, double screenHeight) {
    final isExpanded = expandedFAQIndex == index;
    final questionFontSize = (screenWidth * 0.038).clamp(14.0, 18.0);
    final answerFontSize = (screenWidth * 0.035).clamp(13.0, 16.0);
    final iconSize = (screenWidth * 0.05).clamp(18.0, 24.0);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() {
                expandedFAQIndex = isExpanded ? null : index;
              });
            },
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.04), // 4% padding
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(screenWidth * 0.02),
                        decoration: BoxDecoration(
                          color: AppColors.lightBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          faq.icon,
                          color: AppColors.primaryNavy,
                          size: iconSize,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: Text(
                          faq.question,
                          style: TextStyle(
                            fontSize: questionFontSize,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkGrey,
                          ),
                        ),
                      ),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primaryNavy,
                        size: iconSize,
                      ),
                    ],
                  ),
                  if (isExpanded) ...[
                    SizedBox(height: screenHeight * 0.015),
                    Container(
                      padding: EdgeInsets.all(screenWidth * 0.03),
                      decoration: BoxDecoration(
                        color: AppColors.lightBlue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        faq.answer,
                        style: TextStyle(
                          fontSize: answerFontSize,
                          color: AppColors.darkGrey,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 📞 Responsive Contact Support Card
  Widget _buildContactSupportCard(double screenWidth, double screenHeight, bool isTablet) {
    final fontSize = (screenWidth * 0.035).clamp(13.0, 16.0);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(screenWidth * 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'If you need more help, you can contact us:',
            style: TextStyle(
              fontSize: fontSize,
              color: AppColors.mediumGrey,
              height: 1.5,
            ),
          ),
          SizedBox(height: screenHeight * 0.025),
          _buildContactItem(
            icon: Icons.email_outlined,
            label: 'Email',
            value: 'support@diabuddy.com',
            screenWidth: screenWidth,
            screenHeight: screenHeight,
            onTap: () {
              Clipboard.setData(const ClipboardData(text: 'support@diabuddy.com'));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Email copied to clipboard'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          SizedBox(height: screenHeight * 0.02),
          _buildContactItem(
            icon: Icons.access_time_rounded,
            label: 'Response Time',
            value: 'Within 24–48 hours',
            screenWidth: screenWidth,
            screenHeight: screenHeight,
            onTap: null,
          ),
        ],
      ),
    );
  }

  // 📧 Responsive Contact Item
  Widget _buildContactItem({
    required IconData icon,
    required String label,
    required String value,
    required double screenWidth,
    required double screenHeight,
    VoidCallback? onTap,
  }) {
    final labelFontSize = (screenWidth * 0.03).clamp(11.0, 14.0);
    final valueFontSize = (screenWidth * 0.035).clamp(13.0, 16.0);
    final iconSize = (screenWidth * 0.045).clamp(16.0, 20.0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.all(screenWidth * 0.03),
        decoration: BoxDecoration(
          color: AppColors.lightBlue,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(screenWidth * 0.02),
              decoration: BoxDecoration(
                color: AppColors.primaryNavy.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, color: AppColors.primaryNavy, size: iconSize),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: labelFontSize,
                      color: AppColors.mediumGrey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: valueFontSize,
                      color: AppColors.darkGrey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.content_copy_rounded,
                color: AppColors.primaryNavy,
                size: iconSize,
              ),
          ],
        ),
      ),
    );
  }

  // 🐛 Responsive Report Problem Button
  Widget _buildReportProblemButton(double screenWidth, double screenHeight) {
    final fontSize = (screenWidth * 0.04).clamp(14.0, 18.0);
    final iconSize = (screenWidth * 0.05).clamp(18.0, 24.0);
    final verticalPadding = (screenHeight * 0.02).clamp(14.0, 20.0);

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNavy.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          _showReportIssueDialog();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bug_report_outlined, color: AppColors.white, size: iconSize),
            SizedBox(width: screenWidth * 0.03),
            Text(
              'Report an Issue',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 📜 Responsive Community Guidelines
  Widget _buildCommunityGuidelines(double screenWidth, double screenHeight) {
    final guidelines = [
      'Be respectful when interacting with the chatbot',
      'Do not misuse health advice',
      'Always confirm medical instructions with your doctor',
    ];

    final fontSize = (screenWidth * 0.035).clamp(13.0, 16.0);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(screenWidth * 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(guidelines.length, (index) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == guidelines.length - 1 ? 0 : screenHeight * 0.015,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  width: screenWidth * 0.015,
                  height: screenWidth * 0.015,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryNavy,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Text(
                    guidelines[index],
                    style: TextStyle(
                      fontSize: fontSize,
                      color: AppColors.darkGrey,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ℹ️ Responsive App Version
  Widget _buildAppVersion(double screenWidth) {
    final fontSize = (screenWidth * 0.033).clamp(12.0, 15.0);
    final iconSize = (screenWidth * 0.045).clamp(16.0, 20.0);

    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.05,
          vertical: screenWidth * 0.03,
        ),
        decoration: BoxDecoration(
          color: AppColors.lightBlue,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.info_outline, color: AppColors.primaryNavy, size: iconSize),
            SizedBox(width: screenWidth * 0.02),
            Text(
              'Version 1.0.0',
              style: TextStyle(
                fontSize: fontSize,
                color: AppColors.primaryNavy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 📝 Responsive Report Issue Dialog
  void _showReportIssueDialog() {
    final formKey = GlobalKey<FormState>();
    String? selectedIssueType;
    final descriptionController = TextEditingController();

    final issueTypes = [
      'Technical Issue',
      'Login Problem',
      'Data Sync Error',
      'Feature Request',
      'Other',
    ];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        // 📱 Get screen dimensions inside dialog
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;
        final dialogWidth = screenWidth > 600 ? 500.0 : screenWidth * 0.9;

        final titleFontSize = (screenWidth * 0.05).clamp(18.0, 24.0);
        final labelFontSize = (screenWidth * 0.035).clamp(13.0, 16.0);
        final buttonFontSize = (screenWidth * 0.038).clamp(14.0, 17.0);

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return Container(
                width: dialogWidth,
                constraints: BoxConstraints(
                  maxHeight: screenHeight * 0.8, // Max 80% of screen height
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      padding: EdgeInsets.all(screenWidth * 0.05),
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.bug_report_rounded,
                            color: AppColors.white,
                            size: (screenWidth * 0.07).clamp(24.0, 32.0),
                          ),
                          SizedBox(width: screenWidth * 0.03),
                          Expanded(
                            child: Text(
                              'Report an Issue',
                              style: TextStyle(
                                fontSize: titleFontSize,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              color: AppColors.white,
                              size: (screenWidth * 0.06).clamp(20.0, 26.0),
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),

                    // Form Content
                    Flexible(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(screenWidth * 0.05),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Issue Type',
                                style: TextStyle(
                                  fontSize: labelFontSize,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkGrey,
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.lightGrey,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: DropdownButtonFormField<String>(
                                  initialValue: selectedIssueType,
                                  style: TextStyle(
                                    fontSize: labelFontSize,
                                    color: AppColors.darkGrey,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Select issue type',
                                    hintStyle: TextStyle(fontSize: labelFontSize),
                                    border: const OutlineInputBorder(
                                      borderRadius: BorderRadius.all(Radius.circular(12)),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.04,
                                      vertical: screenHeight * 0.015,
                                    ),
                                  ),
                                  items: issueTypes.map((String type) {
                                    return DropdownMenuItem<String>(
                                      value: type,
                                      child: Text(type),
                                    );
                                  }).toList(),
                                  onChanged: (String? newValue) {
                                    setDialogState(() {
                                      selectedIssueType = newValue;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please select an issue type';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.025),
                              Text(
                                'Description',
                                style: TextStyle(
                                  fontSize: labelFontSize,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkGrey,
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.lightGrey,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextFormField(
                                  controller: descriptionController,
                                  maxLines: 5,
                                  style: TextStyle(fontSize: labelFontSize),
                                  decoration: InputDecoration(
                                    hintText: 'Describe your issue in detail...',
                                    hintStyle: TextStyle(fontSize: labelFontSize),
                                    border: const OutlineInputBorder(
                                      borderRadius: BorderRadius.all(Radius.circular(12)),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: EdgeInsets.all(screenWidth * 0.04),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please describe the issue';
                                    }
                                    if (value.trim().length < 10) {
                                      return 'Please provide more details (min 10 characters)';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.025),
                              Container(
                                padding: EdgeInsets.all(screenWidth * 0.03),
                                decoration: BoxDecoration(
                                  color: AppColors.lightBlue,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.primarySkyBlue.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: AppColors.primaryNavy,
                                      size: (screenWidth * 0.05).clamp(18.0, 22.0),
                                    ),
                                    SizedBox(width: screenWidth * 0.02),
                                    Expanded(
                                      child: Text(
                                        'Optional: You can attach a screenshot via email',
                                        style: TextStyle(
                                          fontSize: (screenWidth * 0.03).clamp(11.0, 14.0),
                                          color: AppColors.darkGrey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Buttons
                    Container(
                      padding: EdgeInsets.all(screenWidth * 0.05),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        border: Border(
                          top: BorderSide(
                            color: AppColors.mediumGrey.withOpacity(0.2),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  vertical: (screenHeight * 0.018).clamp(12.0, 16.0),
                                ),
                                side: const BorderSide(color: AppColors.mediumGrey),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: buttonFontSize,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkGrey,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.03),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  if (formKey.currentState!.validate()) {
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Issue reported successfully!'),
                                        backgroundColor: AppColors.success,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                    descriptionController.dispose();
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.symmetric(
                                    vertical: (screenHeight * 0.018).clamp(12.0, 16.0),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  'Submit',
                                  style: TextStyle(
                                    fontSize: buttonFontSize,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class FAQItem {
  final String question;
  final String answer;
  final IconData icon;

  FAQItem({
    required this.question,
    required this.answer,
    required this.icon,
  });
}