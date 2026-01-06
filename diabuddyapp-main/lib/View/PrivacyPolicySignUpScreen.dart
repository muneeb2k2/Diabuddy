import 'package:flutter/material.dart';

import '../const/AppColors.dart';

// Import your AppColors class here
// import 'path_to_your_colors_file/app_colors.dart';

class PrivacyPolicySignUpScreen extends StatelessWidget {
  const PrivacyPolicySignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text(
          'Privacy Policy',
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
                    'Your Privacy Matters',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'We are committed to protecting your privacy and ensuring you have a positive experience.',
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

                  // Quick Navigation
                  _buildQuickNavigation(),
                  const SizedBox(height: 32),

                  _buildSection(
                    title: '1. Information We Collect',
                    icon: Icons.info_outline,
                    color: AppColors.pastelMint,
                    content: _buildInformationCollectContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '2. How We Use Your Information',
                    icon: Icons.fact_check_outlined,
                    color: AppColors.pastelLavender,
                    content: _buildHowWeUseContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '3. How We Share Your Information',
                    icon: Icons.share_outlined,
                    color: AppColors.pastelPeach,
                    content: _buildHowWeShareContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '4. Cookies & Tracking Technologies',
                    icon: Icons.cookie_outlined,
                    color: AppColors.pastelYellow,
                    content: _buildCookiesContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '5. Data Security',
                    icon: Icons.security_outlined,
                    color: AppColors.pastelOrange,
                    content: _buildDataSecurityContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '6. Your Privacy Rights & Choices',
                    icon: Icons.admin_panel_settings_outlined,
                    color: AppColors.pastelPurple,
                    content: _buildPrivacyRightsContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '7. International Data Transfers',
                    icon: Icons.public_outlined,
                    color: AppColors.softSkyBlue,
                    content: _buildInternationalTransfersContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '8. Data Retention',
                    icon: Icons.storage_outlined,
                    color: AppColors.pastelMint,
                    content: _buildDataRetentionContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '9. Children\'s Privacy',
                    icon: Icons.child_care_outlined,
                    color: AppColors.pastelLavender,
                    content: _buildChildrensPrivacyContent(),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: '10. Changes to This Privacy Policy',
                    icon: Icons.update_outlined,
                    color: AppColors.pastelPeach,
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
                  Icons.privacy_tip_outlined,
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
            'At our Company ("we," "our," or "us"), we are committed to protecting your privacy and ensuring you have a positive experience on our website and in using our products/services. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you visit our site or use our services.\n\n'
                'Please read this policy carefully. If you do not agree with the terms, please discontinue use of our site and services.',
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

  Widget _buildQuickNavigation() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryNavy.withOpacity(0.05),
            AppColors.softSkyBlue.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.softSkyBlue, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.explore_outlined,
                color: AppColors.primaryNavy,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Quick Navigation',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'This policy covers 10 key areas of privacy protection. Scroll to read each section in detail.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.darkGrey,
              height: 1.5,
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

  Widget _buildInformationCollectContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'We collect information that you provide directly to us and information about your use of our services automatically.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.darkGrey,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 16),
        _buildSubsection(
          'Personal Information You Provide',
          'This includes information you give us when you create an account, make a purchase, sign up for our newsletter, or contact us for support.',
        ),
        const SizedBox(height: 12),
        _buildBulletPoint('Name and contact details (email, address, phone number)'),
        _buildBulletPoint('Payment information (processed securely by our payment partners)'),
        _buildBulletPoint('Account credentials (username, password)'),
        _buildBulletPoint('Communications you send to us'),
        const SizedBox(height: 16),
        _buildSubsection(
          'Information Collected Automatically',
          'When you visit our site, we may automatically collect:',
        ),
        const SizedBox(height: 12),
        _buildBulletPoint('Log Data: Your IP address, browser type, pages visited, time and date of visits'),
        _buildBulletPoint('Device Information: Type of device, operating system, and unique device identifiers'),
        _buildBulletPoint('Location Data: General location information derived from your IP address'),
        _buildBulletPoint('Cookies and Tracking Technologies: We use cookies, pixels, and similar technologies'),
      ],
    );
  }

  Widget _buildHowWeUseContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'We use the information we collect for various business purposes, including:',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.darkGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        _buildBulletPoint('To provide, operate, and maintain our website and services'),
        _buildBulletPoint('To process your transactions and manage your orders'),
        _buildBulletPoint('To send you administrative information, such as updates, security alerts, and support messages'),
        _buildBulletPoint('To communicate with you, including responding to your comments and questions'),
        _buildBulletPoint('To personalize your experience and deliver content and product offerings relevant to your interests'),
        _buildBulletPoint('For marketing and advertising, with your consent where required by law'),
        _buildBulletPoint('To detect, prevent, and address technical issues and fraudulent activities'),
      ],
    );
  }

  Widget _buildHowWeShareContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.success.withOpacity(0.3), width: 1),
          ),
          child: Row(
            children: [
              Icon(
                Icons.shield_outlined,
                color: AppColors.success,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'We do not sell your personal information.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'We may share your information in the following situations:',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.darkGrey,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 12),
        _buildBulletPoint('Service Providers: With trusted third-party vendors who perform services on our behalf'),
        _buildBulletPoint('Legal Obligations: If required to do so by law or in response to valid requests by public authorities'),
        _buildBulletPoint('Business Transfers: In connection with any merger, sale of company assets, or acquisition'),
        _buildBulletPoint('With Your Consent: We may share your information for any other purpose with your explicit consent'),
      ],
    );
  }

  Widget _buildCookiesContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'We use cookies and similar tracking technologies to track activity and store certain information.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.darkGrey,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 16),
        _buildSubsection(
          'What are cookies?',
          'Cookies are small data files stored on your device.',
        ),
        const SizedBox(height: 12),
        _buildSubsection(
          'Why we use them',
          'They help us understand how you use our site, remember your preferences, and improve your user experience.',
        ),
        const SizedBox(height: 12),
        _buildSubsection(
          'Your choices',
          'You can instruct your browser to refuse all cookies or to indicate when a cookie is being sent. However, if you do not accept cookies, you may not be able to use some parts of our service.',
        ),
      ],
    );
  }

  Widget _buildDataSecurityContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primaryNavy.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primaryNavy.withOpacity(0.1), width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lock_outline,
                color: AppColors.primaryNavy,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'We implement appropriate technical and organizational security measures designed to protect your personal information.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.primaryNavy,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'However, no method of transmission over the Internet or electronic storage is 100% secure, and we cannot guarantee its absolute security.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.darkGrey,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacyRightsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Depending on your location, you may have rights regarding your personal information, such as:',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.darkGrey,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 12),
        _buildBulletPoint('Access and Portability: The right to request copies of your personal data'),
        _buildBulletPoint('Correction: The right to request that we correct any information you believe is inaccurate'),
        _buildBulletPoint('Erasure ("Right to be Forgotten"): The right to request that we erase your personal data'),
        _buildBulletPoint('Restriction of Processing: The right to request that we restrict the processing of your personal data'),
        _buildBulletPoint('Objection to Processing: The right to object to our processing of your personal data'),
        _buildBulletPoint('Withdraw Consent: Where we rely on consent, you can withdraw it at any time'),
        const SizedBox(height: 12),
        const Text(
          'To exercise any of these rights, please contact us using the details in the Contact Us section.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.darkGrey,
            height: 1.6,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildInternationalTransfersContent() {
    return const Text(
      'Your information may be transferred to — and maintained on — computers located outside of your state, province, country, or other governmental jurisdiction where the data protection laws may differ. We will take all steps reasonably necessary to ensure that your data is treated securely and in accordance with this Privacy Policy.',
      style: TextStyle(
        fontSize: 14,
        color: AppColors.darkGrey,
        height: 1.6,
      ),
    );
  }

  Widget _buildDataRetentionContent() {
    return const Text(
      'We will retain your personal information only for as long as is necessary for the purposes set out in this Privacy Policy, or as required to comply with our legal obligations, resolve disputes, and enforce our policies.',
      style: TextStyle(
        fontSize: 14,
        color: AppColors.darkGrey,
        height: 1.6,
      ),
    );
  }

  Widget _buildChildrensPrivacyContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.warning.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.warning.withOpacity(0.3), width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_outlined,
                color: AppColors.warning,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Our service is not directed to individuals under the age of 13.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'We do not knowingly collect personal information from children. If you are a parent or guardian and believe your child has provided us with personal information, please contact us.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.darkGrey,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildChangesContent() {
    return const Text(
      'We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page and updating the "Last Updated" date. You are advised to review this Privacy Policy periodically for any changes.\n\n'
          'By continuing to access or use our Services after those revisions become effective, you agree to be bound by the revised policy.',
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
            'If you have any questions about this Privacy Policy, your data, or your rights, please contact us at:',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.darkGrey,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          _buildContactInfo(Icons.email_outlined, 'privacy@yourcompany.com'),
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
