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
            _buildSectionTitle('1. Introduction and Agreement Acknowledgment'),
            _buildSectionContent(
              'These Terms of Service ("Terms") constitute a legally binding agreement between you ("User," "you," "your") and Gaze MySutra Services PVT. LTD., the official company operating Drobb ("we," "our," "us"), governing your access to and use of the Drobb application, website, and related services (collectively, the "Platform"). By accessing, browsing, or using the Platform, you acknowledge that you have read, understood, and agree to be bound by these Terms. If you do not agree with these Terms, you must discontinue using the Platform immediately.',
            ),
            _buildSectionTitle('2. Eligibility and User Accounts'),
            _buildSectionContent(
              '(I)You must be at least 18 years of age to use the platform.Users under 18 must use the Platform under parental supervision.\n(II)By creating an account, you confirm that all information you provide is accurate and complete.\n(III)You are responsible for maintaining the confidentiality of your account credentials and for all activities that occur under your account.\n(IV)Drobb reserves the right to suspend or terminate any account that violates these Terms.',
            ),
            _buildSectionTitle('3. Platform Usage Rules'),
            _buildSectionContent(
              '(I)You agree to use the Platform for lawful purposes only.\n(II)Prohibited activities include but are not limited to:\n  (a)Uploading false, misleading, or harmful content.\n  (b)Engaging in fraudulent transactions.\n  (c)Attempting to gain unauthorized access to other accounts.\n  (d)Interfering with the Platform’s functionality.\n  (e)Misusing or exploiting the Platform for unauthorized commercial purposes.',
            ),
            _buildSectionTitle('4. Content Ownership and Licensing'),
            _buildSectionContent(
              '(I)All content on the Platform, including but not limited to logos, designs, text, graphics, and software, is owned by Drobb or its licensors and is protected by intellectual property laws.\n(II)Users are granted a limited, non-exclusive, non-transferable license to access and use the Platform for personal, non-commercial purposes.\n(III)Users may not copy, reproduce, distribute, or create derivative works from the Platform’s content without prior written permission from Drobb.',
            ),
            _buildSectionTitle('5. Purchases and Payment Terms'),
            _buildSectionContent(
              '(I)Users may purchase products directly through the Platform.\n(II)Payment methods include UPI, credit/debit cards, net banking, and other options displayed at checkout.\n(III)Payments are processed securely through third-party providers. Drobb is not liable for payment processing errors caused by these providers.\n(IV)Refunds and returns are subject to the return policies of the respective brands.\n(V)Drobb is not responsible for the quality, authenticity, or legality of products listed by brands.',
            ),
            _buildSectionTitle('6. Brand Partnership Terms (For Sellers)'),
            _buildSectionContent(
              '(I)Brands must provide accurate product descriptions, images, pricing, and return policies.\n(II)Brands are solely responsible for the quality and legality of their products.\n(III)Drobb reserves the right to review, approve, or remove any brand listings that violate our policies.\n(IV)Brands agree to honor all sales and provide customer support for their products.\n(V)Brands must comply with all applicable laws, including those related to consumer protection, taxation, and intellectual property.',
            ),
            _buildSectionTitle('7. Intellectual Property Rights'),
            _buildSectionContent(
              '(I)The "Drobb" name, logo, and all related trademarks are the property of Drobb.\n(II)Brands retain ownership of their product images and descriptions but grant Drobb a non-exclusive, royalty-free license to display, promote, and market their products on the Platform.\n(III)User-generated content, such as reviews, comments, and feedback, is owned by the user but grants Drobb a perpetual, worldwide license to use, display, and distribute such content.',
            ),
            _buildSectionTitle('8. User-Generated Content'),
            _buildSectionContent(
              '(I)Users may submit reviews, comments, or other content.\n(II)By submitting content, you grant Drobb a non-exclusive, royalty-free license to use, display, and distribute such content.\n(III)Users are prohibited from posting content that is defamatory, obscene, threatening, or otherwise violates applicable laws.\n(IV)Drobb reserves the right to remove or modify user-generated content that violates these Terms.',
            ),
            _buildSectionTitle('9. Limitation of Liability'),
            _buildSectionContent(
              '(I)Drobb provides the Platform "as is" without any warranties, express or implied.\n(II)We do not guarantee the accuracy, completeness, or reliability of any content provided on the Platform.\n(III)Drobb is not liable for:\n  (a)Errors or inaccuracies in product descriptions provided by brands.\n  (b)Damages resulting from the use or inability to use the Platform.\n  (c)Losses arising from unauthorized access to user accounts.\n(IV)Our maximum liability in any circumstance is limited to the amount paid by the user for the disputed transaction.',
            ),
            _buildSectionTitle('10. Indemnification Clause'),
            _buildSectionContent(
              '(I)Users agree to indemnify, defend, and hold Gaze MySutra Services PVT. LTD., its officers, directors, employees, and partners harmless from any claims, damages, losses, liabilities, costs, or expenses (including legal fees) arising from:\n  (a)User’s breach of these Terms.\n  (b)User’s violation of any applicable law.\n  (c)User’s infringement of any third-party rights',
            ),
            _buildSectionTitle('11. Dispute Resolution (Arbitration)'),
            _buildSectionContent(
              '(I)Any dispute arising from or relating to these Terms shall be resolved through binding arbitration under the Arbitration and Conciliation Act, 1996, with the venue in Ahmedabad, India.\n(II)Each party shall bear its own arbitration costs, except as awarded by the arbitrator.\n(III)Users may pursue disputes in the courts of Ahmedabad if arbitration is not an option.',
            ),
            _buildSectionTitle('12. Governing Law and Jurisdiction'),
            _buildSectionContent(
              '(I)These Terms are governed by and construed in accordance with the laws of India.\n(II)Any disputes not resolved through arbitration shall be subject to the exclusive jurisdiction of the courts of Ahmedabad, India.',
            ),
            _buildSectionTitle('13. Amendments to Terms'),
            _buildSectionContent(
              '(I)Drobb reserves the right to modify these Terms at any time.\n(II)Users will be notified of any significant changes through the Platform or via email.\n(III)Continued use of the Platform after changes implies acceptance of the updated Terms.',
            ),
            _buildSectionTitle('14. Contact Information'),
            _buildSectionContent(
              'For questions or concerns about these Terms, please contact us at:\n (I)Email: support@drobb.in \n(II) Phone: 8866849555',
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
