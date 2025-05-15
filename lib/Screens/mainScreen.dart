import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum SwipeDirection { none, left, right, up }

class SwipeableProductScreen extends StatefulWidget {
  @override
  _SwipeableProductScreenState createState() => _SwipeableProductScreenState();
}

class _SwipeableProductScreenState extends State<SwipeableProductScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    HomeScreen(),
    SavedProductsScreen(),
    ExploreScreen(),
    CartScreen(),
    ProfileScreen(userEmail: ''),
  ];

  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFF1),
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
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
        selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        unselectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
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
      backgroundColor: Color(0xFFFFFFF1),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFFFF1),
        elevation: 0,
        title: Text(
          'All Saved',
          style: GoogleFonts.poppins(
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
              style: GoogleFonts.poppins(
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
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                );
              }).toList(),
              hint: Text('Filters',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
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

class ExploreScreen extends StatelessWidget {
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
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Color(0xFFF6F4EE),
        appBar: AppBar(
          backgroundColor: Color(0xFFF6F4EE),
          elevation: 0,
          bottom: TabBar(
            labelColor: Colors.black,
            unselectedLabelColor: Colors.black,
            indicatorColor: Colors.black,
            labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            unselectedLabelStyle:
                GoogleFonts.poppins(fontWeight: FontWeight.bold),
            tabs: [Tab(text: 'For you'), Tab(text: 'Brands')],
          ),
        ),
        body: TabBarView(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trending this week',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Browse Wishlists',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.6,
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
                            child:
                                const Icon(Icons.image_not_supported, size: 40),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            Padding(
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

                  // Use the same titles from wishlists but alternate them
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
                            child:
                                const Icon(Icons.image_not_supported, size: 40),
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
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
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
      backgroundColor: Color(0xFFFFFFF1),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFFFF1),
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Profile',
          style: GoogleFonts.poppins(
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

  // State variables for tap-to-expand feature
  int? _selectedCardIndex;
  late AnimationController _liftController;
  late Animation<double> _liftAnimation;
  late AnimationController _expandController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  int _currentIndex = 0;
  SwipeDirection _swipeDirection = SwipeDirection.none;

  @override
  void initState() {
    super.initState();
    _initializeAnimationController();
    _liftController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _liftAnimation = Tween<double>(begin: 0, end: -20).animate(
      // Increased from -20 to -40 for more noticeable lift
      CurvedAnimation(parent: _liftController, curve: Curves.easeInOut),
    );

    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _expandController, curve: Curves.easeInOut));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _expandController, curve: Curves.easeInOut),
    );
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
          _selectedCardIndex = null;
          _liftController.reset();
          _expandController.reset();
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
        _selectedCardIndex = null;
        _liftController.reset();
        _expandController.reset();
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
                    style: GoogleFonts.poppins(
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
                    style: GoogleFonts.poppins(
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
      backgroundColor: Color(0xFFF6F4EE),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.undo, color: Color.fromARGB(255, 0, 0, 0)),
                    onPressed: _undoLastRejection,
                  ),
                  Expanded(
                    child: Container(
                      child: TextField(
                        cursorColor: Colors.black,
                        decoration: InputDecoration(
                          hintText: 'Looking for something specific?',
                          hintStyle: GoogleFonts.poppins(
                            color: Color(0xFF000000),
                          ),
                          prefixIcon: Icon(Icons.search, color: Colors.black),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Color.fromARGB(255, 255, 255, 255),
                        ),
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 10.0),
                    child: Text(
                      'drobb',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFF000000),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterIcon(),
                    _buildRoundedChip('Sale'),
                    _buildRoundedChip('Brand'),
                    _buildRoundedChip('Product'),
                    _buildRoundedChip('Color'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: products.isEmpty
                  ? Center(
                      child: Text(
                        'No more products',
                        style: TextStyle(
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
    );
  }

  Widget _buildProductCard(Map<String, String> product, int index) {
    final bool isSelected = _selectedCardIndex == index;
    final bool isAnimating =
        _currentIndex == index && _swipeDirection != SwipeDirection.none;

    return Center(
      child: GestureDetector(
        onTap: () {
          setState(() {
            if (_selectedCardIndex == index) {
              _selectedCardIndex = null;
              _liftController.reverse();
              _expandController.reverse();
            } else {
              // Reset any previously selected card
              if (_selectedCardIndex != null) {
                _liftController.reverse();
                _expandController.reverse();
              }
              _selectedCardIndex = index;
              _liftController.forward();
              _expandController.forward();
            }
          });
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
        child: AnimatedBuilder(
          animation: Listenable.merge([_liftController, _expandController]),
          builder: (context, child) {
            return Transform(
              transform: Matrix4.identity()
                ..translate(
                  isAnimating ? (_translateX?.value ?? 0) : 0,
                  isAnimating
                      ? (_translateY?.value ?? 0)
                      : (isSelected ? _liftAnimation.value : 0),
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
                        color: Colors.black.withOpacity(isSelected ? 0.2 : 0.1),
                        blurRadius: isSelected ? 10 : 5,
                        spreadRadius: isSelected ? 2 : 1,
                        offset: Offset(0, isSelected ? 5 : 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Product Image with enhanced elevation effect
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
                                      child: const Icon(
                                          Icons.image_not_supported,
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
                                              product['title']!,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  product['brand']!,
                                                  style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                Text(
                                                  product['price']!,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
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

                          // Product details section that slides up
                          if (isSelected)
                            ClipRect(
                              child: SlideTransition(
                                position: _slideAnimation,
                                child: FadeTransition(
                                  opacity: _fadeAnimation,
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    color: Colors.white,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product['description'] ??
                                              'No description available',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.star,
                                              color: Colors.amber,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              product['rating']!,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                icon:
                                                    Icon(Icons.favorite_border),
                                                label: Text('Save'),
                                                onPressed: () {
                                                  setState(() {
                                                    savedProducts.add(product);
                                                    ScaffoldMessenger.of(
                                                        context)
                                                      ..removeCurrentSnackBar()
                                                      ..showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                              'Saved: ${product['title']}'),
                                                          duration:
                                                              const Duration(
                                                                  milliseconds:
                                                                      500),
                                                        ),
                                                      );
                                                    products.removeAt(index);
                                                    _selectedCardIndex = null;
                                                    _liftController.reset();
                                                    _expandController.reset();
                                                  });
                                                },
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor: Colors.black,
                                                  side: BorderSide(
                                                      color: Colors.black),
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 8),
                                            Expanded(
                                              child: ElevatedButton.icon(
                                                icon: Icon(Icons.shopping_cart),
                                                label: Text('Add to Cart'),
                                                onPressed: () {
                                                  setState(() {
                                                    cartProducts.add(product);
                                                    ScaffoldMessenger.of(
                                                        context)
                                                      ..removeCurrentSnackBar()
                                                      ..showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                              'Added to cart: ${product['title']}'),
                                                          duration:
                                                              const Duration(
                                                                  milliseconds:
                                                                      500),
                                                        ),
                                                      );
                                                    products.removeAt(index);
                                                    _selectedCardIndex = null;
                                                    _liftController.reset();
                                                    _expandController.reset();
                                                  });
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.black,
                                                  foregroundColor: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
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
            );
          },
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
          padding: EdgeInsets.all(8),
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
    _liftController.dispose();
    _expandController.dispose();
    super.dispose();
  }
}

class CartScreen extends StatefulWidget {
  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<Map<String, dynamic>> cartItems = [
    {
      'image': 'assets/images/1.jpg',
      'title': 'Core Contour Bodysuit Blush',
      'brand': 'Hello Molly',
      'price': '₹3500',
      'size': 'M',
      'quantity': 1,
      'estimatedArrival': 'Jan 27 - Jan 31'
    },
    {
      'image': 'assets/images/2.jpg',
      'title': 'Malvina Linen Dress',
      'brand': 'Reformation',
      'price': '₹2440',
      'size': 'S',
      'quantity': 1,
      'estimatedArrival': 'Jan 27 - Feb 03'
    },
    {
      'image': 'assets/images/3.jpg',
      'title': 'Corset top',
      'brand': 'Bershka',
      'price': '₹3600',
      'size': 'M',
      'quantity': 1,
      'estimatedArrival': 'Jan 28 - Feb 02'
    },
  ];

  String get subtotal {
    double total = 0;
    for (var item in cartItems) {
      total += double.parse(item['price'].toString().replaceAll('₹', ''));
    }
    return '₹${total.toInt()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFF1),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFFFF1),
        elevation: 0,
        title: Text(
          'My Cart',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {},
            child: Text(
              'FAQs',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtotal,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16.0),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.6,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return Card(
                  elevation: 0,
                  color: Color(0xFFFAF1E6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            item['image'],
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 120,
                              color: Colors.grey[300],
                              child: Icon(Icons.image_not_supported, size: 30),
                            ),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          item['title'],
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['brand'],
                          style: GoogleFonts.poppins(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          item['price'],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              'Size:',
                              style: TextStyle(fontSize: 11),
                            ),
                            SizedBox(width: 4),
                            InkWell(
                              onTap: () {},
                              child: Row(
                                children: [
                                  Text(
                                    item['size'],
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  Icon(Icons.arrow_drop_down, size: 16),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                InkWell(
                                  onTap: () {
                                    if (item['quantity'] > 1) {
                                      setState(() {
                                        item['quantity']--;
                                      });
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Icon(Icons.remove, size: 12),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Text(
                                    item['quantity'].toString(),
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      item['quantity']++;
                                    });
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Icon(Icons.add, size: 12),
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: () {
                                setState(() {
                                  cartItems.removeAt(index);
                                });
                              },
                              child: Icon(Icons.delete_outline,
                                  color: Colors.red, size: 16),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.local_shipping_outlined,
                                size: 12, color: Colors.grey),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Estimated arrival ${item['estimatedArrival']}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Find the best deal',
                  style: TextStyle(
                    color: Colors.white,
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
      backgroundColor: Color(0xFFFFFFF1),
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

class ProductDetailScreen extends StatelessWidget {
  final Map<String, String> product;

  const ProductDetailScreen({Key? key, required this.product})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: Color(0xFF000000),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            style: GoogleFonts.poppins(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              hintText: 'Looking for something specific...',
              hintStyle: GoogleFonts.poppins(
                color: Color(0xFF000000),
                fontWeight: FontWeight.bold,
              ),
              prefixIcon: Icon(Icons.search, color: Colors.black),
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Text(
              'drobb',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Row(
                children: [
                  _buildFilterChip(context, '', Icons.filter_list),
                  const SizedBox(width: 8),
                  _buildFilterChip(context, 'Sale'),
                  const SizedBox(width: 8),
                  _buildFilterChip(context, 'Brand'),
                  const SizedBox(width: 8),
                  _buildFilterChip(context, 'Product'),
                  const SizedBox(width: 8),
                  _buildFilterChip(context, 'Color'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, String label,
      [IconData? icon]) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 18, color: Colors.black),
          if (icon != null && label.isNotEmpty) SizedBox(width: 4),
          if (label.isNotEmpty)
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }
}
