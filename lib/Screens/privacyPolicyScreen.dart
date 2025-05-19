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
            _buildSectionTitle('Information We Collect'),
            _buildSectionContent(
              'We collect personal information that you provide to us, such as your name, email address, phone number, shipping address, and payment information when you create an account, place an order, or contact customer service.',
            ),
            
            _buildSectionTitle('How We Use Your Information'),
            _buildSectionContent(
              'We use your information to process orders, provide customer service, personalize your shopping experience, improve our App, send promotional emails (if you opt in), and comply with legal obligations.',
            ),
            
            _buildSectionTitle('Information Sharing'),
            _buildSectionContent(
              'We share your information with third-party service providers who help us operate our business, such as payment processors, shipping carriers, and marketing partners. We may also share information when required by law or to protect our rights.',
            ),
            
            _buildSectionTitle('Data Security'),
            _buildSectionContent(
              'We implement appropriate security measures to protect your personal information from unauthorized access, alteration, disclosure, or destruction. However, no method of transmission over the Internet or electronic storage is 100% secure.',
            ),
            
            _buildSectionTitle('Cookies and Tracking Technologies'),
            _buildSectionContent(
              'We use cookies and similar technologies to enhance your experience, analyze usage patterns, and deliver personalized content. You can control cookies through your browser settings.',
            ),
            
            _buildSectionTitle('Your Rights'),
            _buildSectionContent(
              'You have the right to access, correct, or delete your personal information. You can update your account information through the App or contact us for assistance.',
            ),
            
            _buildSectionTitle('Children\'s Privacy'),
            _buildSectionContent(
              'Our App is not intended for children under 13 years of age. We do not knowingly collect personal information from children under 13.',
            ),
            
            _buildSectionTitle('Changes to This Privacy Policy'),
            _buildSectionContent(
              'We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page and updating the "Last Updated" date.',
            ),
            
            _buildSectionTitle('Contact Us'),
            _buildSectionContent(
              'If you have any questions about this Privacy Policy, please contact us at:\n\nEmail: privacy@drobb.in\nAddress: Drobb Headquarters, Bangalore, India',
            ),
            
            SizedBox(height: 20),
            Text(
              'Last Updated: May 2023',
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