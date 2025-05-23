import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Notifications',
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 20.0),
          child: Center(
            child: Container(
              width: 361,
              // Remove the fixed height to allow content to fit
              decoration: BoxDecoration(
                color: Color.fromRGBO(85, 9, 112, 0.05),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize:
                      MainAxisSize.min, // Let the column size to its content
                  children: [
                    // Logo
                    Image.asset(
                      'assets/images/phonelogo.jpg',
                      width: 50,
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 12),
                    // Notification Text
                    Text(
                      'Your daily steal is waiting NOW!',
                      style: GoogleFonts.montserrat(
                        color: Color(0xFF000000),
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.normal,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Min. 60% Off | Lee & Wrangler Up To 40% Off | Adidas Originals',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Shop now only on drobb',
                      style: GoogleFonts.montserrat(
                        color: Color(0xFF550970),
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '5 min ago',
                      style: GoogleFonts.montserrat(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 16), // Add spacing before the button
                    // Shop Now Button
                    Center(
                      child: Container(
                        width: 321,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(37),
                          gradient: LinearGradient(
                            colors: [Color(0xFF550970), Color(0xFF080930)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                        child: TextButton(
                          onPressed: () {
                            // Add your shop now action here
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                                vertical: 16, horizontal: 0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(37),
                            ),
                            backgroundColor: Colors.transparent,
                          ),
                          child: Text(
                            'Shop now',
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
