import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/cupertino.dart';
import '../state/UserPreferences.dart';
import 'mainScreen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
// Custom ScrollPhysics to control swipe behavior
class CustomPageViewScrollPhysics extends ScrollPhysics {
  final bool allowSwipeForward;
  final int currentPage;
  final VoidCallback onRestrictedSwipe;

  const CustomPageViewScrollPhysics({
    required this.allowSwipeForward,
    required this.currentPage,
    required this.onRestrictedSwipe,
    ScrollPhysics? parent,
  }) : super(parent: parent);

  @override
  CustomPageViewScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return CustomPageViewScrollPhysics(
      allowSwipeForward: allowSwipeForward,
      currentPage: currentPage,
      onRestrictedSwipe: onRestrictedSwipe,
      parent: buildParent(ancestor),
    );
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    if ((currentPage == 3 || currentPage == 4) &&
        !allowSwipeForward &&
        offset < 0) {
      onRestrictedSwipe();
      return 0.0;
    }
    return super.applyPhysicsToUserOffset(position, offset);
  }

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    if ((currentPage == 3 || currentPage == 4) &&
        !allowSwipeForward &&
        value > position.pixels) {
      onRestrictedSwipe();
      return value - position.pixels;
    }
    return super.applyBoundaryConditions(position, value);
  }

  @override
  Simulation? createBallisticSimulation(
      ScrollMetrics position, double velocity) {
    if ((currentPage == 3 || currentPage == 4) &&
        !allowSwipeForward &&
        velocity > 0) {
      onRestrictedSwipe();
      return null;
    }
    return super.createBallisticSimulation(position, velocity);
  }
}

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  Set<String> selectedSubcategories = {};
  bool showOtpPanel = false;
  String? selectedFashionPreference;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  Color _largerCardColor = Color(0xFF000000); // Set to black for all slides

  final List<Color> _colorSequence = [
    Color(0xFF000000), // Slide 0: Let's make this official
    Color(0xFF000000), // Slide 1: Name
    Color(0xFF000000), // Slide 2: Phone
    Color(0xFF000000), // Slide 3: DOB
    Color(0xFF000000), // Slide 4: Welcome
    Color(0xFF000000), // Slide 5: Style Preferences
    Color(0xFF000000), // Slide 6: Completion
  ];
  int _colorIndex = -1;

  final List<Color> _smallerCardColorSequence = [
    Color(0xFFFAF1E6), // Slide 0: Let's make this official
    Color(0xFFFAF1E6), // Slide 1: Name
    Color(0xFFFAF1E6), // Slide 2: Phone
    Color(0xFFFAF1E6), // Slide 3: DOB
    Color(0xFFFAF1E6), // Slide 4: Welcome
    Color(0xFFFAF1E6), // Slide 5: Style Preferences
    Color(0xFFFAF1E6), // Slide 6: Completion
  ];
  Color _smallerCardColor = Color(0xFFFAF1E6);
  Color _nextSmallerCardColor = Color(0xFFFAF1E6);

  bool _isNavigating = false;

  // DOB state variables
  int? selectedDay;
  int? selectedMonth;
  int? selectedYear;
  List<int> days = List.generate(31, (index) => index + 1);
  final List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];
  final List<int> years =
      List.generate(46, (index) => 2025 - index); // 2025 to 1980

  // Flag to determine if DOB is complete
  bool get _isDOBComplete =>
      selectedDay != null && selectedMonth != null && selectedYear != null;

  // Variables to control tilt during swipe
  double _rotationY = 0.0;
  double _bendFactor = 0.0;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
    _animationController.forward();

    _pageController.addListener(() {
      if (_pageController.page != null) {
        final currentPage = _pageController.page!;
        setState(() {
          // Update tilt during swipe
          final pageOffset = _currentPage - currentPage;
          _rotationY = pageOffset * 0.3;
          _bendFactor = pageOffset.abs() * 0.1;
        });

        // Trigger content animation when the page has fully settled
        if (currentPage.round() != _currentPage &&
            (currentPage - currentPage.round()).abs() < 0.01) {
          _animationController.reset();
          _animationController.forward();
        }
      }
    });

    // Initialize colors for the first slide
    _colorIndex = 0;
    _smallerCardColor = _smallerCardColorSequence[0];
    _nextSmallerCardColor = _smallerCardColorSequence[0];
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _showSelectionRequiredSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Please select either Men\'s Fashion or Women\'s Fashion to proceed.',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Color(0xFFDCD7C9),
          ),
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showDOBRequiredSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Please select your date of birth to proceed.',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Color(0xFFDCD7C9),
          ),
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _handlePageChange(int page) {
    setState(() {
      _currentPage = page;
      _colorIndex = page;
      _nextSmallerCardColor = _smallerCardColorSequence[page];
      _smallerCardColor = _nextSmallerCardColor;
      // Reset tilt when swipe completes
      _rotationY = 0.0;
      _bendFactor = 0.0;
    });
  }



  void _navigateToProductScreen() async {
    if (_isNavigating) return;
    setState(() {
      _isNavigating = true;
    });

    try {
      // Fetch user details from UserPreferences
      final String? token = await UserPreferences.getUserToken();
      final String? name = await UserPreferences.getDisplayName();
      final String? gender = await UserPreferences.getUserGender();
      final String? birthDate = await UserPreferences.getUserDateOfBirth();
      final List<String> preferences = await UserPreferences.getUserSubcategories();

      if (token == null || token.isEmpty) {
        throw Exception("Authorization token is missing.");
      }

      // Backend URL from environment
      final String backendUrl = "${dotenv.env['BACKEND_URL']}auth/verify" ?? 'https://default-url.com';

      // Prepare the request body
      final Map<String, dynamic> requestBody = {
        "name": name,
        "gender": gender,
        "preferences": preferences,
        "phone": _phoneController.text,
        "birthDate": birthDate,
        "token": token,
      };

      // Print the request body for debugging
      print("Request Body: $requestBody");

      // Make the request
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      // Check the response status
      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                SwipeableProductScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              var begin = Offset(1.0, 0.0);
              var end = Offset.zero;
              var curve = Curves.easeInOut;
              var tween =
              Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
            transitionDuration: Duration(milliseconds: 500),
          ),
        );
      } else {
        throw Exception("Failed to proceed. Status code: ${response.statusCode}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isNavigating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFF1),
      body: Stack(
        children: [
          // Static larger card with fixed black background
          Positioned.fill(
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0),
              ),
              margin: EdgeInsets.zero,
              child: Container(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                decoration: BoxDecoration(
                  color: _largerCardColor, // Always black
                  borderRadius: BorderRadius.circular(0),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 16.0),
                  child: Row(
                    children: List.generate(
                      7,
                      (index) => Expanded(
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 500),
                          height: 4,
                          margin: EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: index <= _currentPage
                                ? Colors.grey
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: CustomPageViewScrollPhysics(
                      allowSwipeForward: _currentPage == 3
                          ? _isDOBComplete
                          : (selectedFashionPreference != null),
                      currentPage: _currentPage,
                      onRestrictedSwipe: _currentPage == 3
                          ? _showDOBRequiredSnackBar
                          : _showSelectionRequiredSnackBar,
                      parent: BouncingScrollPhysics(),
                    ),
                    itemCount: 7,
                    onPageChanged: _handlePageChange,
                    itemBuilder: (context, index) {
                      return Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center, // Center vertically
                        children: [
                          Transform(
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.001)
                              ..rotateY(_rotationY)
                              ..rotateZ(
                                  _bendFactor * (_rotationY < 0 ? -1 : 1)),
                            alignment: Alignment.center,
                            child: Card(
                              elevation: 8,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    16), // Uniform radius for all corners
                              ),
                              margin: EdgeInsets.symmetric(horizontal: 40),
                              shadowColor: Colors.transparent,
                              surfaceTintColor: Colors.transparent,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                      16), // Uniform radius for all corners
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color.fromRGBO(0, 0, 0, 0.1),
                                      offset: Offset(0, 4),
                                      blurRadius: 24,
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                      16), // Uniform radius for all corners
                                  child: AnimatedContainer(
                                    duration: Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                    width: MediaQuery.of(context).size.width *
                                        0.85,
                                    height: MediaQuery.of(context).size.height *
                                        0.65,
                                    color: _smallerCardColor,
                                    child: _buildPageContent(index),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageContent(int index) {
    switch (index) {
      case 0:
        return _buildInfoPage("Let's make this official.",
            "Swipe right on good style. Tell us a bit about you.");
      case 1:
        return _buildNamePage();
      case 2:
        return _buildPhonePage();
      case 3:
        return DOBPage(
          selectedDay: selectedDay,
          selectedMonth: selectedMonth,
          selectedYear: selectedYear,
          days: days,
          months: months,
          years: years,
          onDayChanged: (value) => setState(() {
            selectedDay = value;
            _updateDaysList(); // Update days based on selected month and year
          }),
          onMonthChanged: (value) => setState(() {
            selectedMonth = value;
            _updateDaysList(); // Update days based on selected month and year
          }),
          onYearChanged: (value) => setState(() {
            selectedYear = value;
            _updateDaysList(); // Update days based on selected month and year
          }),
          animationController: _animationController,
          fadeAnimation: _fadeAnimation,
          pageController: _pageController,
        );
      case 4:
        return _buildWelcomePage();
      case 5:
        return selectedFashionPreference == "Men"
            ? _buildMenStylePreferencePage()
            : _buildWomenStylePreferencePage();
      case 6:
        return _buildCompletionPage();
      default:
        return Container();
    }
  }

  void _updateDaysList() {
    if (selectedMonth != null && selectedYear != null) {
      int daysInMonth = _getDaysInMonth(selectedMonth!, selectedYear!);
      setState(() {
        days = List.generate(daysInMonth, (index) => index + 1);
        // Reset selected day if it's greater than the new max days
        if (selectedDay != null && selectedDay! > daysInMonth) {
          selectedDay = null;
        }
      });
    }
  }

  int _getDaysInMonth(int month, int year) {
    if (month == 2) {
      // Check for leap year
      bool isLeapYear = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
      return isLeapYear ? 29 : 28;
    }
    const List<int> daysPerMonth = [
      31, // January
      28, // February (updated above for leap years)
      31, // March
      30, // April
      31, // May
      30, // June
      31, // July
      31, // August
      30, // September
      31, // October
      30, // November
      31, // December
    ];
    return daysPerMonth[month - 1];
  }

  Widget _buildMenStylePreferencePage() {
    final List<Map<String, dynamic>> menStyles = [
      {
        "category": "Soft & Chill",
        "subcategories": ["soft boy", "pastel fits", "cozy core"]
      },
      {
        "category": "Trendy & Edgy",
        "subcategories": ["streetwear", "techwear", "skater boy"]
      },
      {
        "category": "Minimal & Classic",
        "subcategories": ["clean fit", "monochrome", "minimal wear"]
      },
      {
        "category": "Cultural & Occasion-Based",
        "subcategories": ["ethnic wear", "festive fit", "collegewear"]
      },
      {
        "category": "Mood-Based",
        "subcategories": ["laid-back", "confident", "smart casual"]
      },
    ];

    final Color backgroundColor = Color(0xFFFAF1E6);
    final Color primaryTextColor = Color(0xFF000000);
    final Color secondaryTextColor = Color(0xFF444444);
    final Color accentColor = Color(0xFF000000);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [backgroundColor, Color(0xFFFFF5E1)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0.4, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: _animationController,
                curve: Curves.easeOutQuint,
              )),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Text(
                  "Men's Style Preferences",
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0.6, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.1, 1.0, curve: Curves.easeOutQuint),
                ),
              ),
              child: FadeTransition(
                opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: Interval(0.1, 1.0, curve: Curves.easeOut),
                  ),
                ),
                child: Text(
                  "Select styles that resonate with you",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: secondaryTextColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(0, 0.3),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: Interval(0.2, 1.0, curve: Curves.easeOutQuint),
                  ),
                ),
                child: FadeTransition(
                  opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _animationController,
                      curve: Interval(0.2, 1.0, curve: Curves.easeOut),
                    ),
                  ),
                  child: ListView.builder(
                    itemCount: menStyles.length,
                    itemBuilder: (context, index) {
                      final style = menStyles[index];
                      return Container(
                        margin: EdgeInsets.only(bottom: 16),
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF1E6),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              style["category"],
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: primaryTextColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: (style["subcategories"] as List<String>)
                                  .map((subcategory) => GestureDetector(
                                        onTap: () async {
                                          setState(() {
                                            if (selectedSubcategories
                                                .contains(subcategory)) {
                                              selectedSubcategories
                                                  .remove(subcategory);
                                            } else {
                                              selectedSubcategories
                                                  .add(subcategory);
                                            }
                                          });
                                          print(
                                              selectedSubcategories.toString());
                                          await UserPreferences
                                              .saveUserSubcategories(
                                                  selectedSubcategories
                                                      .toList());
                                        },
                                        child: Chip(
                                          label: Text(
                                            subcategory,
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w500,
                                              color: selectedSubcategories
                                                      .contains(subcategory)
                                                  ? Colors.black
                                                  : Colors.white,
                                            ),
                                          ),
                                          backgroundColor: selectedSubcategories
                                                  .contains(subcategory)
                                              ? Colors.white
                                              : accentColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWomenStylePreferencePage() {
    final List<Map<String, dynamic>> womenStyles = [
      {
        "category": "Soft & Cute",
        "subcategories": ["soft girl", "pastel fits", "cozy core"]
      },
      {
        "category": "Trendy & Edgy",
        "subcategories": ["y2k", "streetwear", "baddie"]
      },
      {
        "category": "Minimal & Chic",
        "subcategories": ["clean girl", "minimal", "monochrome"]
      },
      {
        "category": "Cultural & Occasion-Based",
        "subcategories": ["ethnic", "festivewear", "collegewear"]
      },
      {
        "category": "Mood-Based",
        "subcategories": ["cozy", "elegant", "dopamine dressing"]
      },
    ];

    final Color backgroundColor = Color(0xFFFAF1E6);
    final Color primaryTextColor = Color(0xFF000000);
    final Color secondaryTextColor = Color(0xFF444444);
    final Color accentColor = Color(0xFF000000);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [backgroundColor, Color(0xFFFAF1E6)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0.4, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: _animationController,
                curve: Curves.easeOutQuint,
              )),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Text(
                  "Women's Style Preferences",
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0.6, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.1, 1.0, curve: Curves.easeOutQuint),
                ),
              ),
              child: FadeTransition(
                opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: Interval(0.1, 1.0, curve: Curves.easeOut),
                  ),
                ),
                child: Text(
                  "Choose styles that speak to you",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: secondaryTextColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(0, 0.3),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: Interval(0.2, 1.0, curve: Curves.easeOutQuint),
                  ),
                ),
                child: FadeTransition(
                  opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _animationController,
                      curve: Interval(0.2, 1.0, curve: Curves.easeOut),
                    ),
                  ),
                  child: ListView.builder(
                    itemCount: womenStyles.length,
                    itemBuilder: (context, index) {
                      final style = womenStyles[index];
                      return Container(
                        margin: EdgeInsets.only(bottom: 16),
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF1E6).withOpacity(0.7),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withOpacity(0.2),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              style["category"],
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: primaryTextColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: (style["subcategories"] as List<String>)
                                  .map((subcategory) => GestureDetector(
                                        onTap: () async {
                                          setState(() {
                                            if (selectedSubcategories
                                                .contains(subcategory)) {
                                              selectedSubcategories
                                                  .remove(subcategory);
                                            } else {
                                              selectedSubcategories
                                                  .add(subcategory);
                                            }
                                          });
                                          print(
                                              selectedSubcategories.toString());
                                          await UserPreferences
                                              .saveUserSubcategories(
                                                  selectedSubcategories
                                                      .toList());
                                        },
                                        child: Chip(
                                          label: Text(
                                            subcategory,
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w500,
                                              color: selectedSubcategories
                                                      .contains(subcategory)
                                                  ? Colors.black
                                                  : Colors.white,
                                            ),
                                          ),
                                          backgroundColor: selectedSubcategories
                                                  .contains(subcategory)
                                              ? Colors.white
                                              : accentColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0.5, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeOutQuint,
            )),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                'Welcome!',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF000000),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0.7, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Interval(0.1, 1.0, curve: Curves.easeOutQuint),
            )),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.1, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: Text(
                'Select your preference',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF000000),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          _buildAnimatedPreferenceButton(
            title: "Women's Fashion",
            onTap: () async {
              setState(() {
                selectedFashionPreference = "Women";
                _colorIndex = 5;
                _nextSmallerCardColor = _smallerCardColorSequence[5];
                _smallerCardColor = _nextSmallerCardColor;
              });
              await UserPreferences.saveUserGender("FEMALE");
              _pageController.jumpToPage(5);
            },
            delay: 0.2,
          ),
          const SizedBox(height: 16),
          _buildAnimatedPreferenceButton(
            title: "Men's Fashion",
            onTap: () async {
              setState(() {
                selectedFashionPreference = "Men";
                _colorIndex = 5;
                _nextSmallerCardColor = _smallerCardColorSequence[5];
                _smallerCardColor = _nextSmallerCardColor;
              });
              await UserPreferences.saveUserGender("MALE");
              _pageController.jumpToPage(5);
            },
            delay: 0.3,
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedPreferenceButton({
    required String title,
    required VoidCallback onTap,
    required double delay,
  }) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset(0, 0.5),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            delay,
            1.0,
            curve: Curves.easeOutQuint,
          ),
        ),
      ),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Interval(delay, 1.0, curve: Curves.easeOut),
          ),
        ),
        child: _buildPreferenceButton(title: title, onTap: onTap),
      ),
    );
  }

  Widget _buildPreferenceButton({
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Color(0xFF000000),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(Icons.circle_outlined, color: Colors.white),
            const SizedBox(width: 16),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoPage(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeOutQuint,
            )),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF000000),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.5),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(0.1, 1.0, curve: Curves.easeOutQuint),
              ),
            ),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.1, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF000000),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNamePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0.4, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeOutQuint,
            )),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                'Name',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF000000),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0.6, 0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(0.1, 1.0, curve: Curves.easeOutQuint),
              ),
            ),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.1, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: Text(
                "name for the records (and your future wardrobe)",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF444444),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.5),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(0.2, 1.0, curve: Curves.easeOutQuint),
              ),
            ),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.2, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: TextField(
                controller: _nameController,
                onChanged: (value) async {
                  await UserPreferences.updateDisplayName(value);
                },
                onSubmitted: (value) async {
                  await UserPreferences.updateDisplayName(
                      value); // Save the name
                  _pageController.nextPage(
                    duration: Duration(milliseconds: 300), // Smooth transition
                    curve: Curves.easeInOut,
                  ); // Move to the next slide
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.black, width: 2),
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF000000),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhonePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0.4, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeOutQuint,
            )),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                'Phone',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF000000),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0.6, 0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(0.1, 1.0, curve: Curves.easeOutQuint),
              ),
            ),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.1, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: Text(
                "number for cute texts only!",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF000000),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.5),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(0.2, 1.0, curve: Curves.easeOutQuint),
              ),
            ),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.2, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.black, width: 2),
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6B4F4F),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.5),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(0.3, 1.0, curve: Curves.easeOutQuint),
              ),
            ),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.3, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_phoneController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Please enter a phone number.',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFDCD7C9),
                            ),
                          ),
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }
                    setState(() {
                      showOtpPanel = true;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    "Submit",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.5),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(0.4, 1.0, curve: Curves.easeOutQuint),
              ),
            ),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.4, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    try {
                      final GoogleSignInAccount? googleUser = await GoogleSignIn(
                              clientId:
                                  "584684174591-ijnbad55psm7bcs1kfvur1bg0ebasu1r.apps.googleusercontent.com")
                          .signIn();
                      if (googleUser == null) {
                        // User canceled the sign-in
                        return;
                      }

                      final GoogleSignInAuthentication googleAuth =
                          await googleUser.authentication;

                      final AuthCredential credential =
                          GoogleAuthProvider.credential(
                        accessToken: googleAuth.accessToken,
                        idToken: googleAuth.idToken,
                      );

                      // Sign in to Firebase with the Google credential
                      final UserCredential userCredential = await FirebaseAuth
                          .instance
                          .signInWithCredential(credential);

                      final User? user = userCredential.user;

                      if (user != null) {
                        await UserPreferences.saveUserData(
                            user.email ?? "Unknown Email",
                            user.displayName ?? "Unknown Name",
                            await user.getIdToken() ?? "");
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Welcome, ${user.displayName}!',
                              style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                        _pageController.nextPage(
                          duration: Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Google Sign-In failed: $e',
                            style: TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.black),
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    "Or sign in with Google",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF000000),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (showOtpPanel) ...[
            const SizedBox(height: 24),
            SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0, 0.5),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.5, 1.0, curve: Curves.easeOutQuint),
                ),
              ),
              child: FadeTransition(
                opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: Interval(0.5, 1.0, curve: Curves.easeOut),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Enter OTP",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF000000),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.black, width: 2),
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        hintText: "Enter OTP",
                        hintStyle: GoogleFonts.poppins(
                          color: Colors.grey,
                        ),
                      ),
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6B4F4F),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_otpController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Please enter the OTP.',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFDCD7C9),
                                  ),
                                ),
                                duration: Duration(seconds: 2),
                              ),
                            );
                            return;
                          }
                          _pageController.nextPage(
                            duration: Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                          setState(() {
                            showOtpPanel = false;
                            _otpController.clear();
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          "Verify",
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompletionPage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeOutQuint,
            )),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF000000),
                ),
                child: Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 50,
                ),
              ),
            ),
          ),
          SizedBox(height: 40),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Interval(0.1, 1.0, curve: Curves.easeOutQuint),
            )),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.1, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: Text(
                "You're all set!",
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          SizedBox(height: 20),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Interval(0.2, 1.0, curve: Curves.easeOutQuint),
            )),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.2, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: Text(
                "Welcome to Drobb! Your fashion journey begins now.",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Color(0xFF000000),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          SizedBox(height: 60),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Interval(0.3, 1.0, curve: Curves.easeOutQuint),
            )),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(0.3, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: ElevatedButton(
                onPressed: _navigateToProductScreen,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF000000),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  "Get Started",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Separate StatefulWidget for DOB page to use AutomaticKeepAliveClientMixin
class DOBPage extends StatefulWidget {
  final int? selectedDay;
  final int? selectedMonth;
  final int? selectedYear;
  final List<int> days;
  final List<String> months;
  final List<int> years;
  final ValueChanged<int?> onDayChanged;
  final ValueChanged<int?> onMonthChanged;
  final ValueChanged<int?> onYearChanged;
  final AnimationController animationController;
  final Animation<double> fadeAnimation;
  final PageController pageController;

  const DOBPage({
    Key? key,
    required this.selectedDay,
    required this.selectedMonth,
    required this.selectedYear,
    required this.days,
    required this.months,
    required this.years,
    required this.onDayChanged,
    required this.onMonthChanged,
    required this.onYearChanged,
    required this.animationController,
    required this.fadeAnimation,
    required this.pageController,
  }) : super(key: key);

  @override
  _DOBPageState createState() => _DOBPageState();
}

class _DOBPageState extends State<DOBPage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  // Fixed indices for CupertinoPicker
  int _dayIndex = 0;
  int _monthIndex = 0;
  int _yearIndex = 0;

  @override
  void initState() {
    super.initState();
    // Initialize picker indices based on selected values
    if (widget.selectedDay != null) {
      _dayIndex = widget.days.indexOf(widget.selectedDay!);
      if (_dayIndex == -1) _dayIndex = 0;
    }
    if (widget.selectedMonth != null) {
      _monthIndex = widget.selectedMonth! - 1;
      if (_monthIndex < 0 || _monthIndex >= widget.months.length)
        _monthIndex = 0;
    }
    if (widget.selectedYear != null) {
      _yearIndex = widget.years.indexOf(widget.selectedYear!);
      if (_yearIndex == -1) _yearIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0.4, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: widget.animationController,
              curve: Curves.easeOutQuint,
            )),
            child: FadeTransition(
              opacity: widget.fadeAnimation,
              child: Text(
                'Date of Birth',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF000000),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0.6, 0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: widget.animationController,
                curve: Interval(0.1, 1.0, curve: Curves.easeOutQuint),
              ),
            ),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: widget.animationController,
                  curve: Interval(0.1, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: Text(
                "Please select your date of birth",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF000000),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Month Picker
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Month',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF000000),
                      ),
                    ),
                    Container(
                      height: 120,
                      child: CupertinoPicker(
                        itemExtent: 32.0,
                        onSelectedItemChanged: (index) async {
                          setState(() {
                            _monthIndex = index;
                            widget.onMonthChanged(index + 1);
                          });
                          await UserPreferences.saveUserDateOfBirth(
                            "${widget.selectedDay?.toString().padLeft(2, '0') ?? 'DD'}/${(index + 1).toString().padLeft(2, '0')}/${widget.selectedYear ?? 'YYYY'}",
                          );
                        },
                        children: widget.months
                            .map((month) => Center(
                                  child: Text(
                                    month,
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF000000),
                                    ),
                                  ),
                                ))
                            .toList(),
                        scrollController: FixedExtentScrollController(
                          initialItem: _monthIndex,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Day Picker
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Day',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF000000),
                      ),
                    ),
                    Container(
                      height: 120,
                      child: CupertinoPicker(
                        itemExtent: 32.0,
                        onSelectedItemChanged: (index) async {
                          setState(() {
                            _dayIndex = index;
                            widget.onDayChanged(widget.days[index]);
                          });
                          await UserPreferences.saveUserDateOfBirth(
                            "${widget.days[index].toString().padLeft(2, '0')}/${widget.selectedMonth?.toString().padLeft(2, '0') ?? 'MM'}/${widget.selectedYear ?? 'YYYY'}",
                          );
                        },
                        children: widget.days
                            .map((day) => Center(
                                  child: Text(
                                    day.toString().padLeft(2, '0'),
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF000000),
                                    ),
                                  ),
                                ))
                            .toList(),
                        scrollController: FixedExtentScrollController(
                          initialItem: _dayIndex,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Year Picker
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Year',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF000000),
                      ),
                    ),
                    Container(
                      height: 120,
                      child: CupertinoPicker(
                        itemExtent: 32.0,
                        onSelectedItemChanged: (index) async {
                          setState(() {
                            _yearIndex = index;
                            widget.onYearChanged(widget.years[index]);
                          });
                          await UserPreferences.saveUserDateOfBirth(
                            "${widget.selectedDay?.toString().padLeft(2, '0') ?? 'DD'}/${widget.selectedMonth?.toString().padLeft(2, '0') ?? 'MM'}/${widget.years[index]}",
                          );
                        },
                        children: widget.years
                            .map((year) => Center(
                                  child: Text(
                                    year.toString(),
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF000000),
                                    ),
                                  ),
                                ))
                            .toList(),
                        scrollController: FixedExtentScrollController(
                          initialItem: _yearIndex,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.5),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: widget.animationController,
                curve: Interval(0.3, 1.0, curve: Curves.easeOutQuint),
              ),
            ),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: widget.animationController,
                  curve: Interval(0.3, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (widget.selectedDay == null ||
                        widget.selectedMonth == null ||
                        widget.selectedYear == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Please select your full date of birth.',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFDCD7C9),
                            ),
                          ),
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }
                    widget.pageController.nextPage(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    "Continue",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
