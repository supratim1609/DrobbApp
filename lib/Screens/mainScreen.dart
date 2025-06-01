import 'dart:convert';

import 'package:drobb/requests.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../state/UserPreferences.dart';
import 'cartScreen.dart';
import 'messagesScreen.dart';
import 'FilterScreen.dart';
import 'notificationScreen.dart';
import 'profileScreen.dart';
import 'TutorialPopup.dart';
import 'dart:ui';

enum SwipeDirection { none, left, right, up }

class SwipeableProductScreen extends StatefulWidget {
  @override
  _SwipeableProductScreenState createState() => _SwipeableProductScreenState();
}

class _SwipeableProductScreenState extends State<SwipeableProductScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late List<Widget> _screens;

  late AnimationController _animationController;
  late Animation<double> _indicatorPosition;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(navigateToSavedScreen: _navigateToSavedScreen),
      // ForYouScreen(),
      SavedProductsScreen(title: "My Drobb",), // Updated to use the new SavedProductsScreen
      BrandsScreen(),
      CartScreen(),
      ProfileScreen(
          userEmail:
              'user@example.com'), // Now navigating to the new ProfileScreen
    ];

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _indicatorPosition = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(
          parent: _animationController, curve: Curves.fastOutSlowIn),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateIndicatorPosition(_currentIndex);
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _navigateToSavedScreen() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SavedProductsScreen(title:"Your Drobb"),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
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
  }

  void _updateIndicatorPosition(int index) {
    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = screenWidth / 5;
    final targetPosition = (index * itemWidth) + (itemWidth / 2) - 15;

    _indicatorPosition = Tween<double>(
      begin: _indicatorPosition.value,
      end: targetPosition,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward(from: 0);
  }

  void _onBottomNavTapped(int index) {
    setState(() => _currentIndex = index);
    _updateIndicatorPosition(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: _screens[_currentIndex],
      bottomNavigationBar: Stack(
        children: [
          BottomNavigationBar(
            backgroundColor: const Color(0xFFFFFFFF),
            currentIndex: _currentIndex,
            selectedItemColor: const Color(0xFF550970),
            unselectedItemColor: const Color(0xFF550970),
            type: BottomNavigationBarType.fixed,
            onTap: _onBottomNavTapped,
            items: [
              BottomNavigationBarItem(
                icon: Container(
                  width: 24,
                  height: 23,
                  alignment: Alignment.center,
                  child: Text(
                    "D",
                    style: GoogleFonts.montserrat(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.normal,
                      color: const Color(0xFF550970),
                      height: 16 / 18,
                    ),
                  ),
                ),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/images/MyDrobb.jpg',
                  width: 25,
                  height: 25,
                  fit: BoxFit.contain,
                ),
                label: 'My Drobb',
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/images/brand.jpg',
                  width: 25,
                  height: 25,
                  fit: BoxFit.contain,
                ),
                label: 'Brand',
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/images/bag.jpg',
                  width: 21.802,
                  height: 23.544,
                  fit: BoxFit.contain,
                ),
                label: 'Bag',
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/images/profile.jpg',
                  width: 22.759,
                  height: 22,
                  fit: BoxFit.contain,
                ),
                label: 'Profile',
              ),
            ],
            selectedLabelStyle: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.normal,
              color: const Color(0xFF550970),
              height: 32 / 12,
            ),
            unselectedLabelStyle: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.normal,
              color: const Color(0xFF550970),
              height: 32 / 12,
            ),
          ),
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Positioned(
                bottom: 0,
                left: _indicatorPosition.value,
                child: Container(
                  width: 30,
                  height: 3,
                  color: const Color(0xFF550970),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class SavedProductsScreen extends StatefulWidget {
  final String title;
  const SavedProductsScreen({Key? key, required this.title}) : super(key: key);
  @override
  _SavedProductsScreenState createState() => _SavedProductsScreenState();
}

class _SavedProductsScreenState extends State<SavedProductsScreen> {
  List<dynamic> products = [];

  @override
  void initState() {
    super.initState();
    _fetchSaved(); // Fetch saved products when the screen is initialized
    // Optionally, you can fetch saved products from Firestore or any other source here

  }

  Future<void> _fetchSaved() async {

    try {
      final String? token = await UserPreferences.getUserToken();

      final response = await http.get(
        Uri.parse('${dotenv.env['BASE_URL']}/matches?status=LIKED'),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> fetchedProducts = responseData['matches'];
        // final int totalPages = responseData['pagination']['pages'];

        setState(() {
          products.addAll(fetchedProducts.map((product) {
            return {
              'id': product['product']['id'],
              'images': product['product']['images'],
              'title': product['product']['name'],
              'brand': product['product']['supplier']['businessName'],
              'price': product['product']['price'],
              'description': product['product']['description'],
              'stockBySize': product['product']['stockBySize'],
              'rating': "5",
            };
          }).toList());
        });
      } else {
        print('Failed to fetch liked products: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching liked products: $e');
    } finally {
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFA666C0),
                Color(0xFF080930),
              ],
            ),
          ),
        ),
        elevation: 0,
        title: Text(
          widget.title,
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.6,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    products[index]['images'][0],
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported, size: 40),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ForYouScreen extends StatelessWidget {
  final List<Map<String, String>> wishlists = [
    {'image': 'assets/images/011.jpg', 'title': 'SnapBack'},
    {'image': 'assets/images/012.jpg', 'title': 'Binaf'},
    {'image': 'assets/images/27.jpg', 'title': 'SnapBack'},
    {'image': 'assets/images/26.jpg', 'title': 'Binaf'},
    {'image': 'assets/images/25.jpg', 'title': 'SnapBack'},
    {'image': 'assets/images/24.jpg', 'title': 'Binaf'},
    {'image': 'assets/images/12.jpg', 'title': 'Binaf'},
    {'image': 'assets/images/13.jpg', 'title': 'Binaf'},
    {'image': 'assets/images/14.jpg', 'title': 'Binaf'},
    {'image': 'assets/images/15.jpg', 'title': 'Binaf'},
    {'image': 'assets/images/17.jpg', 'title': 'Binaf'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFA666C0),
                Color(0xFF080930),
              ],
            ),
          ),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () {
            // Navigate to the first tab (HomeScreen) in the bottom navigation
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => SwipeableProductScreen(),
              ),
              (route) => false,
            );
          },
        ),
        title: Text(
          'My Drobb',
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 115 / 200,
              ),
              itemCount: wishlists.length,
              itemBuilder: (context, index) {
                final wishlist = wishlists[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    wishlist['image']!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported, size: 40),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class BrandsScreen extends StatefulWidget {
  @override
  _BrandsScreenState createState() => _BrandsScreenState();
}

class _BrandsScreenState extends State<BrandsScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String _selectedFilter = 'All';

  final List<Map<String, String>> carouselItems = [
    {
      'image': 'assets/images/12.jpg',
    },
    {
      'image': 'assets/images/13.jpg',
    },
    {
      'image': 'assets/images/14.jpg',
    },
  ];

  final List<String> brandImages = [
    'assets/images/12.jpg',
    'assets/images/13.jpg',
    'assets/images/14.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFA666C0),
                Color(0xFF080930),
              ],
            ),
          ),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => SwipeableProductScreen(),
              ),
              (route) => false,
            );
          },
        ),
        title: Text(
          'Brands',
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(
                width: 380,
                height: 192,
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },
                      itemCount: carouselItems.length,
                      itemBuilder: (context, index) {
                        return Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.asset(
                              carouselItems[index]['image']!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          carouselItems.length,
                          (index) => Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _currentPage == index
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.5),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    FilterButton(
                      label: 'All',
                      isSelected: _selectedFilter == 'All',
                      onTap: () => setState(() => _selectedFilter = 'All'),
                    ),
                    const SizedBox(width: 12),
                    FilterButton(
                      label: 'Women',
                      isSelected: _selectedFilter == 'Women',
                      onTap: () => setState(() => _selectedFilter = 'Women'),
                    ),
                    const SizedBox(width: 12),
                    FilterButton(
                      label: 'Men',
                      isSelected: _selectedFilter == 'Men',
                      onTap: () => setState(() => _selectedFilter = 'Men'),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BrandDetailScreen(
                                  brandName: 'Adidas',
                                ),
                              ),
                            );
                          },
                          child: Container(
                            height: 240,
                            margin: const EdgeInsets.only(right: 8, bottom: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: AssetImage(brandImages[0]),
                                fit: BoxFit.cover,
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.bottomLeft,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withOpacity(0.7),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Text(
                                    'adidas',
                                    style: GoogleFonts.montserrat(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BrandDetailScreen(
                                      brandName: 'CIDER',
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                height: 112,
                                margin:
                                    const EdgeInsets.only(left: 8, bottom: 18),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  image: DecorationImage(
                                    image: AssetImage(brandImages[2]),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                child: Stack(
                                  alignment: Alignment.bottomLeft,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black.withOpacity(0.7),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Text(
                                        'CIDER',
                                        style: GoogleFonts.montserrat(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BrandDetailScreen(
                                      brandName: 'Levi\'s',
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                height: 112,
                                margin:
                                    const EdgeInsets.only(left: 8, bottom: 15),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  image: DecorationImage(
                                    image: AssetImage(brandImages[1]),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                child: Stack(
                                  alignment: Alignment.bottomLeft,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black.withOpacity(0.7),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Text(
                                        'Levi\'s',
                                        style: GoogleFonts.montserrat(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BrandDetailScreen(
                                      brandName: 'CIDER',
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                height: 112,
                                margin:
                                    const EdgeInsets.only(right: 8, bottom: 16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  image: DecorationImage(
                                    image: AssetImage(brandImages[2]),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                child: Stack(
                                  alignment: Alignment.bottomLeft,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black.withOpacity(0.7),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Text(
                                        'CIDER',
                                        style: GoogleFonts.montserrat(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BrandDetailScreen(
                                      brandName: 'Levi\'s',
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                height: 112,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  image: DecorationImage(
                                    image: AssetImage(brandImages[1]),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                child: Stack(
                                  alignment: Alignment.bottomLeft,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black.withOpacity(0.7),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Text(
                                        'Levi\'s',
                                        style: GoogleFonts.montserrat(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BrandDetailScreen(
                                  brandName: 'Adidas',
                                ),
                              ),
                            );
                          },
                          child: Container(
                            height: 240,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: AssetImage(brandImages[0]),
                                fit: BoxFit.cover,
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.bottomLeft,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withOpacity(0.7),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Text(
                                    'adidas',
                                    style: GoogleFonts.montserrat(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FilterButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final String? iconPath;

  const FilterButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.iconPath,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF550970) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? const Color(0xFF550970) : Colors.grey,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (iconPath != null) ...[
                Image.asset(
                  iconPath!,
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BrandDetailScreen extends StatelessWidget {
  final String brandName;

  const BrandDetailScreen({Key? key, required this.brandName})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<String> productImages = [
      'assets/images/12.jpg',
      'assets/images/13.jpg',
      'assets/images/14.jpg',
      'assets/images/15.jpg',
      'assets/images/16.jpg',
      'assets/images/17.jpg',
      'assets/images/18.jpg',
      'assets/images/19.jpg',
      'assets/images/20.jpg',
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size(393, 116),
        child: AppBar(
          flexibleSpace: Container(
            width: 393,
            height: 116,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFA666C0),
                  Color(0xFF080930),
                ],
              ),
            ),
          ),
          elevation: 0,
          title: Text(
            brandName,
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: false,
          leading: IconButton(
            icon:
                const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 115 / 200,
                ),
                itemCount: productImages.length,
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      productImages[index],
                      width: 115,
                      height: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 115,
                        height: 200,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported, size: 40),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final VoidCallback navigateToSavedScreen;

  const HomeScreen({required this.navigateToSavedScreen});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  List<Map<String, dynamic>> products = [];

  List<Map<String, dynamic>> savedProducts = [];
  List<Map<String, dynamic>> cartProducts = [];
  List<Map<String, dynamic>> rejectedProducts = [];

  AnimationController? _animationController;
  Animation<double>? _translateX;
  Animation<double>? _translateY;
  Animation<double>? _rotateZ;
  Animation<double>? _scale;
  Animation<double>? _opacity;
  int totalBrowsedProducts = 0;
  int _currentIndex = 0;
  SwipeDirection _swipeDirection = SwipeDirection.none;

  // Tutorial state
  bool _showTutorial = true;
  int _currentTutorialStep = 0;
  int _page = 1; // Start with page 1
  bool _isLoading = false;

  Future<void> _fetchProducts() async {
    if (_isLoading) return; // Prevent multiple simultaneous requests
    setState(() {
      _isLoading = true;
    });

    try {
      final String? token = await UserPreferences.getUserToken();

      final response = await http.get(
        Uri.parse('${dotenv.env['BASE_URL']}/products?limit=10&page=$_page'),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> fetchedProducts = responseData['products'];
        final int totalPages = responseData['pagination']['pages'];

        setState(() {
          products.addAll(fetchedProducts.map((product) {
            return {
              'id': product['id'],
              'images': product['images'],
              'title': product['name'],
              'brand': product['supplier']['businessName'],
              'price': product['price'],
              'description': product['description'],
              'stockBySize': product['stockBySize'],
              'rating': "5",
            };
          }).toList());
          if (_page >= totalPages) {
            _page = 1; // Reset to the first page
          } else {
            _page++; // Increment the page for the next fetch
          }
        });
      } else {
        print('Failed to fetch products: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching products: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    _initializeAnimationController();

    // Assuming this is the first visit from onboarding screen
    // In a real app, you might use SharedPreferences to track if the tutorial has been shown
    _showTutorial = false;
  }

  void _initializeAnimationController() {
    _animationController?.dispose();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
      debugLabel: 'swipeAnimation',
    )..addListener(() {
        setState(() {});
      });

    _animationController!.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          final product = products[_currentIndex];
          switch (_swipeDirection) {
            case SwipeDirection.right:
              savedProducts.add(product);
              likeProduct(context, product['id']);
              break;
            case SwipeDirection.left:
              rejectedProducts.add(product);
              break;
            case SwipeDirection.up:
              cartProducts.add(product);
              addToCart(context, product['id'], product['stockBySize'][0]['size']);
              break;
            default:
              break;
          }
          products.removeAt(_currentIndex);
          if (_currentIndex >= products.length && products.isNotEmpty) {
            _currentIndex = products.length - 1;
          }
          _swipeDirection = SwipeDirection.none;
          _animationController!.reset();

          if (products.length == 5) {
            _fetchProducts();
          }
        });
      }
    });
  }

  void _setupAnimation(SwipeDirection direction, int index) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    _swipeDirection = direction;
    _currentIndex = index;

    switch (direction) {
      case SwipeDirection.left:
        _translateX =
            Tween<double>(begin: 0, end: -screenWidth).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutCubic,
        ));
        _translateY =
            Tween<double>(begin: 0, end: -100).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutCubic,
        ));
        _rotateZ = Tween<double>(begin: 0, end: -0.5).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutCubic,
        ));
        break;
      case SwipeDirection.right:
        _translateX =
            Tween<double>(begin: 0, end: screenWidth).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutCubic,
        ));
        _translateY =
            Tween<double>(begin: 0, end: -100).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutCubic,
        ));
        _rotateZ = Tween<double>(begin: 0, end: 0.5).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutCubic,
        ));
        break;
      case SwipeDirection.up:
        _translateX = Tween<double>(begin: 0, end: 0).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutCubic,
        ));
        _translateY =
            Tween<double>(begin: 0, end: -screenHeight).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutCubic,
        ));
        _rotateZ = Tween<double>(begin: 0, end: 0.3).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutCubic,
        ));
        break;
      default:
        break;
    }

    _scale = Tween<double>(begin: 1.0, end: 0.8).animate(CurvedAnimation(
      parent: _animationController!,
      curve: Curves.elasticIn,
    ));

    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeInOutCubic,
    ));
    print(
        'Setting up animation for direction: $direction, index: $totalBrowsedProducts');
    setState(() {
      totalBrowsedProducts++;
    });
  }

  void _undoLastRejection() {
    if (rejectedProducts.isNotEmpty) {
      final lastRejected = rejectedProducts.removeLast();
      setState(() {
        products.insert(0, lastRejected);
        _currentIndex = 0;
        _animationController!.reset();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Restored: ${lastRejected['title']}')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No rejected items to undo')),
      );
    }
  }

  void _showShareOptions(BuildContext context) {
    bool showSendButton = false;
    String selectedOption = '';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 48,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            const Icon(Icons.search, color: Colors.grey),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'Search',
                                  hintStyle: TextStyle(color: Colors.grey[400]),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(3, (index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                showSendButton = true;
                                selectedOption = 'Contact ${index + 1}';
                              });
                            },
                            child: Column(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    shape: BoxShape.circle,
                                    border:
                                        selectedOption == 'Contact ${index + 1}'
                                            ? Border.all(
                                                color: const Color(0xFF550970),
                                                width: 2)
                                            : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'C${index + 1}',
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text('Contact ${index + 1}',
                                    style: TextStyle(fontSize: 12)),
                              ],
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(3, (index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                showSendButton = true;
                                selectedOption = 'Contact ${index + 4}';
                              });
                            },
                            child: Column(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    shape: BoxShape.circle,
                                    border:
                                        selectedOption == 'Contact ${index + 4}'
                                            ? Border.all(
                                                color: const Color(0xFF550970),
                                                width: 2)
                                            : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'C${index + 4}',
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text('Contact ${index + 4}',
                                    style: TextStyle(fontSize: 12)),
                              ],
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildSocialOption(
                            'WhatsApp',
                            Icons.chat,
                            () {
                              setState(() {
                                showSendButton = true;
                                selectedOption = 'WhatsApp';
                              });
                            },
                            isSelected: selectedOption == 'WhatsApp',
                          ),
                          _buildSocialOption(
                            'Instagram',
                            Icons.camera_alt,
                            () {
                              setState(() {
                                showSendButton = true;
                                selectedOption = 'Instagram';
                              });
                            },
                            isSelected: selectedOption == 'Instagram',
                          ),
                          _buildSocialOption(
                            'Pinterest',
                            Icons.push_pin,
                            () {
                              setState(() {
                                showSendButton = true;
                                selectedOption = 'Pinterest';
                              });
                            },
                            isSelected: selectedOption == 'Pinterest',
                          ),
                          _buildSocialOption(
                            'Copy Link',
                            Icons.link,
                            () {
                              setState(() {
                                showSendButton = true;
                                selectedOption = 'Copy Link';
                              });
                            },
                            isSelected: selectedOption == 'Copy Link',
                          ),
                        ],
                      ),
                      if (showSendButton) ...[
                        const SizedBox(height: 24),
                        Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF550970), Color(0xFF8B0DAD)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Shared via $selectedOption'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                            child: const Text(
                              'Send',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSocialOption(String title, IconData icon, VoidCallback onTap,
      {bool isSelected = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: const Color(0xFF550970), width: 2)
                  : null,
            ),
            child: Icon(
              icon,
              color: isSelected ? const Color(0xFF550970) : Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: Stack(
        children: [
          // Main content with blur effect when tutorial is active
          BackdropFilter(
            filter: _showTutorial
                ? ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0)
                : ImageFilter.blur(sigmaX: 0.0, sigmaY: 0.0),
            child: Column(
              children: [
                AppBar(
                  backgroundColor: const Color(0xFFFFFFFF),
                  elevation: 0,
                  centerTitle: false,
                  title: Row(
                    children: [
                      Image.asset(
                        'assets/images/phonelogo.jpg',
                        height: 30,
                      ),
                    ],
                  ),
                  actions: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => NotificationScreen()),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Image.asset(
                          'assets/images/noti.jpg',
                          width: 21,
                          height: 25,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: widget.navigateToSavedScreen,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Image.asset(
                          'assets/images/save.jpg',
                          width: 18,
                          height: 24,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    MessagesScreen(),
                            transitionsBuilder: (context, animation,
                                secondaryAnimation, child) {
                              const begin = Offset(1.0, 0.0);
                              const end = Offset.zero;
                              const curve = Curves.easeInOut;
                              var tween = Tween(begin: begin, end: end)
                                  .chain(CurveTween(curve: curve));
                              return SlideTransition(
                                position: animation.drive(tween),
                                child: child,
                              );
                            },
                            transitionDuration:
                                const Duration(milliseconds: 300),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Image.asset(
                          'assets/images/chat.jpg',
                          width: 27,
                          height: 29,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                              color: const Color.fromARGB(255, 15, 15, 15)),
                        ),
                        child: Center(
                          child: GestureDetector(
                            onTap: _undoLastRejection,
                            child: Image.asset(
                              'assets/images/arrow.jpg',
                              width: 24,
                              height: 24,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.black),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 12),
                              const Icon(Icons.search, color: Colors.black),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                    hintText: 'Shop drobb',
                                    hintStyle: TextStyle(
                                        color: const Color.fromARGB(
                                            255, 15, 15, 15)),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 48,
                        height: 48,
                        child: Center(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => FilterScreen()),
                              );
                            },
                            child: Image.asset(
                              'assets/images/filter.jpg',
                              width: 48,
                              height: 48,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: products.isEmpty
                      ? Center(
                          child: Text(
                            _isLoading
                                ? 'Loading products...'
                                : 'No products available',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        )
                      : Stack(
                          children: List.generate(
                            products.length,
                            (index) {
                              return _buildProductCard(products[index], index);
                            },
                          ).reversed.toList(),
                        ),
                ),
              ],
            ),
          ),
          // Tutorial overlay
          if (_showTutorial)
            Stack(
              children: [
                // Semi-transparent overlay to prevent interaction
                Container(
                  color: Colors.black.withOpacity(0.3),
                ),
                if (_currentTutorialStep == 0)
                  TutorialPopup(
                    message: 'Swipe right to save in your drobb',
                    buttonText: 'Next',
                    onButtonPressed: () {
                      setState(() {
                        _currentTutorialStep = 1;
                      });
                    },
                    alignment: Alignment.topRight,
                  ),
                if (_currentTutorialStep == 1)
                  TutorialPopup(
                    message: 'Swipe left to reject the item',
                    buttonText: 'Next',
                    onButtonPressed: () {
                      setState(() {
                        _currentTutorialStep = 2;
                      });
                    },
                    alignment: Alignment.topLeft,
                  ),
                if (_currentTutorialStep == 2)
                  TutorialPopup(
                    message: 'Swipe up to save the item in the cart',
                    buttonText: 'Continue',
                    onButtonPressed: () {
                      setState(() {
                        _showTutorial = false;
                        _currentTutorialStep = 0;
                      });
                    },
                    alignment: Alignment.bottomLeft,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product, int index) {
    final bool isAnimating =
        _currentIndex == index && _swipeDirection != SwipeDirection.none;

    return Center(
      child: GestureDetector(
        onTap: _showTutorial
            ? null
            : () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        ProductDetailsScreen(
                      product: product,
                      products: products,
                    ),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                      const begin = Offset(1.0, 0.0);
                      const end = Offset.zero;
                      const curve = Curves.easeInOut;
                      var tween = Tween(begin: begin, end: end)
                          .chain(CurveTween(curve: curve));
                      return SlideTransition(
                        position: animation.drive(tween),
                        child: child,
                      );
                    },
                    transitionDuration: const Duration(milliseconds: 300),
                  ),
                );
              },
        onPanEnd: (details) {
          if (_showTutorial) return; // Disable swiping during tutorial
          final velocity = details.velocity.pixelsPerSecond;
          if (velocity.dx > 500) {
            _setupAnimation(SwipeDirection.right, index);
            _animationController!.forward();
          } else if (velocity.dx < -500) {
            _setupAnimation(SwipeDirection.left, index);
            _animationController!.forward();
          } else if (velocity.dy < -500) {
            _setupAnimation(SwipeDirection.up, index);
            _animationController!.forward();
          }
        },
        child: Transform(
          transform: Matrix4.identity()
            ..translate(
              isAnimating ? (_translateX?.value ?? 0.0) : 0.0,
              isAnimating ? (_translateY?.value ?? 0.0) : 0.0,
            )
            ..rotateZ(isAnimating ? (_rotateZ?.value ?? 0.0) : 0.0)
            ..scale(isAnimating ? (_scale?.value ?? 1.0) : 1.0),
          alignment: Alignment.center,
          child: Opacity(
            opacity: isAnimating ? (_opacity?.value ?? 1) : 1,
            child: Container(
              width: 380,
              height: 591,
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(27),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                product['images'][0]!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image_not_supported,
                                      size: 40),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        Colors.black.withOpacity(0.9),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product['price']!,
                                          style: GoogleFonts.montserrat(
                                            color: const Color(0xFFFFFFFF),
                                            fontSize: 19,
                                            fontWeight: FontWeight.w700,
                                            height: 1.5,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          product['title']!,
                                          style: GoogleFonts.montserrat(
                                            color: const Color(0xFFFFFFFF),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            height: 1.5,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          product['brand']!,
                                          style: GoogleFonts.montserrat(
                                            color: const Color(0xFFFFFFFF),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w400,
                                            height: 1.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.bookmark_border,
                              color: Colors.white,
                              size: 27,
                            ),
                            onPressed: _showTutorial
                                ? null
                                : () {
                                    setState(() {
                                      savedProducts.add(product);
                                      ScaffoldMessenger.of(context)
                                        ..removeCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'Saved: ${product['title']}'),
                                            duration: const Duration(
                                                milliseconds: 500),
                                          ),
                                        );
                                      products.removeAt(index);
                                    });
                                  },
                          ),
                          GestureDetector(
                            onTap: _showTutorial
                                ? null
                                : () {
                                    _showShareOptions(context);
                                  },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.share,
                                color: Colors.white,
                                size: 25,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isAnimating && _swipeDirection != SwipeDirection.none)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(27),
                      ),
                      child: Center(
                        child: Icon(
                          _swipeDirection == SwipeDirection.right
                              ? Icons.favorite
                              : _swipeDirection == SwipeDirection.left
                                  ? Icons.close
                                  : Icons.shopping_cart,
                          size: 120,
                          color: _swipeDirection == SwipeDirection.right
                              ? Colors.white
                              : _swipeDirection == SwipeDirection.left
                                  ? Colors.black
                                  : Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }
}

class MeasurementsScreen extends StatefulWidget {
  @override
  _MeasurementsScreenState createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends State<MeasurementsScreen> {
  final _formKey = GlobalKey<FormState>();
  String height = '';
  String weight = '';
  String bust = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Measurements',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Height (cm)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  height = value;
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your height';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  weight = value;
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your weight';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Bust (cm)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  bust = value;
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your bust measurement';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => SwipeableProductScreen()),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Save and Continue',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  final List<Map<String, dynamic>> products; // Pass products list
  const ProductDetailsScreen({
    Key? key,
    required this.product,
    required this.products, // Initialize products
  }) : super(key: key);

  @override
  _ProductDetailsScreenState createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  String? _selectedSize;
  int? _selectedBoxIndex = 0; // To track the selected box
  Map<String, dynamic>? productDetails;
  List<Map<String, dynamic>> similarProducts = [];
  String? productId;

  @override
  void initState() {
    super.initState();
    similarProducts = widget.products.length >= 4
        ? widget.products.sublist(widget.products.length - 4)
        : widget.products;
    print('Product details: ${widget.product}');
    _fetchProductDetails();
  }

  Future<void> _fetchProductDetails() async {
    try {
      final String? token = await UserPreferences.getUserToken();
      final response = await http.get(
        Uri.parse('${dotenv.env['BASE_URL']}/products/${widget.product['id']}'),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          productDetails = jsonDecode(response.body);
          _selectedSize =
              jsonDecode(response.body)?['product']['stockBySize'][0]['size'];
          productId = jsonDecode(response.body)?['product']['id'];
          print(productDetails);
        });
      } else {
        print('Failed to fetch product details: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching product details: $e');
    }
  }

  void _showShareOptions(BuildContext context) {
    bool showSendButton = false;
    String selectedOption = '';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: const EdgeInsets.all(20),
              height: MediaQuery.of(context).size.height * 0.6,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search bar
                  Container(
                    height: 48,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        const Icon(Icons.search, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search',
                              hintStyle: TextStyle(color: Colors.grey[400]),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Contact options - first row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(3, (index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            showSendButton = true;
                            selectedOption = 'Contact ${index + 1}';
                          });
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                shape: BoxShape.circle,
                                border: selectedOption == 'Contact ${index + 1}'
                                    ? Border.all(
                                        color: const Color(0xFF550970),
                                        width: 2)
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  'C${index + 1}',
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('Contact ${index + 1}',
                                style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 16),

                  // Contact options - second row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(3, (index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            showSendButton = true;
                            selectedOption = 'Contact ${index + 4}';
                          });
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                shape: BoxShape.circle,
                                border: selectedOption == 'Contact ${index + 4}'
                                    ? Border.all(
                                        color: const Color(0xFF550970),
                                        width: 2)
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  'C${index + 4}',
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('Contact ${index + 4}',
                                style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Social media options
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSocialOption(
                        'WhatsApp',
                        Icons.chat,
                        () {
                          setState(() {
                            showSendButton = true;
                            selectedOption = 'WhatsApp';
                          });
                        },
                        isSelected: selectedOption == 'WhatsApp',
                      ),
                      _buildSocialOption(
                        'Instagram',
                        Icons.camera_alt,
                        () {
                          setState(() {
                            showSendButton = true;
                            selectedOption = 'Instagram';
                          });
                        },
                        isSelected: selectedOption == 'Instagram',
                      ),
                      _buildSocialOption(
                        'Pinterest',
                        Icons.push_pin,
                        () {
                          setState(() {
                            showSendButton = true;
                            selectedOption = 'Pinterest';
                          });
                        },
                        isSelected: selectedOption == 'Pinterest',
                      ),
                      _buildSocialOption(
                        'Copy Link',
                        Icons.link,
                        () {
                          setState(() {
                            showSendButton = true;
                            selectedOption = 'Copy Link';
                          });
                        },
                        isSelected: selectedOption == 'Copy Link',
                      ),
                    ],
                  ),

                  // Send button
                  if (showSendButton) ...[
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF550970), Color(0xFF8B0DAD)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TextButton(
                        onPressed: () {
                          // Handle send action
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Shared via $selectedOption'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: const Text(
                          'Send',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSocialOption(String title, IconData icon, VoidCallback onTap,
      {bool isSelected = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: const Color(0xFF550970), width: 2)
                  : null,
            ),
            child: Icon(
              icon,
              color: isSelected ? const Color(0xFF550970) : Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(
            'assets/images/parrow.png',
            width: 24,
            height: 24,
            fit: BoxFit.contain,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          height: 30,
          child: Image.asset(
            'assets/images/product.png',
            fit: BoxFit.contain,
          ),
        ),
        centerTitle: false,
        actions: [
          Container(
            width: 40,
            child: IconButton(
              icon: Image.asset(
                'assets/images/save.jpg',
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
              padding: EdgeInsets.zero,
              constraints: BoxConstraints.tightFor(width: 40),
              onPressed: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        SavedProductsScreen(title: 'Your Drobb'),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                      const begin = Offset(1.0, 0.0);
                      const end = Offset.zero;
                      const curve = Curves.easeInOut;
                      var tween = Tween(begin: begin, end: end)
                          .chain(CurveTween(curve: curve));
                      return SlideTransition(
                        position: animation.drive(tween),
                        child: child,
                      );
                    },
                    transitionDuration: const Duration(milliseconds: 300),
                  ),
                );
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.share, color: Colors.black),
            onPressed: () {
              _showShareOptions(context);
            },
          ),
          Container(
            width: 40,
            child: IconButton(
              icon: Image.asset(
                'assets/images/pchat.png',
                width: 26,
                height: 26,
                fit: BoxFit.contain,
              ),
              padding: EdgeInsets.zero,
              constraints: BoxConstraints.tightFor(width: 40),
              onPressed: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        MessagesScreen(),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                      const begin = Offset(1.0, 0.0);
                      const end = Offset.zero;
                      const curve = Curves.easeInOut;
                      var tween = Tween(begin: begin, end: end)
                          .chain(CurveTween(curve: curve));
                      return SlideTransition(
                        position: animation.drive(tween),
                        child: child,
                      );
                    },
                    transitionDuration: const Duration(milliseconds: 300),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Scrollable content with bottom padding to ensure content isn't hidden behind buttons
          SingleChildScrollView(
            padding: EdgeInsets.only(
                bottom: 80), // Add padding to account for fixed buttons
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {},
                  child: ClipRRect(
                    borderRadius: BorderRadius.zero,
                    child: Image.network(
                      widget.product['images'][0]!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported, size: 40),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product['title'],
                        style: GoogleFonts.montserrat(
                          fontSize: 20, // Adjustable font size for dress name
                          fontWeight: FontWeight.w600, // Adjustable font weight
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        widget.product['brand'],
                        style: GoogleFonts.montserrat(
                          fontSize: 16, // Adjustable font size for brand
                          fontWeight: FontWeight.w500, // Adjustable font weight
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 4), // Space between brand and price
                      Text(
                        widget.product['price'],
                        style: GoogleFonts.montserrat(
                          fontSize: 16, // Matching the title's font size
                          fontWeight: FontWeight
                              .w600, // Matching the title's font weight
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(
                          height: 2), // Space between price and constant text
                      Text(
                        '(MRP Inclusive of All Taxes)',
                        style: GoogleFonts.montserrat(
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.normal,
                          color: Color(0xFF464646),
                          height: 1, // Normal line height
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                // Updated: Four clickable boxes aligned to the left with spacing
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: (productDetails?['relatedProducts'] ?? [])
                        .map<Widget>((product) {
                      final colorHex = product['color'][0];
                      final colorName = product['color'][1];
                      final index =
                          productDetails?['relatedProducts'].indexOf(product);

                      return Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedBoxIndex = index;
                              });
                              final selectedProduct =
                                  productDetails?['relatedProducts'][index];
                              final finalSelectedProduct = {
                                'id': selectedProduct['id'],
                                'images': selectedProduct['images'],
                                'title': selectedProduct['name'],
                                'brand': selectedProduct['supplier']
                                    ['businessName'],
                                'price': selectedProduct['price'],
                                'description': selectedProduct['description'],
                                'rating': "5",
                              };
                              if (selectedProduct != null) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductDetailsScreen(
                                      product: finalSelectedProduct,
                                      products: widget
                                          .products, // Pass the products list
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              width: 48,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Color(int.parse(
                                    colorHex.replaceFirst('#', '0xFF'))),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: () {
                                    if (product['id'] == productId
                                    ) {
                                      print(product['id']);
                                      print(productId);
                                      return Color(0xFF550970);
                                    } else {
                                      return Colors.transparent;
                                    }
                                  }(),
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  colorName,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.end,
                                ),
                              ),
                            ),
                          ),
                          if (index <
                              productDetails?['relatedProducts'].length - 1)
                            const SizedBox(width: 8), // Spacing between boxes
                        ],
                      );
                    }).toList(),
                  ),
                ),
                SizedBox(height: 13),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Size:',
                        style: GoogleFonts.montserrat(
                          fontSize:
                              14, // Adjustable font size for "Select Size"
                          fontWeight: FontWeight.w600, // Adjustable font weight
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 6),
                      Row(
                        children:
                            (productDetails?['product']['stockBySize'] ?? [])
                                .where((stock) =>
                                    stock != null && stock['stockQuantity'] > 0)
                                .map<Widget>(
                                    (stock) => _buildSizeOption(stock['size']))
                                .toList(),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delivery',
                        style: GoogleFonts.montserrat(
                          fontSize: 14, // Adjustable font size for "Delivery"
                          fontWeight: FontWeight.w600, // Adjustable font weight
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        width: 359,
                        height: 48,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Enter PIN Code',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26.65),
                              borderSide: BorderSide(
                                color: Color(0xFF550970),
                                width: 1,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26.65),
                              borderSide: BorderSide(
                                color: Color(0xFF550970),
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26.65),
                              borderSide: BorderSide(
                                color: Color(0xFF550970),
                                width: 1,
                              ),
                            ),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: TextButton(
                                onPressed: () {},
                                child: Text(
                                  'Change',
                                  style: GoogleFonts.montserrat(
                                    color: Color(0xFF550970),
                                    fontSize: 13.305,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Free delivery by tomorrow, 11AM – 9PM',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildFeatureItem(
                              'assets/images/genuine.jpg',
                              'Genuine products',
                              width: 49,
                              height: 36,
                            ),
                            _buildFeatureItem(
                              'assets/images/contactless.jpg',
                              'Contactless delivery',
                              width: 43.385,
                              height: 36.463,
                            ),
                            _buildFeatureItem(
                              'assets/images/secure.jpg',
                              'Secure payment',
                              width: 43.254,
                              height: 37.28,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ExpansionTile(
                    title: Text(
                      'Product Details',
                      style: GoogleFonts.montserrat(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    children: [
                      ListTile(
                        title: Text(
                          widget.product['description'],
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Similar Products section
                SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Similar Products',
                        style: GoogleFonts.montserrat(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 16),
                      // Grid layout for similar products (2 columns)
                      GridView.builder(
                        physics: NeverScrollableScrollPhysics(),
                        // Disable scrolling within grid
                        shrinkWrap: true,
                        // Take only needed space
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          // 2 items per row
                          childAspectRatio: 0.65,
                          // Adjust for desired item height
                          crossAxisSpacing: 16,
                          // Horizontal spacing between items
                          mainAxisSpacing: 16, // Vertical spacing between items
                        ),
                        itemCount: similarProducts.length,
                        // Use the length of similarProducts
                        itemBuilder: (context, index) {
                          final product = similarProducts[
                              index]; // Access each product in the array

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Product Image
                              Container(
                                width: double.infinity,
                                height: 230,
                                decoration: BoxDecoration(
                                  color: Color(0xFFD9D9D9), // Placeholder color
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: product['images'] != null
                                    ? Image.network(
                                        product['images'][0],
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          color: Colors.grey[300],
                                          child: Icon(Icons.image_not_supported,
                                              size: 40),
                                        ),
                                      )
                                    : null,
                              ),
                              SizedBox(height: 8),
                              // Brand name
                              Text(
                                product['brand'] ?? '',
                                style: GoogleFonts.montserrat(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 4),
                              // Product name
                              Text(
                                product['title'] ?? '',
                                style: GoogleFonts.montserrat(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 4),
                              // Price row with save button
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Price information
                                  Row(
                                    children: [
                                      Text(
                                        product['price'] ?? '',
                                        style: GoogleFonts.montserrat(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      if (product['originalPrice'] != null)
                                        Text(
                                          product['originalPrice']!,
                                          style: GoogleFonts.montserrat(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w400,
                                            color: Colors.grey,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                    ],
                                  ),
                                  // Save button
                                  IconButton(
                                    icon: Icon(
                                      Icons.bookmark_border,
                                      size: 20,
                                      color: Colors.black,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: BoxConstraints(),
                                    onPressed: () {
                                      // Handle save functionality
                                    },
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Fixed buttons at the bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 56, // Increased height
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: const Color(0xFF550970), width: 1),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: TextButton(
                          onPressed: () {
                            // Add to bag functionality
                            addToCart(context, productId!, _selectedSize!);
                          },
                          child: Text(
                            'Add to Bag',
                            style: GoogleFonts.montserrat(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF550970),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        height: 56, // Increased height
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF080930), Color(0xFF550970)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: TextButton(
                          onPressed: () {
                            // Buy now functionality
                          },
                          child: Text(
                            'Buy Now',
                            style: GoogleFonts.montserrat(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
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
        ],
      ),
    );
  }

  Widget _buildSizeOption(String size) {
    bool isSelected = _selectedSize == size;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSize = size;
        });
      },
      child: Container(
        margin: EdgeInsets.only(right: 8),
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black),
        ),
        child: Text(
          size,
          style: GoogleFonts.montserrat(
            fontSize: 14,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String imagePath, String label,
      {required double width, required double height}) {
    return Column(
      children: [
        Image.asset(
          imagePath,
          width: width,
          height: height,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 12,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
