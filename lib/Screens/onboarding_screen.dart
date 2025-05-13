import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'mainScreen.dart';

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
    if (currentPage == 3 && !allowSwipeForward && offset < 0) {
      onRestrictedSwipe();
      return 0.0;
    }
    return super.applyPhysicsToUserOffset(position, offset);
  }

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    if (currentPage == 3 && !allowSwipeForward && value > position.pixels) {
      onRestrictedSwipe();
      return value - position.pixels;
    }
    return super.applyBoundaryConditions(position, value);
  }

  @override
  Simulation? createBallisticSimulation(
      ScrollMetrics position, double velocity) {
    if (currentPage == 3 && !allowSwipeForward && velocity > 0) {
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
  final TextEditingController _otpController =
      TextEditingController(); // Controller for OTP input

  // State variable to toggle OTP panel visibility
  bool showOtpPanel = false;

  // Track the selected fashion preference
  String? selectedFashionPreference;

  // Animation controller for enhanced transitions of smaller card
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Animation controller for larger card swipe
  late AnimationController _largerCardAnimationController;
  late Animation<double> _largerCardAnimation;
  double _largerCardOffset = 0.0;
  Color _largerCardColor = Color(0xFF710014); // Initial color
  Color _nextLargerCardColor = Color(0xFF52130C); // Color for the sliding card
  double _previousPage = 0.0;
  bool _isAnimatingLargerCard = false;

  // Color sequence for larger card
  final List<Color> _colorSequence = [
    Color(0xFF52130C), // Slide 0: Let's make this official
    Color(0xFFF2F1ED), // Slide 1: Name
    Color(0xFF411528), // Slide 2: Phone
    Color(0xFFF6DCDA), // Slide 3: Welcome
    Color(0xFFCEA3A6), // Slide 4: Style Preferences
    Color(0xFFE6DDA9), // Slide 5: Completion
  ];
  int _colorIndex = -1; // Start at -1 so first swipe sets it to 0

  // Color sequence for smaller card
  final List<Color> _smallerCardColorSequence = [
    Color(0xFFF2F1ED), // Slide 0: Let's make this official
    Color(0xFF411528), // Slide 1: Name
    Color(0xFFF2F1ED), // Slide 2: Phone
    Color(0xFFF2F1ED), // Slide 3: Welcome
    Color(0xFFF2F1ED), // Slide 4: Style Preferences
    Color(0xFFF2F1ED), // Slide 5: Completion
  ];
  Color _smallerCardColor = Color(0xFFF2F1ED); // Initial color for smaller card
  Color _nextSmallerCardColor =
      Color(0xFFF2F1ED); // Color for the next smaller card

  // Flag to prevent multiple transitions
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    // Animation for smaller card transitions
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

    // Animation for larger card swipe
    _largerCardAnimationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
    _largerCardAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _largerCardAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    // Listener for smaller card animation reset
    _pageController.addListener(() {
      if (_pageController.page != null) {
        final currentPage = _pageController.page!;
        // Update smaller card animation
        if (currentPage.round() != _currentPage) {
          _animationController.reset();
          _animationController.forward();
        }
        _previousPage = currentPage;
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _animationController.dispose();
    _largerCardAnimationController.dispose();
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

  void _handlePageChange(int page) {
    if (_isAnimatingLargerCard) return; // Prevent multiple animations

    setState(() {
      _isAnimatingLargerCard = true;
      _currentPage = page;

      // Determine swipe direction for larger card
      final isSwipingForward = page > _previousPage;
      _largerCardOffset = isSwipingForward
          ? -MediaQuery.of(context).size.width // Slide in from left
          : MediaQuery.of(context).size.width; // Slide in from right

      // Update to the next color in the sequence for larger card
      _colorIndex = page; // Use page directly to match slide index
      _nextLargerCardColor = _colorSequence[_colorIndex];

      // Update to the next color in the sequence for smaller card
      _nextSmallerCardColor = _smallerCardColorSequence[page];
    });

    // Start the larger card animation (and smaller card color change)
    _largerCardAnimationController.reset();
    _largerCardAnimationController.forward().then((_) {
      setState(() {
        _largerCardColor = _nextLargerCardColor;
        _smallerCardColor = _nextSmallerCardColor;
        _largerCardOffset = 0.0;
        _isAnimatingLargerCard = false;
      });
    });
  }

  void _navigateToProductScreen() {
    if (_isNavigating) return; // Prevent multiple navigations

    setState(() {
      _isNavigating = true;
    });

    // Use pushReplacement to replace the current screen with the main screen
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SwipeableProductScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // Create a smooth slide transition from right to left
          var begin = Offset(1.0, 0.0);
          var end = Offset.zero;
          var curve = Curves.easeOutQuint; // Use a smoother curve
          var tween =
              Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration:
            Duration(milliseconds: 500), // Slightly longer for smoother effect
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFF1),
      body: Stack(
        children: [
          // Larger background card with animation
          Stack(
            children: [
              // Background layer (current color)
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
                      color: _largerCardColor,
                      borderRadius: BorderRadius.circular(0),
                    ),
                  ),
                ),
              ),
              // Sliding layer (next color)
              AnimatedBuilder(
                animation: _largerCardAnimationController,
                builder: (context, child) {
                  final offset =
                      _largerCardOffset * (1 - _largerCardAnimation.value);
                  return Positioned(
                    left: offset,
                    right: -offset,
                    top: 0,
                    bottom: 0,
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
                          color: _nextLargerCardColor,
                          borderRadius: BorderRadius.circular(0),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          // Column with progress bar and PageView for the smaller card
          SafeArea(
            bottom:
                false, // Ignore bottom padding to allow the smaller card to touch the bottom
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 16.0),
                  child: Row(
                    children: List.generate(
                      6, // Updated to 6 pages
                      (index) => Expanded(
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 500),
                          height: 4,
                          margin: EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: index <= _currentPage
                                ? Colors.black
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
                      allowSwipeForward: selectedFashionPreference != null,
                      currentPage: _currentPage,
                      onRestrictedSwipe: _showSelectionRequiredSnackBar,
                      parent: BouncingScrollPhysics(),
                    ),
                    itemCount: 6, // Updated to 6 pages
                    onPageChanged: _handlePageChange,
                    itemBuilder: (context, index) {
                      // Calculate rotation based on page position
                      double pageOffset = 0;
                      if (_pageController.position.haveDimensions) {
                        pageOffset = index - _pageController.page!;
                      }

                      // Apply rotation and bend effect
                      final double rotationY =
                          pageOffset * 0.3; // Controls rotation intensity
                      final double bendFactor =
                          pageOffset.abs() * 0.1; // Controls bend intensity

                      return Column(
                        mainAxisAlignment: MainAxisAlignment
                            .end, // Align the smaller card to the bottom
                        children: [
                          Transform(
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.001) // Perspective effect
                              ..rotateY(rotationY) // Horizontal rotation
                              ..rotateZ(bendFactor *
                                  (pageOffset < 0 ? -1 : 1)), // Bend effect
                            alignment: Alignment.center,
                            child: Card(
                              elevation: 8,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                ), // Rounded corners at the top only
                              ),
                              margin: EdgeInsets.symmetric(horizontal: 40),
                              child: ClipRRect(
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                ), // Match the Card's border radius for consistent clipping
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  width:
                                      MediaQuery.of(context).size.width * 0.8,
                                  height:
                                      MediaQuery.of(context).size.height * 0.8,
                                  color:
                                      _smallerCardColor, // Dynamic color for smaller card
                                  child: _buildPageContent(index),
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
        return _buildWelcomePage();
      case 4:
        return selectedFashionPreference == "Men"
            ? _buildMenStylePreferencePage()
            : _buildWomenStylePreferencePage();
      case 5:
        return _buildCompletionPage();
      default:
        return Container();
    }
  }

  Widget _buildMenStylePreferencePage() {
    final List<Map<String, dynamic>> menStyles = [
      {
        "category": "Soft & Chill",
        "subcategories": ["soft boy", "pastel fits", "cozy core"],
      },
      {
        "category": "Trendy & Edgy",
        "subcategories": ["streetwear", "techwear", "skater boy"],
      },
      {
        "category": "Minimal & Classic",
        "subcategories": ["clean fit", "monochrome", "minimal wear"],
      },
      {
        "category": "Cultural & Occasion-Based",
        "subcategories": ["ethnic wear", "festive fit", "collegewear"],
      },
      {
        "category": "Mood-Based",
        "subcategories": ["laid-back", "confident", "smart casual"],
      },
    ];

    // Men's style-specific colors
    final Color backgroundColor = Color(0xFF2C3E50); // Dark blue-gray
    final Color primaryTextColor = Color(0xFFECF0F1); // Off-white
    final Color secondaryTextColor = Color(0xFFBDC3C7); // Light gray
    final Color accentColor = Color(0xFF3498DB); // Bright blue

    return Container(
      decoration: BoxDecoration(
        // Gradient background for men's page
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [backgroundColor, Color(0xFF34495E)],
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
                  style: GoogleFonts.montserrat(
                    // Changed font to Montserrat
                    fontSize: 28, // Larger font size
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                    letterSpacing: 1.2, // Added letter spacing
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
                  style: GoogleFonts.roboto(
                    // Changed font to Roboto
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
                          color: backgroundColor.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: accentColor.withOpacity(0.3), width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              style["category"],
                              style: GoogleFonts.montserrat(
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
                                  .map((subcategory) => Chip(
                                        label: Text(
                                          subcategory,
                                          style: GoogleFonts.roboto(
                                            fontWeight: FontWeight.w500,
                                            color: backgroundColor,
                                          ),
                                        ),
                                        backgroundColor:
                                            accentColor.withOpacity(0.8),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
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
        "subcategories": ["soft girl", "pastel fits", "cozy core"],
      },
      {
        "category": "Trendy & Edgy",
        "subcategories": ["y2k", "streetwear", "baddie"],
      },
      {
        "category": "Minimal & Chic",
        "subcategories": ["clean girl", "minimal", "monochrome"],
      },
      {
        "category": "Cultural & Occasion-Based",
        "subcategories": ["ethnic", "festivewear", "collegewear"],
      },
      {
        "category": "Mood-Based",
        "subcategories": ["cozy", "elegant", "dopamine dressing"],
      },
    ];

    // Women's style-specific colors
    final Color backgroundColor = Color(0xFFF2F1ED); // Soft pink background
    final Color primaryTextColor = Color(0xFF9D174D); // Deep pink
    final Color secondaryTextColor = Color(0xFFBE185D); // Medium pink
    final Color accentColor = Color(0xFFEC4899); // Bright pink

    return Container(
      decoration: BoxDecoration(
        // Gradient background for women's page
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [backgroundColor, Color(0xFFFCE7F3)],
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
                  style: GoogleFonts.playfairDisplay(
                    // Elegant serif font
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
                  style: GoogleFonts.lato(
                    // Clean sans-serif font
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: secondaryTextColor,
                    fontStyle: FontStyle.italic,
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
                          color: Colors.white.withOpacity(0.7),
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
                              style: GoogleFonts.playfairDisplay(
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
                                  .map((subcategory) => Chip(
                                        label: Text(
                                          subcategory,
                                          style: GoogleFonts.lato(
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                          ),
                                        ),
                                        backgroundColor: accentColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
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
                  color: Color(0xFFF6DCDA),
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
                  color: Color(0xFFF6DCDA),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          _buildAnimatedPreferenceButton(
            title: "Women's Fashion",
            onTap: () {
              setState(() {
                selectedFashionPreference = "Women";
                _colorIndex = 4; // Jump to index 4 for slide 4
                _nextLargerCardColor = _colorSequence[_colorIndex];
                _largerCardColor = _nextLargerCardColor;
                _nextSmallerCardColor = _smallerCardColorSequence[4];
                _smallerCardColor = _nextSmallerCardColor;
              });
              _pageController.jumpToPage(4);
            },
            delay: 0.2,
          ),
          const SizedBox(height: 16),
          _buildAnimatedPreferenceButton(
            title: "Men's Fashion",
            onTap: () {
              setState(() {
                selectedFashionPreference = "Men";
                _colorIndex = 4; // Jump to index 4 for slide 4
                _nextLargerCardColor = _colorSequence[_colorIndex];
                _largerCardColor = _nextLargerCardColor;
                _nextSmallerCardColor = _smallerCardColorSequence[4];
                _smallerCardColor = _nextSmallerCardColor;
              });
              _pageController.jumpToPage(4);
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
          color: Color(0xFFF6DCDA),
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
                  color: Color.fromARGB(255, 255, 255, 255),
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
                  color: Color.fromARGB(255, 255, 255, 255),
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
                      showOtpPanel = true; // Show OTP panel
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
                  onPressed: () {
                    // Placeholder for Google Sign-In logic
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Google Sign-In not implemented yet.',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFDCD7C9),
                          ),
                        ),
                        duration: Duration(seconds: 2),
                      ),
                    );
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
                          // Proceed to the next page after OTP verification
                          _pageController.nextPage(
                            duration: Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                          setState(() {
                            showOtpPanel = false; // Hide OTP panel
                            _otpController.clear(); // Clear OTP input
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
          // Checkmark icon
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
                  color: const Color.fromARGB(255, 0, 0, 0),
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
          // "You're all set!" text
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
          // Welcome message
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
                  color: Colors.black54,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          // Add space before the button
          SizedBox(height: 60),
          // Get Started Button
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
                  backgroundColor: Color(0xFF52130C),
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
