import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TutorialPopup extends StatelessWidget {
  final String message;
  final String buttonText;
  final VoidCallback onButtonPressed;
  final Alignment alignment;

  const TutorialPopup({
    Key? key,
    required this.message,
    required this.buttonText,
    required this.onButtonPressed,
    required this.alignment,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final popupWidth = screenWidth * 0.6; // 60% of screen width
    final popupHeight = screenHeight * 0.2; // 20% of screen height

    return Align(
      alignment: alignment,
      child: Container(
        width: popupWidth,
        height: popupHeight,
        margin: const EdgeInsets.all(16.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              style: GoogleFonts.montserrat(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onButtonPressed,
              child: Text(
                buttonText,
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF550970),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
