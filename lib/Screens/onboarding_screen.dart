import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../state/UserPreferences.dart';
import 'mainScreen.dart';
import 'dart:ui'; // Required for BackdropFilter
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:intl/intl.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  String? selectedGender;
  bool _phoneInputError = false; // Add this new state variable
  bool _otpInputError = false; // Add this new state variable
  bool _nameInputError = false; // Add this new state variable for name input

  // Sets to track selected images for each screen
  Set<int> selectedIndicesMaleScreen6 = {};
  Set<int> selectedIndicesMaleScreen7 = {};
  Set<int> selectedIndicesFemaleScreen6 = {};
  Set<int> selectedIndicesFemaleScreen7 = {};
  Set<String> selectedCategories = {};
  Set<String> selectedSubCategories = {};
  String? _verificationId;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool hasAllData = prefs.containsKey("user_token") &&
        prefs.getString("user_token")?.isNotEmpty == true &&
        prefs.containsKey("user_date_of_birth") &&
        prefs.getString("user_date_of_birth")?.isNotEmpty == true &&
        prefs.containsKey("user_gender") &&
        prefs.getString("user_gender")?.isNotEmpty == true;
    print("Has all data: $hasAllData");
    if (hasAllData) {
      // Navigate to the main screen if all data is present
      _navigateToMainScreen();
    }
  }

  void _sendOTP() async {
    final String phoneNumber =
        '+91' + _phoneController.text.trim(); // Add country code
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification
          await FirebaseAuth.instance.signInWithCredential(credential);
          await UserPreferences.saveUserPhone(phoneNumber);
          _pageController.animateToPage(
            _currentPage + 2,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        verificationFailed: (FirebaseAuthException e) {
          print('Verification failed: $e');

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Verification failed: ${e.message}',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              backgroundColor: Color(0xFF550970),
            ),
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() {
            _verificationId = verificationId;
          });
          _pageController.nextPage(
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          setState(() {
            _verificationId = verificationId;
          });
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error sending OTP: $e',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Color(0xFF550970),
        ),
      );
    }
  }

  void _verifyOTP() async {
    final String otp = _otpControllers.map((c) => c.text).join();
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter the complete verification code.',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Color(0xFF550970),
        ),
      );
      return;
    }

    try {
      final PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );
      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);

      // Save user details
      await UserPreferences.saveUserPhone(_phoneController.text.trim());
      await UserPreferences.saveUserData(
        userCredential.user?.email ?? '',
        _nameController.text.trim(),
        await userCredential.user?.getIdToken() ?? '',
      );

      _pageController.animateToPage(
        _currentPage + 1,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Invalid OTP: $e',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Color(0xFF550970),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _phoneController.dispose();
    _nameController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _navigateToMainScreen() async {
    try {
      // Retrieve data from UserPreferences
      final String? token = await UserPreferences.getUserToken();
      final String? name = await UserPreferences.getDisplayName();
      final String? phone = await UserPreferences.getUserPhone();
      final String? gender =
          (await UserPreferences.getUserGender()).toString().toUpperCase();
      final String? birthDate = (await UserPreferences.getUserDateOfBirth()) ??
          DateTime.now().toUtc().toIso8601String();
      final List<String> preferences =
          await UserPreferences.getUserSubcategories();

      if (token == null ||
          name == null ||
          phone == null ||
          gender == null ||
          birthDate == null) {
        throw Exception("Missing required user data.");
      }

      // Construct the request body
      final Map<String, dynamic> body = {
        "name": name,
        "preferences": preferences,
        "phone": phone,
        "gender": gender,
        "birthDate": birthDate,
        "token": token,
      };

      // Send POST request
      final response = await http.post(
        Uri.parse('${dotenv.env['BASE_URL']}/auth/verify'),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(body),
      );

      // Handle response
      if (response.statusCode == 201) {
        print("Request successful: ${response.body}");
        // Save user data to preferences
        await UserPreferences.saveUserDataToPreferences(response.body);
        UserPreferences.printUserData();
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                SwipeableProductScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              const begin = Offset(1.0, 0.0);
              const end = Offset.zero;
              const curve = Curves.easeInOut;
              var tween =
                  Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 300),
          ),
        );
      } else {
        print("Request failed: ${response.statusCode} - ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to verify user data. Please try again.',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            backgroundColor: Color(0xFF550970),
          ),
        );
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            physics: _currentPage == 0
                ? const PageScrollPhysics() // Allow swiping only on first screen
                : const NeverScrollableScrollPhysics(), // Disable swiping for all other screens
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            children: [
              // Screen 1: Intro page with enlarged GIF
              Container(
                color: Colors.white,
                child: Center(
                  child: Image.asset(
                    'assets/images/intrologo.gif',
                    width: 2500,
                    height: 2500,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 2500,
                      height: 2500,
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported,
                          size: 40,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Screen 2: Phone number input with added image, suffix icon with border, and terms text
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/phonelogo.jpg',
                      width: 149,
                      height: 49,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'We won\’t ping you\n   like your Ex did',
                      style: GoogleFonts.montserrat(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF550970),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: 333,
                      height: 50,
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Phone Number',
                          labelStyle: TextStyle(
                            color: _phoneInputError ? Colors.red : null,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                              color: _phoneInputError
                                  ? Colors.red
                                  : Color(0xFF550970),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                              color:
                                  _phoneInputError ? Colors.red : Colors.grey,
                              width: _phoneInputError ? 2 : 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                                color: _phoneInputError
                                    ? Colors.red
                                    : Color(0xFF550970),
                                width: 2),
                          ),
                          suffixIcon: GestureDetector(
                            onTap: () {
                              // Check if phone number is exactly 10 digits
                              if (_phoneController.text.length != 10) {
                                setState(() {
                                  _phoneInputError = true;
                                });
                                return;
                              }
                              // Reset error state and proceed
                              setState(() {
                                _phoneInputError = false;
                              });
                              _sendOTP();
                            },
                            child: Container(
                              margin: const EdgeInsets.all(5),
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color.fromARGB(255, 255, 255, 255),
                                    Color.fromARGB(255, 255, 255, 255),
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                border: Border.all(
                                  color: _phoneInputError
                                      ? Colors.red
                                      : Color(0xFF550970),
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.arrow_forward,
                                color: _phoneInputError
                                    ? Colors.red
                                    : Color(0xFF550970),
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        onChanged: (value) {
                          // Reset error state when user types
                          if (_phoneInputError) {
                            setState(() {
                              _phoneInputError = false;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'By continuing, you agree to drobb’s ',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF7E7E7E),
                                fontSize: 8,
                                fontStyle: FontStyle.normal,
                                fontWeight: FontWeight.w500,
                                height: 1.571, // 11px / 7px
                              ),
                            ),
                            TextSpan(
                              text: 'terms of service',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF7E7E7E),
                                fontSize: 8,
                                fontStyle: FontStyle.normal,
                                fontWeight: FontWeight.w500,
                                height: 1.571,
                                decoration: TextDecoration.underline,
                                decorationColor: const Color(0xFF7E7E7E),
                              ),
                            ),
                            TextSpan(
                              text: ' and acknowledge\n you’ve read our ',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF7E7E7E),
                                fontSize: 8,
                                fontStyle: FontStyle.normal,
                                fontWeight: FontWeight.w500,
                                height: 1.571,
                              ),
                            ),
                            TextSpan(
                              text: 'privacy policy',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF7E7E7E),
                                fontSize: 8,
                                fontStyle: FontStyle.normal,
                                fontWeight: FontWeight.w500,
                                height: 1.571,
                                decoration: TextDecoration.underline,
                                decorationColor: const Color(0xFF7E7E7E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Screen 3: Verification code input
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Please enter a magical\n        code to verify',
                      style: GoogleFonts.montserrat(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF550970),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        6,
                        (index) => Container(
                          width: 40,
                          height: 40,
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          child: TextField(
                            controller: _otpControllers[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            decoration: InputDecoration(
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color:
                                      _otpInputError ? Colors.red : Colors.grey,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color:
                                      _otpInputError ? Colors.red : Colors.grey,
                                  width: _otpInputError ? 2 : 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: _otpInputError
                                      ? Colors.red
                                      : Color(0xFF550970),
                                  width: 2,
                                ),
                              ),
                            ),
                            style: GoogleFonts.montserrat(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                            onChanged: (value) {
                              // Reset error state when user types
                              if (_otpInputError) {
                                setState(() {
                                  _otpInputError = false;
                                });
                              }

                              if (value.length == 1 && index < 5) {
                                FocusScope.of(context).nextFocus();
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                        child: ElevatedButton(
                          onPressed: () {
                            if (_otpControllers
                                .any((controller) => controller.text.isEmpty)) {
                              setState(() {
                                _otpInputError = true;
                              });
                              return;
                            }
                            _verifyOTP();
                          },
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            minimumSize: Size(180, 50),
                          ).copyWith(
                            backgroundColor:
                                MaterialStateProperty.all(Colors.transparent),
                            foregroundColor:
                                MaterialStateProperty.all(Colors.white),
                            overlayColor:
                                MaterialStateProperty.all(Colors.transparent),
                          ),
                          child: Container(
                            width: 180,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFF550970),
                                  Color(0xFF080930),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Verify',
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        for (var controller in _otpControllers) {
                          controller.clear();
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Code resent!',
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            backgroundColor: Color(0xFF080930),
                          ),
                        );
                      },
                      child: Text(
                        'Resend code',
                        style: GoogleFonts.montserrat(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Screen 4: Name input with prefix icon removed and text aligned left
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'We love to keep it personal.\nWhat\'s your name?',
                      style: GoogleFonts.montserrat(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF550970),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: 333,
                      height: 50,
                      child: TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Name',
                          labelStyle: TextStyle(
                            color: _nameInputError ? Colors.red : null,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                              color: _nameInputError ? Colors.red : Colors.grey,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                              color: _nameInputError ? Colors.red : Colors.grey,
                              width: _nameInputError ? 2 : 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                              color: _nameInputError
                                  ? Colors.red
                                  : Color(0xFF550970),
                              width: 2,
                            ),
                          ),
                          alignLabelWithHint: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16),
                        ),
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        onChanged: (value) {
                          // Reset error state when user types
                          if (_nameInputError) {
                            setState(() {
                              _nameInputError = false;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_nameController.text.isEmpty) {
                              setState(() {
                                _nameInputError = true;
                              });
                              return;
                            }
                            await UserPreferences.updateDisplayName(
                              _nameController.text.trim(),
                            );
                            _pageController.nextPage(
                              duration: Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            minimumSize: Size(180, 50),
                          ).copyWith(
                            backgroundColor:
                                MaterialStateProperty.all(Colors.transparent),
                            foregroundColor:
                                MaterialStateProperty.all(Colors.white),
                            overlayColor:
                                MaterialStateProperty.all(Colors.transparent),
                          ),
                          child: Container(
                            width: 180,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFF550970),
                                  Color(0xFF080930),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Continue',
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Screen 5: Gender selection with updated button sizes
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Pick Whatever Feels Right',
                      style: GoogleFonts.montserrat(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF550970),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: () async {
                              setState(() {
                                selectedGender = 'Male';
                              });

                              await UserPreferences.saveUserGender(
                                "Male",
                              );

                              _pageController.nextPage(
                                duration: Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: selectedGender == 'Male'
                                    ? Color(0xFF550970)
                                    : Colors.grey,
                              ),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 24),
                              minimumSize: const Size(120, 50),
                            ),
                            child: Text(
                              'Male',
                              style: GoogleFonts.montserrat(
                                color: selectedGender == 'Male'
                                    ? Color(0xFF550970)
                                    : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton(
                            onPressed: () async {
                              setState(() {
                                selectedGender = 'Female';
                              });
                              await UserPreferences.saveUserGender(
                                "Female",
                              );
                              _pageController.nextPage(
                                duration: Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: selectedGender == 'Female'
                                    ? Color(0xFF550970)
                                    : Colors.grey,
                              ),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 24),
                              minimumSize: const Size(120, 50),
                            ),
                            child: Text(
                              'Female',
                              style: GoogleFonts.montserrat(
                                color: selectedGender == 'Female'
                                    ? Color(0xFF550970)
                                    : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Screen 6: Conditional layout based on selected gender with selectable images
              selectedGender == 'Male'
                  ? Container(
                      color: Colors.white,
                      child: Stack(
                        children: [
                          // Scrollable content area
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 16, left: 16, right: 16, bottom: 80),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Let\'s make your feed feel like home',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF550970),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 16,
                                        crossAxisSpacing: 16,
                                        childAspectRatio: 170 / (135 + 20),
                                      ),
                                      itemCount: 10,
                                      itemBuilder: (context, index) {
                                        final imagePaths = [
                                          'assets/images/plaintshirts.jpg',
                                          'assets/images/casualshirts.jpg',
                                          'assets/images/formal shirts.jpg',
                                          'assets/images/jeans.jpg',
                                          'assets/images/chinos.jpg',
                                          'assets/images/joggers.jpg',
                                          'assets/images/shorts.jpg',
                                          'assets/images/hoodies.jpg',
                                          'assets/images/jackets.jpg',
                                          'assets/images/blazer.jpg',
                                        ];
                                        final captions = [
                                          'Plain T-Shirts',
                                          'Casual Shirts',
                                          'Formal Shirts',
                                          'Jeans (blue/black)',
                                          'Chinos',
                                          'Joggers or Sweatpants',
                                          'Shorts',
                                          'Hoodies or Sweatshirts',
                                          'Jackets',
                                          'Blazers or Casual Coat',
                                        ];
                                        bool isSelected =
                                            selectedIndicesMaleScreen6
                                                .contains(index);
                                        return GestureDetector(
                                          onTap: () async {
                                            setState(() {
                                              if (isSelected) {
                                                selectedIndicesMaleScreen6
                                                    .remove(index);
                                              } else {
                                                if (selectedIndicesMaleScreen6
                                                        .length >=
                                                    5) {
                                                  return;
                                                }
                                                selectedIndicesMaleScreen6
                                                    .add(index);
                                              }
                                            });
                                            List<String> selectedItems =
                                                selectedIndicesMaleScreen6
                                                    .map((i) => captions[i])
                                                    .toList();
                                            await UserPreferences
                                                .saveUserSubcategories(
                                              selectedItems,
                                            );
                                            print(await UserPreferences
                                                .getUserSubcategories());
                                          },
                                          child: Column(
                                            children: [
                                              Stack(
                                                children: [
                                                  AnimatedContainer(
                                                    duration: const Duration(
                                                        milliseconds: 300),
                                                    width: 170,
                                                    height: 135,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              15),
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? Color(0xFF080930)
                                                            : const Color(
                                                                0xFF550970),
                                                        width: isSelected
                                                            ? 3
                                                            : 1.5,
                                                      ),
                                                      boxShadow: const [
                                                        BoxShadow(
                                                          color: Color.fromRGBO(
                                                              0, 0, 0, 0.05),
                                                          offset: Offset(0, 4),
                                                          blurRadius: 4,
                                                          spreadRadius: 0,
                                                        ),
                                                      ],
                                                    ),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              15),
                                                      child: Image.asset(
                                                        imagePaths[index],
                                                        fit: BoxFit.cover,
                                                        errorBuilder: (context,
                                                                error,
                                                                stackTrace) =>
                                                            Container(
                                                          color:
                                                              Colors.grey[300],
                                                          child: const Center(
                                                            child: Icon(
                                                              Icons
                                                                  .image_not_supported,
                                                              size: 40,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  if (isSelected)
                                                    const Positioned(
                                                      top: 8,
                                                      right: 8,
                                                      child: Icon(
                                                        Icons.check_circle,
                                                        color:
                                                            Color(0xFF080930),
                                                        size: 24,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                captions[index],
                                                style: GoogleFonts.montserrat(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.black,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Fixed button at the bottom
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 16,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                                child: ElevatedButton(
                                  onPressed: () {
                                    _pageController.nextPage(
                                      duration: Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    minimumSize: const Size(180, 50),
                                  ).copyWith(
                                    backgroundColor: MaterialStateProperty.all(
                                        Colors.transparent),
                                    foregroundColor:
                                        MaterialStateProperty.all(Colors.white),
                                    overlayColor: MaterialStateProperty.all(
                                        Colors.transparent),
                                  ),
                                  child: Container(
                                    width: 400,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF550970),
                                          Color(0xFF080930),
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Continue (${selectedIndicesMaleScreen6.length}/5)',
                                      style: GoogleFonts.montserrat(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      color: Colors.white,
                      child: Stack(
                        children: [
                          // Scrollable content area
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 16, left: 16, right: 16, bottom: 80),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'soooo lemme personalize it with cute touches',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF550970),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 16,
                                        crossAxisSpacing: 16,
                                        childAspectRatio: 170 / (135 + 20),
                                      ),
                                      itemCount: 12,
                                      itemBuilder: (context, index) {
                                        final imagePaths = [
                                          'assets/images/basictees.jpg',
                                          'assets/images/blouses.jpg',
                                          'assets/images/wjeans.jpg',
                                          'assets/images/leggings.jpg',
                                          'assets/images/skirt.jpg',
                                          'assets/images/dresses.jpg',
                                          'assets/images/pallazos.jpg',
                                          'assets/images/sweatshirts.jpg',
                                          'assets/images/cardigans.jpg',
                                          'assets/images/ethnic.jpg',
                                          'assets/images/bodysuit.jpg',
                                          'assets/images/cargs.jpg',
                                        ];
                                        final captions = [
                                          'Basic Tees or Tops',
                                          'Blouses or Shirts',
                                          'Jeans',
                                          'Leggings or Trousers',
                                          'Skirts',
                                          'Dresses',
                                          'Palazzos or Culottes',
                                          'Sweatshirts or Hoodies',
                                          'Cardigans',
                                          'Ethnic Wear Basics',
                                          'Bodysuits',
                                          'Cargos',
                                        ];
                                        bool isSelected =
                                            selectedIndicesFemaleScreen6
                                                .contains(index);
                                        return GestureDetector(
                                          onTap: () async {
                                            setState(() {
                                              if (isSelected) {
                                                selectedIndicesFemaleScreen6
                                                    .remove(index);
                                              } else {
                                                if (selectedIndicesFemaleScreen6
                                                        .length >=
                                                    5) {
                                                  return;
                                                }
                                                selectedIndicesFemaleScreen6
                                                    .add(index);
                                              }
                                            });
                                            List<String> selectedItems =
                                                selectedIndicesFemaleScreen6
                                                    .map((i) => captions[i])
                                                    .toList();
                                            await UserPreferences
                                                .saveUserSubcategories(
                                              selectedItems,
                                            );
                                            print(await UserPreferences
                                                .getUserSubcategories());
                                          },
                                          child: Column(
                                            children: [
                                              Stack(
                                                children: [
                                                  AnimatedContainer(
                                                    duration: const Duration(
                                                        milliseconds: 300),
                                                    width: 170,
                                                    height: 135,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              15),
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? Color(0xFF080930)
                                                            : const Color(
                                                                0xFF550970),
                                                        width: isSelected
                                                            ? 3
                                                            : 1.5,
                                                      ),
                                                      boxShadow: const [
                                                        BoxShadow(
                                                          color: Color.fromRGBO(
                                                              0, 0, 0, 0.05),
                                                          offset: Offset(0, 4),
                                                          blurRadius: 4,
                                                          spreadRadius: 0,
                                                        ),
                                                      ],
                                                    ),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              15),
                                                      child: Image.asset(
                                                        imagePaths[index],
                                                        fit: BoxFit.cover,
                                                        errorBuilder: (context,
                                                                error,
                                                                stackTrace) =>
                                                            Container(
                                                          color:
                                                              Colors.grey[300],
                                                          child: const Center(
                                                            child: Icon(
                                                              Icons
                                                                  .image_not_supported,
                                                              size: 40,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  if (isSelected)
                                                    const Positioned(
                                                      top: 8,
                                                      right: 8,
                                                      child: Icon(
                                                        Icons.check_circle,
                                                        color:
                                                            Color(0xFF080930),
                                                        size: 24,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                captions[index],
                                                style: GoogleFonts.montserrat(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.black,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Fixed button at the bottom
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 16,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                                child: ElevatedButton(
                                  onPressed: () {
                                    _pageController.nextPage(
                                      duration: Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    minimumSize: const Size(180, 50),
                                  ).copyWith(
                                    backgroundColor: MaterialStateProperty.all(
                                        Colors.transparent),
                                    foregroundColor:
                                        MaterialStateProperty.all(Colors.white),
                                    overlayColor: MaterialStateProperty.all(
                                        Colors.transparent),
                                  ),
                                  child: Container(
                                    width: 400,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF550970),
                                          Color(0xFF080930),
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Continue (${selectedIndicesFemaleScreen6.length}/5)',
                                      style: GoogleFonts.montserrat(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

              // Screen 7: Additional style page based on selected gender
              selectedGender == 'Male'
                  ? Container(
                      color: Colors.white,
                      child: Stack(
                        children: [
                          // Scrollable content area
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 16, left: 16, right: 16, bottom: 80),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'No Cap, Just Style',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF550970),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 16,
                                        crossAxisSpacing: 16,
                                        childAspectRatio: 170 / (135 + 20),
                                      ),
                                      itemCount: 10,
                                      itemBuilder: (context, index) {
                                        final imagePaths = [
                                          'assets/images/casual.jpg',
                                          'assets/images/racer.jpg',
                                          'assets/images/my2k.jpg',
                                          'assets/images/mdark.jpg',
                                          'assets/images/mlight.jpg',
                                          'assets/images/sports.jpg',
                                          'assets/images/melegant.jpg',
                                          'assets/images/goth.jpg',
                                          'assets/images/methnic.jpg',
                                          'assets/images/wtrendy.jpg',
                                        ];
                                        final captions = [
                                          'Casual',
                                          'Racerfit',
                                          'Y2k',
                                          'Dark Academia',
                                          'Light Academia',
                                          'Sports Wear',
                                          'Elegant',
                                          'Goth',
                                          'Ethnic',
                                          'Trendy & Edgy',
                                        ];
                                        bool isSelected =
                                            selectedIndicesMaleScreen7
                                                .contains(index);
                                        return GestureDetector(
                                          onTap: () async {
                                            setState(() {
                                              if (isSelected) {
                                                selectedIndicesMaleScreen7
                                                    .remove(index);
                                              } else {
                                                if (selectedIndicesMaleScreen7
                                                        .length >=
                                                    5) {
                                                  return;
                                                }
                                                selectedIndicesMaleScreen7
                                                    .add(index);
                                              }
                                            });
                                            List<String> selectedItems =
                                                selectedIndicesMaleScreen7
                                                    .map((i) => captions[i])
                                                    .toList();
                                            await UserPreferences
                                                .saveUserStyles(
                                              selectedItems,
                                            );
                                            print(await UserPreferences
                                                .getUserSubcategories());
                                          },
                                          child: Column(
                                            children: [
                                              Stack(
                                                children: [
                                                  AnimatedContainer(
                                                    duration: const Duration(
                                                        milliseconds: 300),
                                                    width: 170,
                                                    height: 135,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              15),
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? Color(0xFF080930)
                                                            : const Color(
                                                                0xFF550970),
                                                        width: isSelected
                                                            ? 3
                                                            : 1.5,
                                                      ),
                                                      boxShadow: const [
                                                        BoxShadow(
                                                          color: Color.fromRGBO(
                                                              0, 0, 0, 0.05),
                                                          offset: Offset(0, 4),
                                                          blurRadius: 4,
                                                          spreadRadius: 0,
                                                        ),
                                                      ],
                                                    ),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              15),
                                                      child: Image.asset(
                                                        imagePaths[index],
                                                        fit: BoxFit.cover,
                                                        errorBuilder: (context,
                                                                error,
                                                                stackTrace) =>
                                                            Container(
                                                          color:
                                                              Colors.grey[300],
                                                          child: const Center(
                                                            child: Icon(
                                                              Icons
                                                                  .image_not_supported,
                                                              size: 40,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  if (isSelected)
                                                    const Positioned(
                                                      top: 8,
                                                      right: 8,
                                                      child: Icon(
                                                        Icons.check_circle,
                                                        color:
                                                            Color(0xFF080930),
                                                        size: 24,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                captions[index],
                                                style: GoogleFonts.montserrat(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.black,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Fixed button at the bottom
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 16,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                                child: ElevatedButton(
                                  onPressed: () async {
                                    _navigateToMainScreen();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    minimumSize: const Size(180, 50),
                                  ).copyWith(
                                    backgroundColor: MaterialStateProperty.all(
                                        Colors.transparent),
                                    foregroundColor:
                                        MaterialStateProperty.all(Colors.white),
                                    overlayColor: MaterialStateProperty.all(
                                        Colors.transparent),
                                  ),
                                  child: Container(
                                    width: 400,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF550970),
                                          Color(0xFF080930),
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Continue (${selectedIndicesMaleScreen7.length}/5)',
                                      style: GoogleFonts.montserrat(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      color: Colors.white,
                      child: Stack(
                        children: [
                          // Scrollable content area
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 16, left: 16, right: 16, bottom: 80),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Style It Like You Mean It',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF550970),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 16,
                                        crossAxisSpacing: 16,
                                        childAspectRatio: 170 / (135 + 20),
                                      ),
                                      itemCount: 12,
                                      itemBuilder: (context, index) {
                                        final imagePaths = [
                                          'assets/images/barbiecore.jpg',
                                          'assets/images/cleangirl.jpg',
                                          'assets/images/y2k.jpg',
                                          'assets/images/wdark.jpg',
                                          'assets/images/wlight.jpg',
                                          'assets/images/wethnic.png',
                                          'assets/images/softgirl.jpg',
                                          'assets/images/coquette.jpg',
                                          'assets/images/wtrendy.jpg',
                                          'assets/images/minimalist.jpg',
                                          'assets/images/cozy.jpg',
                                          'assets/images/elegant.jpg',
                                        ];
                                        final captions = [
                                          'Barbiecore',
                                          'Clean Girl',
                                          'Y2k',
                                          'Dark Academia',
                                          'Light Academia',
                                          'Ethnic Wear',
                                          'Soft Girl',
                                          'Coquette',
                                          'Trendy & Edgy',
                                          'Minimalist',
                                          'Cozy',
                                          'Elegant',
                                        ];
                                        bool isSelected =
                                            selectedIndicesFemaleScreen7
                                                .contains(index);
                                        return GestureDetector(
                                          onTap: () async {
                                            setState(() {
                                              if (isSelected) {
                                                selectedIndicesFemaleScreen7
                                                    .remove(index);
                                              } else {
                                                if (selectedIndicesFemaleScreen7
                                                        .length >=
                                                    5) {
                                                  return;
                                                }
                                                selectedIndicesFemaleScreen7
                                                    .add(index);
                                              }
                                            });
                                            List<String> selectedItems =
                                                selectedIndicesFemaleScreen7
                                                    .map((i) => captions[i])
                                                    .toList();
                                            await UserPreferences
                                                .saveUserStyles(
                                              selectedItems,
                                            );
                                            print(await UserPreferences
                                                .getUserSubcategories());
                                          },
                                          child: Column(
                                            children: [
                                              Stack(
                                                children: [
                                                  AnimatedContainer(
                                                    duration: const Duration(
                                                        milliseconds: 300),
                                                    width: 170,
                                                    height: 135,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              15),
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? Color(0xFF080930)
                                                            : const Color(
                                                                0xFF550970),
                                                        width: isSelected
                                                            ? 3
                                                            : 1.5,
                                                      ),
                                                      boxShadow: const [
                                                        BoxShadow(
                                                          color: Color.fromRGBO(
                                                              0, 0, 0, 0.05),
                                                          offset: Offset(0, 4),
                                                          blurRadius: 4,
                                                          spreadRadius: 0,
                                                        ),
                                                      ],
                                                    ),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              15),
                                                      child: Image.asset(
                                                        imagePaths[index],
                                                        fit: BoxFit.cover,
                                                        errorBuilder: (context,
                                                                error,
                                                                stackTrace) =>
                                                            Container(
                                                          color:
                                                              Colors.grey[300],
                                                          child: const Center(
                                                            child: Icon(
                                                              Icons
                                                                  .image_not_supported,
                                                              size: 40,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  if (isSelected)
                                                    const Positioned(
                                                      top: 8,
                                                      right: 8,
                                                      child: Icon(
                                                        Icons.check_circle,
                                                        color:
                                                            Color(0xFF080930),
                                                        size: 24,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                captions[index],
                                                style: GoogleFonts.montserrat(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.black,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Fixed button at the bottom
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 16,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                                child: ElevatedButton(
                                  onPressed: _navigateToMainScreen,
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    minimumSize: const Size(180, 50),
                                  ).copyWith(
                                    backgroundColor: MaterialStateProperty.all(
                                        Colors.transparent),
                                    foregroundColor:
                                        MaterialStateProperty.all(Colors.white),
                                    overlayColor: MaterialStateProperty.all(
                                        Colors.transparent),
                                  ),
                                  child: Container(
                                    width: 400,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF550970),
                                          Color(0xFF080930),
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Continue (${selectedIndicesFemaleScreen7.length}/5)',
                                      style: GoogleFonts.montserrat(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}
