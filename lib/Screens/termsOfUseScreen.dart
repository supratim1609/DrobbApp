import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsOfUseScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Terms of Use',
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
            _buildSectionTitle('1. Acceptance of Terms'),
            _buildSectionContent(
              'By accessing and using the Drobb application ("App"), you agree to be bound by these Terms of Use. If you do not agree to these terms, please do not use the App.',
            ),
            
            _buildSectionTitle('2. User Accounts'),
            _buildSectionContent(
              'You are responsible for maintaining the confidentiality of your account information and password. You agree to accept responsibility for all activities that occur under your account.',
            ),
            
            _buildSectionTitle('3. User Conduct'),
            _buildSectionContent(
              'You agree not to use the App for any illegal or unauthorized purpose. You must not transmit any worms, viruses, or any code of a destructive nature.',
            ),
            
            _buildSectionTitle('4. Products and Services'),
            _buildSectionContent(
              'All products and services displayed on the App are subject to availability. We reserve the right to discontinue any product or service at any time.',
            ),
            
            _buildSectionTitle('5. Pricing and Payment'),
            _buildSectionContent(
              'All prices displayed on the App are in Indian Rupees (INR) and are inclusive of applicable taxes. We reserve the right to change prices at any time without prior notice.',
            ),
            
            _buildSectionTitle('6. Shipping and Delivery'),
            _buildSectionContent(
              'Delivery times are estimates only and are not guaranteed. We are not responsible for any delays caused by shipping carriers or customs.',
            ),
            
            _buildSectionTitle('7. Returns and Refunds'),
            _buildSectionContent(
              'Returns are accepted within 7 days of delivery. Items must be unworn, unwashed, and in their original packaging with all tags attached.',
            ),
            
            _buildSectionTitle('8. Intellectual Property'),
            _buildSectionContent(
              'All content on the App, including text, graphics, logos, and software, is the property of Drobb and is protected by copyright and other intellectual property laws.',
            ),
            
            _buildSectionTitle('9. Limitation of Liability'),
            _buildSectionContent(
              'Drobb shall not be liable for any direct, indirect, incidental, special, or consequential damages resulting from the use or inability to use the App or services.',
            ),
            
            _buildSectionTitle('10. Changes to Terms'),
            _buildSectionContent(
              'We reserve the right to modify these Terms of Use at any time. Your continued use of the App after any changes indicates your acceptance of the modified terms.',
            ),
            
            _buildSectionTitle('11. Governing Law'),
            _buildSectionContent(
              'These Terms of Use shall be governed by and construed in accordance with the laws of India, without regard to its conflict of law provisions.',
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