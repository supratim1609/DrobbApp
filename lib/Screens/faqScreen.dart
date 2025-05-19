import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FAQScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // List of FAQ items with questions and answers
    final List<Map<String, String>> faqItems = [
      {
        'question': 'What is Drobb?',
        'answer':
            'Drobb is a unique clothing marketplace where users can discover, swipe, and purchase clothing items directly from a curated selection of small brands. '
      },
      {
        'question': 'Who owns Drobb?',
        'answer':
            'Drobb is owned and operated by Gaze MySutra Services PVT. LTD.'
      },
      {
        'question': 'How does Drobb work?',
        'answer':
            'Users can swipe right to like a product or swipe left to skip. Liked products can be purchased directly through the app, offering a seamless shopping experience.'
      },
      {
        'question': 'Is Drobb available in my area?',
        'answer':
            'Currently, Drobb operates throughout India, with plans to expand further in the future.'
      },
      {
        'question': 'How do I create an account on Drobb?',
        'answer':
            'To create an account, download the Drobb app, enter your mobile number, verify it with an OTP, and complete your profile details.'
      },
      {
        'question': 'Can I delete my Drobb account?',
        'answer':
            'Yes, you can delete your account by navigating to the account settings and selecting Delete Account.'
      },
      {
        'question': 'What should I do if I forget my password?',
        'answer':
            'If you forget your password, you can reset it using the Forgot Password option on the login page'
      },
      {
        'question': 'How do I buy products on Drobb?',
        'answer':
            'You can buy products by swiping right on them, adding them to your cart, and completing the checkout process.'
      },
      {
        'question': 'What payment methods are accepted?',
        'answer':
            'Drobb accepts multiple payment methods, including UPI, debit/credit cards, net banking, and COD(Cash on Delivery)'
      },
      {
        'question': 'Are my payment details secure?',
        'answer':
            'Yes, Drobb ensures that all payment transactions are secured using industry-standard encryption and secure payment gateways.'
      },
      {
        'question': 'How long does delivery take?',
        'answer':
            'Delivery times vary depending on the sellers location, but most orders are delivered within 5-7 business days.'
      },
      {
        'question': 'How can I track my order?',
        'answer':
            'You can track your order directly from the My Orders section in the app.'
      },
      {
        'question': 'What if I receive a damaged or wrong product?',
        'answer':
            'If you receive a damaged or incorrect product, you can initiate a return or exchange directly through the app.'
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'FAQs',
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
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: faqItems.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 16.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
            color: const Color(0xFFF5F5F5),
            child: ExpansionTile(
              tilePadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              title: Text(
                faqItems[index]['question']!,
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      faqItems[index]['answer']!,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        color: Color(0xFF550970),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
