import 'package:flutter/material.dart';

import '../const/AppColors.dart';

// Import your AppColors class here
// import 'path_to_your_colors_file/app_colors.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text(
          'Terms & Conditions',
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header gradient section
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
              ),
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySkyBlue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Last Updated: November 2025',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Please read carefully',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'By using our Services, you agree to these Terms and Conditions.',
                    style: TextStyle(
                      color: AppColors.softSkyBlue,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Content sections
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntroSection(),
                  const SizedBox(height: 32),
                  _buildSection(
                    title: '1. User Accounts & Eligibility',
                    icon: Icons.person_outline,
                    color: AppColors.pastelMint,
                    content: _buildEligibilityContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '2. Acceptable Use Policy',
                    icon: Icons.check_circle_outline,
                    color: AppColors.pastelLavender,
                    content: _buildAcceptableUseContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '3. User-Generated Content',
                    icon: Icons.edit_note,
                    color: AppColors.pastelPeach,
                    content: _buildUserContentContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '4. Intellectual Property',
                    icon: Icons.copyright_outlined,
                    color: AppColors.pastelYellow,
                    content: _buildIntellectualPropertyContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '5. Account Termination',
                    icon: Icons.block_outlined,
                    color: AppColors.pastelOrange,
                    content: _buildTerminationContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '6. Disclaimers & Liability',
                    icon: Icons.warning_amber_outlined,
                    color: AppColors.pastelPurple,
                    content: _buildDisclaimerContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '7. Governing Law',
                    icon: Icons.gavel_outlined,
                    color: AppColors.softSkyBlue,
                    content: _buildGoverningLawContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '8. Changes to Terms',
                    icon: Icons.update_outlined,
                    color: AppColors.pastelMint,
                    content: _buildChangesContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildContactSection(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.darkGrey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryNavy,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Text(
              'I Understand',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.softSkyBlue, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryNavy,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Introduction',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Welcome to our App ("the App," "the Service," "we," "our," "us"). These Terms and Conditions ("Terms") govern your use of our mobile application, website, and related services (collectively, "the Services").\n\n'
                'Please read these Terms carefully before using our Services. By accessing or using our Services, you agree to be bound by these Terms and our Privacy Policy. If you do not agree to these Terms, you may not access or use our Services.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.darkGrey,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color color,
    required Widget content,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightGrey, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primaryNavy, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: content,
          ),
        ],
      ),
    );
  }

  Widget _buildEligibilityContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSubsection(
          'Eligibility',
          'You must be at least 13 years old to use our Services. By using our Services, you represent and warrant that you are of legal age to form a binding contract.',
        ),
        const SizedBox(height: 12),
        _buildSubsection(
          'Account Creation',
          'To access certain features, you may be required to register for an account. You agree to provide accurate, current, and complete information during the registration process.',
        ),
        const SizedBox(height: 12),
        _buildSubsection(
          'Account Security',
          'You are responsible for safeguarding your password and for all activities that occur under your account. You must notify us immediately of any breach of security or unauthorized use of your account.',
        ),
      ],
    );
  }

  Widget _buildAcceptableUseContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'You agree not to use the Services:',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.darkGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        _buildBulletPoint('For any illegal or unauthorized purpose'),
        _buildBulletPoint('To harass, abuse, threaten, or impersonate others'),
        _buildBulletPoint('To violate any laws in your jurisdiction (including copyright or trademark laws)'),
        _buildBulletPoint('To upload or transmit viruses or any other malicious code'),
        _buildBulletPoint('To spam, phish, or engage in any other fraudulent activity'),
        _buildBulletPoint('To interfere with or disrupt the integrity or performance of the Services'),
      ],
    );
  }

  Widget _buildUserContentContent() {
    return const Text(
      'You retain all ownership rights to the content you create and share ("User Content"). However, by posting User Content, you grant us a worldwide, non-exclusive, royalty-free license to use, display, and distribute your User Content in connection with providing the Services.\n\n'
          'You are solely responsible for your User Content and its legality. We reserve the right to remove any User Content that we determine, in our sole discretion, violates these Terms.',
      style: TextStyle(
        fontSize: 14,
        color: AppColors.darkGrey,
        height: 1.6,
      ),
    );
  }

  Widget _buildIntellectualPropertyContent() {
    return const Text(
      'The Services, including their original content, features, functionality, and design, are owned by our Company and are protected by international copyright, trademark, and other intellectual property laws. You may not copy, modify, or create derivative works of our Services without our explicit permission.',
      style: TextStyle(
        fontSize: 14,
        color: AppColors.darkGrey,
        height: 1.6,
      ),
    );
  }

  Widget _buildTerminationContent() {
    return const Text(
      'We may terminate or suspend your account and access to the Services immediately, without prior notice or liability, for any reason, including if you breach these Terms.\n\n'
          'Upon termination, your right to use the Services will cease immediately.',
      style: TextStyle(
        fontSize: 14,
        color: AppColors.darkGrey,
        height: 1.6,
      ),
    );
  }

  Widget _buildDisclaimerContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSubsection(
          'Disclaimer',
          'The Services are provided on an "AS IS" and "AS AVAILABLE" basis without any warranties of any kind, either express or implied.',
        ),
        const SizedBox(height: 12),
        _buildSubsection(
          'Limitation of Liability',
          'To the fullest extent permitted by law, our Company shall not be liable for any indirect, incidental, special, consequential, or punitive damages resulting from your use of or inability to use the Services.',
        ),
      ],
    );
  }

  Widget _buildGoverningLawContent() {
    return const Text(
      'These Terms shall be governed and construed in accordance with the laws of your jurisdiction, without regard to its conflict of law provisions.',
      style: TextStyle(
        fontSize: 14,
        color: AppColors.darkGrey,
        height: 1.6,
      ),
    );
  }

  Widget _buildChangesContent() {
    return const Text(
      'We reserve the right, at our sole discretion, to modify or replace these Terms at any time. If a revision is material, we will provide at least 30 days\' notice prior to any new terms taking effect. What constitutes a material change will be determined at our sole discretion.\n\n'
          'By continuing to access or use our Services after those revisions become effective, you agree to be bound by the revised terms.',
      style: TextStyle(
        fontSize: 14,
        color: AppColors.darkGrey,
        height: 1.6,
      ),
    );
  }

  Widget _buildContactSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.lightGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.softSkyBlue, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryNavy,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.contact_mail_outlined,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Contact Us',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'If you have any questions about these Terms, please contact us at:',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.darkGrey,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          _buildContactInfo(Icons.email_outlined, 'support@yourapp.com'),
          const SizedBox(height: 8),
          _buildContactInfo(Icons.location_on_outlined, 'Your Company Address'),
        ],
      ),
    );
  }

  Widget _buildSubsection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryNavy,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          content,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.darkGrey,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.primaryNavy,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.darkGrey,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.primaryNavy,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.darkGrey,
            ),
          ),
        ),
      ],
    );
  }
}

