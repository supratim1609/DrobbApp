import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'issueScreen.dart';

class ReturnScreen extends StatelessWidget {
  final Map<String, dynamic> product;

  const ReturnScreen({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          'Return item',
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(7.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Horizontal line after heading
            Container(
              width: 400,
              height: 1,
              color: const Color(0xFFD9D9D9),
            ),
            const SizedBox(height: 16),
            // Product card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF550970), width: 1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  // Product image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      product['image'],
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Product details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['title'],
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Black T-Shirt    Size: ${product['size']}',
                          style: GoogleFonts.montserrat(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '₹ ${product['price']}',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Want to return section
            Text(
              'Want to return ?',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF550970),
              ),
            ),
            Text(
              'Don\'t worry we\'re here to help you!',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 24),

            // Select Reason section
            Text(
              'Select Reason',
              style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF550970),
              ),
            ),

            const SizedBox(height: 16),

            // Outline container for reason options
            Container(
              width: 400,
              height: 280,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFD9D9D9), width: 1),
                color: const Color(0xFFFCFCFC),
              ),
              padding: const EdgeInsets.symmetric(
                  vertical: 16, horizontal: 25), // Increased padding
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildReasonOption(context, 'Quality issues', product),
                    const SizedBox(height: 8),
                    _buildReasonOption(context, 'Size & fit issues', product),
                    const SizedBox(height: 8),
                    _buildReasonOption(context, 'Change my Mind', product),
                    const SizedBox(height: 8),
                    _buildReasonOption(
                        context, 'Received different Product', product),
                    const SizedBox(height: 8),
                    _buildReasonOption(
                        context, 'Damaged / Used / Stained', product),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReasonOption(
      BuildContext context, String reason, Map<String, dynamic> product) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => IssueScreen(
              product: product,
              returnReason: reason,
            ),
          ),
        );
      },
      child: Container(
        width: 370,
        height: 40,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF7E7E7E), width: 0.5),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Center(
          child: Text(
            reason,
            style: GoogleFonts.montserrat(
              fontSize: 15,
              color: Color.fromARGB(255, 0, 0, 0),
            ),
          ),
        ),
      ),
    );
  }
}
