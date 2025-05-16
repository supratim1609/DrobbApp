import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cartScreen.dart';
import 'messagesScreen.dart';

enum SwipeDirection { none, left, right, up }

class SwipeableProductScreen extends StatefulWidget {
  @override
  _SwipeableProductScreenState createState() => _SwipeableProductScreenState();
}

class _SwipeableProductScreenState extends State<SwipeableProductScreen> {
  int _currentIndex = 0;

  late List<Widget> _screens;

  final PageController _pageController = PageController();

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
  }

  @override
  void dispose() {
    _pageController.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      body: PageView(
        controller: _pageController,
        children: _screens,
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
        },
        physics: const NeverScrollableScrollPhysics(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Color(0xFF000000),
        currentIndex: _currentIndex,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() => _currentIndex = index);
          _pageController.jumpToPage(index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
        selectedLabelStyle: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        unselectedLabelStyle:
            GoogleFonts.montserrat(fontWeight: FontWeight.bold),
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
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFFFFF),
        elevation: 0,
        title: Text(
          'All Saved',
          style: GoogleFonts.montserrat(
              color: Colors.black, fontWeight: FontWeight.bold),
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
                color: Color(0xFFC6AC8F),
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
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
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
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'For You',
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
              'Trending this week',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Browse Wishlists',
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

class BrandsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.8,
          ),
          itemCount: 6,
          itemBuilder: (context, index) {
            final List<String> brandImages = [
              'assets/images/12.jpg',
              'assets/images/13.jpg',
              'assets/images/14.jpg',
              'assets/images/15.jpg',
              'assets/images/16.jpg',
              'assets/images/17.jpg',
            ];

            final String title = index % 2 == 0 ? 'SnapBack' : 'Binaf';

            return ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    brandImages[index],
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported, size: 40),
                    ),
                  ),
                  Container(
                    alignment: Alignment.bottomLeft,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                    child: Text(
                      title,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          },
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
          SnackBar(content: Text('User data not found')),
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
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFFFFF),
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Profile',
          style: GoogleFonts.montserrat(
              color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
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
                          color: Color(0xFFFAF1E6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name.isNotEmpty ? name : "Name not available",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              email.isNotEmpty ? email : "Email not available",
                              style: TextStyle(color: Colors.grey),
                            ),
                            SizedBox(height: 4),
                            Text(
                              phone.isNotEmpty
                                  ? phone
                                  : "No phone number provided",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildProfileOption(Icons.local_shipping, 'Past Orders'),
                      _buildProfileOption(Icons.group, 'Share With a Friend'),
                      _buildProfileOption(Icons.report, 'Report an Error'),
                      _buildProfileOption(Icons.phone, 'Talk to a Founder'),
                      const SizedBox(height: 16),
                      _buildProfileOption(
                          Icons.straighten, 'Edit your Measurements'),
                      _buildProfileOption(Icons.block, 'Brand Blacklist'),
                      _buildProfileOption(Icons.rate_review, 'Drop a Rating'),
                      _buildProfileOption(Icons.share, 'Follow our Socials'),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text(
                            'Delete Account',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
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

  Widget _buildProfileOption(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(icon, color: Colors.black),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {},
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        tileColor: Color(0xFFFAF1E6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final VoidCallback navigateToSavedScreen;

  HomeScreen({required this.navigateToSavedScreen});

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
        SnackBar(content: Text('No rejected items to undo')),
      );
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add Filters',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              _buildDropdownFilter('Brands'),
              _buildDropdownFilter('Colors / Patterns'),
              _buildDropdownFilter('Product Type'),
              SizedBox(height: 16),
              Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Apply Filters',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ButtonStyle(
                    minimumSize:
                        MaterialStateProperty.all(Size(double.infinity, 50)),
                    backgroundColor: MaterialStateProperty.all(Colors.black),
                    foregroundColor: MaterialStateProperty.all(Colors.white),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Center(
                child: ElevatedButton(
                  onPressed: () {},
                  child: Text(
                    'Clear Filters',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  style: ButtonStyle(
                    minimumSize:
                        MaterialStateProperty.all(Size(double.infinity, 50)),
                    backgroundColor:
                        MaterialStateProperty.all(Colors.transparent),
                    foregroundColor: MaterialStateProperty.all(Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFFFFF),
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.jpg',
              height: 30,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.bookmark_border, color: Colors.black),
            onPressed: widget.navigateToSavedScreen,
          ),
          IconButton(
            icon: Icon(Icons.chat_bubble_outline, color: Colors.black),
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
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: _undoLastRejection,
                ),
                Expanded(
                  child: Container(
                    height: 45,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.black),
                    ),
                    child: TextField(
                      cursorColor: Colors.black,
                      decoration: InputDecoration(
                        hintText: 'Shop drobb',
                        hintStyle: GoogleFonts.montserrat(
                          color: Color(0xFF000000),
                        ),
                        prefixIcon: Icon(Icons.search, color: Colors.black),
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      ),
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: PopupMenuButton<String>(
                    icon: Icon(Icons.tune, color: Colors.black),
                    offset: Offset(0, 40),
                    onSelected: (value) {
                      _showFilterDialog();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'Sale',
                        child: Text('Sale'),
                      ),
                      PopupMenuItem(
                        value: 'Brand',
                        child: Text('Brand'),
                      ),
                      PopupMenuItem(
                        value: 'Product',
                        child: Text('Product'),
                      ),
                      PopupMenuItem(
                        value: 'Color',
                        child: Text('Color'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? Center(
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
                    offset: Offset(0, 2),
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
                            icon: Icon(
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
                          IconButton(
                            icon: Icon(
                              Icons.share,
                              color: Colors.white,
                              size: 24,
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context)
                                ..removeCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Share tapped for: ${product['title']}'),
                                    duration: const Duration(milliseconds: 500),
                                  ),
                                );
                            },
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

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoundedChip(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Chip(
        label: Text(label),
        backgroundColor: Colors.grey[200],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  Widget _buildFilterIcon() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: GestureDetector(
        onTap: _showFilterDialog,
        child: Container(
          padding: EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(Icons.filter_list, color: Colors.black),
        ),
      ),
    );
  }

  Widget _buildDropdownFilter(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        value: null,
        hint: Text(label),
        items: ['Option 1', 'Option 2', 'Option 3']
            .map((option) =>
                DropdownMenuItem(value: option, child: Text(option)))
            .toList(),
        onChanged: (value) {},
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
      backgroundColor: Color(0xFFFFFFFF),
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
                decoration: InputDecoration(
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
                decoration: InputDecoration(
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
                decoration: InputDecoration(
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
  String? _selectedSize = 'S'; // Default selected size

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFFFFF),
        elevation: 0,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.jpg',
              height: 30,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.bookmark_border, color: Colors.black),
            onPressed: () {
              // Navigate to saved screen
            },
          ),
          IconButton(
            icon: Icon(Icons.chat_bubble_outline, color: Colors.black),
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
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            GestureDetector(
              onTap: () {
                // Handle tap to elevate the card
              },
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

            // Product Title and Brand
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

            // Buttons: Add to Bag and Buy Now
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Add to Bag Button
                  Expanded(
                    child: Container(
                      height: 50, // height: 50px
                      child: OutlinedButton(
                        onPressed: () {
                          // Add to Bag logic
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                              color: Color(0xFF550970),
                              width: 1), // border: 1px solid #550970
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                30), // border-radius: 30px
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 34.404,
                            vertical: 12.587,
                          ), // padding: 12.587px 34.404px
                        ),
                        child: Text(
                          'Add to Bag',
                          style: GoogleFonts.montserrat(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16),

                  // Buy Now Button
                  Container(
                    width: 180, // width: 180px
                    height: 55, // height: 55px
                    child: ElevatedButton(
                      onPressed: () {
                        // Buy Now logic
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(
                          horizontal: 34.404,
                          vertical: 12.587,
                        ), // padding: 12.587px 34.404px
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(30), // border-radius: 30px
                        ),
                        elevation: 0,
                      ).copyWith(
                        foregroundColor:
                            MaterialStateProperty.all(Colors.white),
                        backgroundColor: MaterialStateProperty.all(
                            Colors.transparent), // We'll use a gradient
                        overlayColor: MaterialStateProperty.all(
                            Colors.white.withOpacity(0.2)),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFF550970),
                              Color(0xFF080930),
                            ], // background: linear-gradient(90deg, #550970 0%, #080930 100%)
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius:
                              BorderRadius.circular(30), // border-radius: 30px
                        ),
                        child: Center(
                          child: Text(
                            'Buy Now',
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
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
            SizedBox(height: 16),

            // Size Selection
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

            // Delivery Information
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
                    width: 359, // width: 359px
                    height: 48, // height: 48px
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Enter PIN Code',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                              26.65), // border-radius: 26.65px
                          borderSide: BorderSide(
                            color: Color(0xFF550970),
                            width: 1,
                          ), // border: 1px solid #550970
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
                            onPressed: () {
                              // Change delivery location
                            },
                            child: Text(
                              'Change',
                              style: GoogleFonts.montserrat(
                                color: Color(0xFF550970), // color: #550970
                                fontSize: 13.305, // font-size: 13.305px
                                fontWeight: FontWeight.w500, // font-weight: 500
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
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildDeliveryIcon(
                          Icons.currency_rupee, 'Genuine products'),
                      _buildDeliveryIcon(Icons.qr_code, 'Contactless delivery'),
                      _buildDeliveryIcon(
                          Icons.arrow_back_ios, 'Secure payment'),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Product Details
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

  // Helper method to build size options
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

  // Helper method to build delivery icons
  Widget _buildDeliveryIcon(IconData icon, String label) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.black, // Changed to black for outline effect
          size: 32,
        ),
        SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
