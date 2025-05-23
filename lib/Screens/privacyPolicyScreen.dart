import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Privacy Policy',
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Introduction'),
            _buildSectionContent(
              'Welcome to Drobb, a clothing marketplace owned and operated by Gaze MySutra Services PVT. LTD. Your privacy is important to us. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our app and services. By using Drobb, you agree to the collection and use of your information as described in this policy.',
            ),
            _buildSectionTitle('Information We Collect'),
            _buildSectionContent(
              'We collect information to provide better services and improve your shopping experience. This includes:\n\n• Personal Information: Name, email address, phone number, and profile details. Account credentials such as login information.\n• Usage Data: How you interact with Drobb, including swipes, clicks, searches, and purchases. Device information (e.g., device type, operating system, IP address).\n• Payment Information: Payment details you provide for transactions (processed securely via third-party payment gateways).\n• Location Information: Approximate location to improve delivery estimates and personalize content.',
            ),
            _buildSectionTitle('How We Use Your Information'),
            _buildSectionContent(
              'We use your data to:\n\n• Personalize your feed by showing products and brands matching your preferences.\n• Facilitate secure payments and order fulfillment.\n• Communicate order status, updates, and customer support.\n• Improve Drobb’s features and performance through analytics.\n• Provide insights to brands to help them understand customer preferences and improve their offerings.\n• Prevent fraud and ensure security.',
            ),
            _buildSectionTitle('Sharing Your Information'),
            _buildSectionContent(
              'We do not sell your personal information. We may share your information with:\n\n• Brands and Sellers: To enable product display, order processing, and to help brands improve their offerings based on aggregated user data.\n• Service Providers: Trusted partners who assist with payment processing, delivery, analytics, and marketing.\n• Legal Authorities: If required by law or to protect rights and safety.\n\nAll shared data is subject to confidentiality agreements and only shared to the extent necessary.',
            ),
            _buildSectionTitle('Data Security'),
            _buildSectionContent(
              'We implement industry-standard security measures to protect your data, including encryption and secure servers. However, no method of transmission over the internet is 100% secure.',
            ),
            _buildSectionTitle('Your Rights and Choices'),
            _buildSectionContent(
              '• You can access, update, or delete your account information anytime via the app.\n• You can opt out of marketing communications by following the unsubscribe instructions.\n• You can request details of the data we hold about you by contacting us.',
            ),
            _buildSectionTitle('Cookies and Tracking Technologies'),
            _buildSectionContent(
              'Drobb uses cookies and similar technologies to enhance user experience, analyze trends, and gather demographic information.',
            ),
            _buildSectionTitle('Children’s Privacy'),
            _buildSectionContent(
              'Drobb is not intended for users under 18 years of age. We do not knowingly collect personal information from children under 18.',
            ),
            _buildSectionTitle('Changes to This Privacy Policy'),
            _buildSectionContent(
              'We may update this policy periodically. We will notify users of significant changes via the app or email.',
            ),
            _buildSectionTitle('Contact Us'),
            _buildSectionContent(
              'For questions or requests regarding your data or this policy, please contact:\n\nEmail: support@drobb.in\nPhone: 8866849555',
            ),
            SizedBox(height: 20),
            Text(
              '',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: GoogleFonts.montserrat(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF550970),
        ),
      ),
    );
  }

  Widget _buildSectionContent(String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        content,
        style: GoogleFonts.montserrat(
          fontSize: 14,
          height: 1.5,
          color: Colors.black87,
        ),
      ),
    );
  }
}
