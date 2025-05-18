import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cartScreen.dart';
import 'messagesScreen.dart';

class BrandDetailScreen extends StatelessWidget {
  final String brandName;

  const BrandDetailScreen({Key? key, required this.brandName})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Sample product images for the brand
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
        preferredSize:
            const Size(393, 116), // Set exact dimensions as requested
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
          centerTitle: false, // Align title to the left
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Grid of products - 3 in a row
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio:
                      115 / 200, // Width/Height ratio as per your requirements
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

enum SwipeDirection { none, left, right, up }

class SwipeableProductScreen extends StatefulWidget {
  @override
  _SwipeableProductScreenState createState() => _SwipeableProductScreenState();
}

class _SwipeableProductScreenState extends State<SwipeableProductScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late List<Widget> _screens;
  final PageController _pageController = PageController();

  late AnimationController _animationController;
  late Animation<double> _indicatorPosition;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(navigateToSavedScreen: _navigateToSavedScreen),
      ForYouScreen(),
      BrandsScreen(),
      CartScreen(),
      ProfileScreen(userEmail: ''),
    ];

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _indicatorPosition = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(
          parent: _animationController, curve: Curves.fastOutSlowIn),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _navigateToSavedScreen() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SavedProductsScreen(),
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
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    _updateIndicatorPosition(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: PageView(
        controller: _pageController,
        children: _screens,
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
          _updateIndicatorPosition(index);
        },
        physics: const PageScrollPhysics(),
      ),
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
  @override
  _SavedProductsScreenState createState() => _SavedProductsScreenState();
}

class _SavedProductsScreenState extends State<SavedProductsScreen> {
  final List<String> productImages = [
    'assets/images/12.jpg',
    'assets/images/13.jpg',
    'assets/images/14.jpg',
    'assets/images/15.jpg',
    'assets/images/16.jpg',
    'assets/images/17.jpg',
  ];

  String _selectedFilter = 'All';
  final List<String> _filterOptions = ['All', 'Brand', 'Price', 'Product'];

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
          'My Drobb',
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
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
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 8, bottom: 16),
            child: DropdownButton<String>(
              value: _selectedFilter,
              icon: const Icon(Icons.arrow_drop_down),
              elevation: 16,
              style: GoogleFonts.montserrat(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              underline: Container(
                height: 2,
                color: const Color(0xFFC6AC8F),
              ),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedFilter = newValue!;
                });
              },
              items:
                  _filterOptions.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(
                    value,
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                );
              }).toList(),
              hint: Text('Filters',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.6,
              ),
              itemCount: productImages.length,
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    productImages[index],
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
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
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
      'brand': 'Levi\'s',
      'tagline': 'ON THE LOOSE',
      'description': 'Featuring Our Relaxed & Loose Fits'
    },
    {
      'image': 'assets/images/13.jpg',
      'brand': 'Adidas',
      'tagline': 'SUMMER COLLECTION',
      'description': 'New Arrivals for Summer'
    },
    {
      'image': 'assets/images/14.jpg',
      'brand': 'Cider',
      'tagline': 'NEW SEASON',
      'description': 'Discover the Latest Trends'
    },
  ];

  final List<String> brandImages = [
    'assets/images/12.jpg', // Adidas
    'assets/images/13.jpg', // Levi's
    'assets/images/14.jpg', // CIDER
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
            Container(
              height: 200,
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
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            carouselItems[index]['image']!,
                            fit: BoxFit.cover,
                          ),
                          Container(
                            decoration: BoxDecoration(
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
                          Positioned(
                            right: 16,
                            top: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                carouselItems[index]['brand']!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 16,
                            bottom: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  carouselItems[index]['tagline']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  carouselItems[index]['description']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
                      iconPath: 'assets/images/womenlogo.jpg',
                    ),
                    const SizedBox(width: 12),
                    FilterButton(
                      label: 'Men',
                      isSelected: _selectedFilter == 'Men',
                      onTap: () => setState(() => _selectedFilter = 'Men'),
                      iconPath: 'assets/images/menlogo.jpg',
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // First row
                  Row(
                    children: [
                      // Left large image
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
                      // Right column with two small images
                      Expanded(
                        child: Column(
                          children: [
                            // Top small image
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
                                margin: const EdgeInsets.only(bottom: 16),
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
                            // Bottom small image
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

                  // Second row (reversed layout)
                  Row(
                    children: [
                      // Left column with two small images
                      Expanded(
                        child: Column(
                          children: [
                            // Top small image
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
                            // Bottom small image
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
                      // Right large image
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF6A0DAD) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? const Color(0xFF6A0DAD) : Colors.grey,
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

class ProfileScreen extends StatefulWidget {
  final String userEmail;

  const ProfileScreen({super.key, required this.userEmail});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = '';
  String email = '';
  String phone = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      final DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userEmail)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;
        setState(() {
          name = data['name'] ?? '';
          email = data['email'] ?? '';
          phone = data['phone'] ?? '';
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User data not found')),
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching data: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Profile',
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundImage: const NetworkImage(
                                'https://via.placeholder.com/150',
                              ),
                              backgroundColor: Colors.grey[300],
                              onBackgroundImageError: (_, __) => const Icon(
                                Icons.person,
                                size: 40,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name.isNotEmpty
                                        ? name
                                        : "Name not available",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    email.isNotEmpty
                                        ? email
                                        : "Email not available",
                                    style: const TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (context, animation,
                                            secondaryAnimation) =>
                                        EditProfileScreen(
                                      currentEmail: email,
                                      currentPhone: phone,
                                    ),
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
                              child: const Text(
                                'Edit',
                                style: TextStyle(
                                  color: Color(0xFF9C27B0),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF000000),
                          ),
                        ),
                        child: Column(
                          children: [
                            _buildProfileOption('My Orders', Icons.list_alt),
                            _buildProfileOption('Report an issue', Icons.report,
                                onTap: () {
                              Navigator.push(
                                context,
                                PageRouteBuilder(
                                  pageBuilder: (context, animation,
                                          secondaryAnimation) =>
                                      ReportIssueScreen(),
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
                            }),
                            _buildProfileOption('Talk to founder', Icons.phone,
                                onTap: () {
                              Navigator.push(
                                context,
                                PageRouteBuilder(
                                  pageBuilder: (context, animation,
                                          secondaryAnimation) =>
                                      ContactFounderScreen(),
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
                            }),
                            _buildProfileOption(
                                'Drop a Rating', Icons.rate_review),
                          ],
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF000000),
                          ),
                        ),
                        child: Column(
                          children: [
                            _buildProfileOption('FAQs', Icons.help),
                            _buildProfileOption('Terms of use', Icons.info),
                            _buildProfileOption(
                                'Privacy policy', Icons.privacy_tip),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        DeleteAccountConfirmationScreen(),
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
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            minimumSize: Size(340, 55),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(36),
                            ),
                            side: BorderSide(
                              color: Color(0xFF000000),
                              width: 1,
                            ),
                          ),
                          child: const Text(
                            'Delete Account',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildProfileOption(String title, IconData icon,
      {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(
        icon,
        color: Colors.black,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
      ),
      onTap: onTap ?? () {},
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      tileColor: const Color(0xFFF5F5F5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }
}

class ReportIssueScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        title: Text(
          'Report',
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'What type of issue are you facing?',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Enter your issue here...',
                hintStyle: GoogleFonts.montserrat(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Issue reported successfully')),
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9C27B0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Send',
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ContactFounderScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        title: Text(
          'Contact Founder',
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reach out to the founder:',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Email: founder@drobb.com',
              style: GoogleFonts.montserrat(
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Phone: +1 123-456-7890',
              style: GoogleFonts.montserrat(
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DeleteAccountConfirmationScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        title: Text(
          'Delete Account',
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Are you sure you want to delete your account?',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Account deleted successfully')),
                    );
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Colors.black),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 24),
                  ),
                  child: Text(
                    'Delete',
                    style: GoogleFonts.montserrat(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9C27B0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 24),
                  ),
                  child: Text(
                    'Stay here',
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  final String currentEmail;
  final String currentPhone;

  const EditProfileScreen({
    super.key,
    required this.currentEmail,
    required this.currentPhone,
  });

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.currentEmail);
    _phoneController = TextEditingController(text: widget.currentPhone);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        title: Text(
          'Edit Profile',
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Profile',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: 'Email address',
                      labelStyle: GoogleFonts.montserrat(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Email updated successfully')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9C27B0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 16),
                  ),
                  child: Text(
                    'Change',
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: 'Phone no.',
                      labelStyle: GoogleFonts.montserrat(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Phone number updated successfully')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9C27B0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 16),
                  ),
                  child: Text(
                    'Change',
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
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
  List<Map<String, String>> products = [
    {
      'image': 'assets/images/1.jpg',
      'title': 'Minimalism Cotton Cami Dress',
      'brand': 'Commense',
      'price': '₹3600',
      'description':
          'A sleek, minimalist dress made from soft cotton, perfect for casual outings.',
      'rating': '4.5'
    },
    {
      'image': 'assets/images/2.jpg',
      'title': 'Summer Linen Dress',
      'brand': 'Ardene',
      'price': '₹4200',
      'description': 'Light and breezy linen dress, ideal for summer days.',
      'rating': '4.2'
    },
    {
      'image': 'assets/images/3.jpg',
      'title': 'Casual Maxi Dress',
      'brand': 'H&M',
      'price': '₹5200',
      'description':
          'Flowy maxi dress with a relaxed fit, great for everyday wear.',
      'rating': '4.7'
    },
    {
      'image': 'assets/images/4.jpg',
      'title': 'Minimalism Cotton Cami Dress',
      'brand': 'Zara',
      'price': '₹3000',
      'description':
          'Simple yet elegant cotton cami dress, versatile for any occasion.',
      'rating': '4.0'
    },
    {
      'image': 'assets/images/5.jpg',
      'title': 'Minimalism Cotton Cami Dress',
      'brand': "Levi's",
      'price': '₹2000',
      'description':
          'A minimalist dress with a modern twist, crafted by Levi’s.',
      'rating': '4.3'
    },
    {
      'image': 'assets/images/6.jpg',
      'title': 'Minimalism Cotton Cami Dress',
      'brand': 'U.S. Polo',
      'price': '₹4000',
      'description':
          'Classic cotton cami dress with a sporty edge from U.S. Polo.',
      'rating': '4.6'
    },
    {
      'image': 'assets/images/7.jpg',
      'title': 'Minimalism Cotton Cami Dress',
      'brand': 'Nike',
      'price': '₹1500',
      'description':
          'Athleisure-inspired cotton dress, designed for comfort by Nike.',
      'rating': '4.1'
    },
    {
      'image': 'assets/images/8.jpg',
      'title': 'Minimalism Cotton Cami Dress',
      'brand': 'Benetton',
      'price': '₹2600',
      'description':
          'Vibrant and minimalist dress from Benetton, perfect for a pop of color.',
      'rating': '4.4'
    },
  ];

  List<Map<String, String>> savedProducts = [];
  List<Map<String, String>> cartProducts = [];
  List<Map<String, String>> rejectedProducts = [];

  AnimationController? _animationController;
  Animation<double>? _translateX;
  Animation<double>? _translateY;
  Animation<double>? _rotateZ;
  Animation<double>? _scale;
  Animation<double>? _opacity;

  int _currentIndex = 0;
  SwipeDirection _swipeDirection = SwipeDirection.none;

  String _selectedPriceRange = 'Under 10k';
  List<String> selectedCategories = [];
  List<String> selectedBrands = [];
  List<String> selectedColors = [];
  List<String> selectedSizes = [];
  List<String> selectedMaterials = [];

  final List<String> priceRanges = [
    'Under 10k',
    '10k to 20k',
    '20k to 30k',
    '30k to 40k',
    '40k to 50k',
    'Above 50k',
  ];
  final List<String> categories = ['Clothing', 'Accessories'];
  final List<String> brands = [
    'Commense',
    'Ardene',
    'H&M',
    'Zara',
    "Levi's",
    'U.S. Polo',
    'Nike',
    'Benetton'
  ];
  final List<String> colors = ['Red', 'Blue', 'Black', 'White'];
  final List<String> sizes = ['XS', 'S', 'M', 'L', 'XL'];
  final List<String> materials = ['Cotton', 'Linen', 'Polyester'];

  @override
  void initState() {
    super.initState();
    _initializeAnimationController();
  }

  void _initializeAnimationController() {
    _animationController?.dispose();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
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
              ScaffoldMessenger.of(context)
                ..removeCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text('Saved: ${product['title']}'),
                    duration: const Duration(milliseconds: 500),
                  ),
                );
              break;
            case SwipeDirection.left:
              rejectedProducts.add(product);
              ScaffoldMessenger.of(context)
                ..removeCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text('Rejected: ${product['title']}'),
                    duration: const Duration(milliseconds: 500),
                  ),
                );
              break;
            case SwipeDirection.up:
              cartProducts.add(product);
              ScaffoldMessenger.of(context)
                ..removeCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text('Added to cart: ${product['title']}'),
                    duration: const Duration(milliseconds: 500),
                  ),
                );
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
          curve: Curves.easeOutQuart,
        ));
        _translateY =
            Tween<double>(begin: 0, end: -100).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutQuart,
        ));
        _rotateZ = Tween<double>(begin: 0, end: -0.5).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutQuart,
        ));
        break;
      case SwipeDirection.right:
        _translateX =
            Tween<double>(begin: 0, end: screenWidth).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutQuart,
        ));
        _translateY =
            Tween<double>(begin: 0, end: -100).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutQuart,
        ));
        _rotateZ = Tween<double>(begin: 0, end: 0.5).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutQuart,
        ));
        break;
      case SwipeDirection.up:
        _translateX = Tween<double>(begin: 0, end: 0).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutQuart,
        ));
        _translateY =
            Tween<double>(begin: 0, end: -screenHeight).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutQuart,
        ));
        _rotateZ = Tween<double>(begin: 0, end: 0.3).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutQuart,
        ));
        break;
      default:
        break;
    }

    _scale = Tween<double>(begin: 1.0, end: 0.8).animate(CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeOutQuart,
    ));

    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeOutQuart,
    ));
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

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    Text(
                      'Filters',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _buildFilterSection(
                      title: 'Price',
                      children: priceRanges.map((range) {
                        return RadioListTile<String>(
                          value: range,
                          groupValue: _selectedPriceRange,
                          onChanged: (value) {
                            setState(() {
                              _selectedPriceRange = value!;
                            });
                          },
                          title: Text(range),
                        );
                      }).toList(),
                    ),
                    _buildFilterSection(
                      title: 'Category',
                      children: categories.map((category) {
                        return CheckboxListTile(
                          value: selectedCategories.contains(category),
                          onChanged: (value) {
                            setState(() {
                              if (value!) {
                                selectedCategories.add(category);
                              } else {
                                selectedCategories.remove(category);
                              }
                            });
                          },
                          title: Text(category),
                        );
                      }).toList(),
                    ),
                    _buildFilterSection(
                      title: 'Brands',
                      children: brands.map((brand) {
                        return CheckboxListTile(
                          value: selectedBrands.contains(brand),
                          onChanged: (value) {
                            setState(() {
                              if (value!) {
                                selectedBrands.add(brand);
                              } else {
                                selectedBrands.remove(brand);
                              }
                            });
                          },
                          title: Text(brand),
                        );
                      }).toList(),
                    ),
                    _buildFilterSection(
                      title: 'Color',
                      children: colors.map((color) {
                        return CheckboxListTile(
                          value: selectedColors.contains(color),
                          onChanged: (value) {
                            setState(() {
                              if (value!) {
                                selectedColors.add(color);
                              } else {
                                selectedColors.remove(color);
                              }
                            });
                          },
                          title: Text(color),
                        );
                      }).toList(),
                    ),
                    _buildFilterSection(
                      title: 'Size & Fit',
                      children: sizes.map((size) {
                        return CheckboxListTile(
                          value: selectedSizes.contains(size),
                          onChanged: (value) {
                            setState(() {
                              if (value!) {
                                selectedSizes.add(size);
                              } else {
                                selectedSizes.remove(size);
                              }
                            });
                          },
                          title: Text(size),
                        );
                      }).toList(),
                    ),
                    _buildFilterSection(
                      title: 'Material',
                      children: materials.map((material) {
                        return CheckboxListTile(
                          value: selectedMaterials.contains(material),
                          onChanged: (value) {
                            setState(() {
                              if (value!) {
                                selectedMaterials.add(material);
                              } else {
                                selectedMaterials.remove(material);
                              }
                            });
                          },
                          title: Text(material),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _applyFilters();
                        },
                        child: Text(
                          'Apply Filters',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ButtonStyle(
                          minimumSize: MaterialStateProperty.all(
                              const Size(double.infinity, 50)),
                          backgroundColor:
                              MaterialStateProperty.all(Colors.black),
                          foregroundColor:
                              MaterialStateProperty.all(Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedPriceRange = 'Under 10k';
                            selectedCategories.clear();
                            selectedBrands.clear();
                            selectedColors.clear();
                            selectedSizes.clear();
                            selectedMaterials.clear();
                          });
                        },
                        child: Text(
                          'Clear Filters',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        style: ButtonStyle(
                          minimumSize: MaterialStateProperty.all(
                              const Size(double.infinity, 50)),
                          backgroundColor:
                              MaterialStateProperty.all(Colors.transparent),
                          foregroundColor:
                              MaterialStateProperty.all(Colors.black),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _applyFilters() {
    setState(() {
      List<Map<String, String>> filteredProducts = [
        ...products,
        ...savedProducts,
        ...cartProducts,
        ...rejectedProducts
      ];

      if (_selectedPriceRange != 'All') {
        filteredProducts = filteredProducts.where((product) {
          final price = int.parse(product['price']!.replaceAll('₹', ''));
          switch (_selectedPriceRange) {
            case 'Under 10k':
              return price < 10000;
            case '10k to 20k':
              return price >= 10000 && price <= 20000;
            case '20k to 30k':
              return price > 20000 && price <= 30000;
            case '30k to 40k':
              return price > 30000 && price <= 40000;
            case '40k to 50k':
              return price > 40000 && price <= 50000;
            case 'Above 50k':
              return price > 50000;
            default:
              return true;
          }
        }).toList();
      }

      if (selectedBrands.isNotEmpty) {
        filteredProducts = filteredProducts
            .where((product) => selectedBrands.contains(product['brand']))
            .toList();
      }

      products.clear();
      savedProducts.clear();
      cartProducts.clear();
      rejectedProducts.clear();

      products.addAll(filteredProducts);
      _currentIndex = 0;
    });
  }

  Widget _buildFilterSection(
      {required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...children,
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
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
      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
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
                                  color: const Color.fromARGB(255, 15, 15, 15)),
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
                  decoration: BoxDecoration(),
                  child: Center(
                    child: GestureDetector(
                      onTap: _showFilterModal,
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
                ? const Center(
                    child: Text(
                      'No more products',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
          )
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, String> product, int index) {
    final bool isAnimating =
        _currentIndex == index && _swipeDirection != SwipeDirection.none;

    return Center(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  ProductDetailsScreen(product: product),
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
              isAnimating ? (_translateX?.value ?? 0) : 0,
              isAnimating ? (_translateY?.value ?? 0) : 0,
            )
            ..rotateZ(isAnimating ? (_rotateZ?.value ?? 0) : 0)
            ..scale(isAnimating ? (_scale?.value ?? 1) : 1),
          alignment: Alignment.center,
          child: Opacity(
            opacity: isAnimating ? (_opacity?.value ?? 1) : 1,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 5,
                    spreadRadius: 1,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                product['image']!,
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
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          product['title']!,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          product['brand']!,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14,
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
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.bookmark_border,
                              color: Colors.white,
                              size: 24,
                            ),
                            onPressed: () {
                              setState(() {
                                savedProducts.add(product);
                                ScaffoldMessenger.of(context)
                                  ..removeCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content:
                                          Text('Saved: ${product['title']}'),
                                      duration:
                                          const Duration(milliseconds: 500),
                                    ),
                                  );
                                products.removeAt(index);
                              });
                            },
                          ),
                          GestureDetector(
                            onTap: () {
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
                                size: 23,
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
                        borderRadius: BorderRadius.circular(12),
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

  const ProductDetailsScreen({Key? key, required this.product})
      : super(key: key);

  @override
  _ProductDetailsScreenState createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  String? _selectedSize = 'S';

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
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Image.asset(
                  'assets/images/arrow.jpg',
                  width: 24,
                  height: 24,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4.0),
              child: Image.asset(
                'assets/images/phonelogo.jpg',
                height: 30,
              ),
            ),
          ],
        ),
        title: null,
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Image.asset(
              'assets/images/save.jpg',
              width: 16,
              height: 22,
              fit: BoxFit.contain,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.share, color: Colors.black),
            onPressed: () {
              // Share functionality
            },
          ),
          GestureDetector(
            onTap: () {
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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Image.asset(
                'assets/images/chat.jpg',
                width: 25,
                height: 25,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {},
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  widget.product['image']!,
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
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    widget.product['brand'],
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Padding(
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
            SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Size:',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      _buildSizeOption('XS'),
                      _buildSizeOption('S'),
                      _buildSizeOption('M'),
                      _buildSizeOption('L'),
                      _buildSizeOption('XL'),
                    ],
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
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
                      fontSize: 14,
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
                          width: 39.097,
                          height: 44.8,
                        ),
                        _buildFeatureItem(
                          'assets/images/contactless.jpg',
                          'Contactless delivery',
                          width: 43.385,
                          height: 35.463,
                        ),
                        _buildFeatureItem(
                          'assets/images/secure.jpg',
                          'Secure payment',
                          width: 43.254,
                          height: 39.28,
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
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                children: [
                  ListTile(
                    title: Text(
                      'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  ListTile(
                    title: Text(
                      'Pellentesque habitant morbi tristique senectus et netus et malesuada fames ac turpis egestas.',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  ListTile(
                    title: Text(
                      'Vestibulum ante ipsum primis in faucibus orci luctus et ultrices posuere cubilia Curae;',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
