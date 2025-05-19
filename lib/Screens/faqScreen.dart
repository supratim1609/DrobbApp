import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FAQScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // List of FAQ items with questions and answers
    final List<Map<String, String>> faqItems = [
      {
        'question': 'How do I place an order?',
        'answer': 'Browse products, select your size, add to bag, and proceed to checkout. Follow the payment steps to complete your order.'
      },
      {
        'question': 'What payment methods do you accept?',
        'answer': 'We accept credit/debit cards, UPI, net banking, and wallet payments.'
      },
      {
        'question': 'How long will shipping take?',
        'answer': 'Delivery typically takes 3-7 business days depending on your location.'
      },
      {
        'question': 'What is your return policy?',
        'answer': 'You can return items within 7 days of delivery. Items must be unworn and in original packaging.'
      },
      {
        'question': 'How do I track my order?',
        'answer': 'You can track your order in the Orders section of your profile or through the tracking link sent in your order confirmation email.'
      },
      {
        'question': 'Do you offer international shipping?',
        'answer': 'Currently, we only ship within India.'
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
              tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      faqItems[index]['answer']!,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        color: Colors.black87,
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