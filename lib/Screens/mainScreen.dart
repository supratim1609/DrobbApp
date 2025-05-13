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
      backgroundColor: Color(0xFFFFFFF1), // Updated background color
      body: PageView(
        controller: _pageController,
        children: _screens,
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
        },
        physics: const NeverScrollableScrollPhysics(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor:
            Color(0xFFC6AC8F), // Set background color for the navigation bar
        currentIndex: _currentIndex,
        selectedItemColor: Color(0xFF947268), // Updated selected icon color
        unselectedItemColor: Color(0xFF947268), // Updated unselected icon color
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

  String _selectedFilter = 'All'; // Default filter option
  final List<String> _filterOptions = ['All', 'Brand', 'Price', 'Product'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFF1), // Changed from white to FFFAE3
      appBar: AppBar(
        backgroundColor: Color(0xFFFFFFF1),
        elevation: 0,
        title: const Text(
          'All Saved',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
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
              style: const TextStyle(color: Colors.black),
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
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                );
              }).toList(),
              hint: Text('Filters'),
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
        backgroundColor: Color(0xFFFFFFF1),
        appBar: AppBar(
          backgroundColor: Color(0xFFFFFFF1),
          elevation: 0,
          bottom: const TabBar(
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.black,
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
                  const Text(
                    'Trending this week',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Browse Wishlists',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                      childAspectRatio: 0.8,
                    ),
                    itemCount: wishlists.length,
                    itemBuilder: (context, index) {
                      final wishlist = wishlists[index];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              wishlist['image']!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey[300],
                                child: const Icon(Icons.image_not_supported,
                                    size: 40),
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
                                wishlist['title']!,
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
                  childAspectRatio: 0.6,
                ),
                itemCount: 6, // Show 6 brand images
                itemBuilder: (context, index) {
                  // Use a list of brand images
                  final List<String> brandImages = [
                    'assets/images/12.jpg',
                    'assets/images/13.jpg',
                    'assets/images/14.jpg',
                    'assets/images/15.jpg',
                    'assets/images/16.jpg',
                    'assets/images/17.jpg',
                  ];

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      brandImages[index],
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
      backgroundColor: Color(0xFFFFFFF1), // Changed from white to FFFAE3
      appBar: AppBar(
        backgroundColor: Color(0xFFFFFFF1),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Profile',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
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
        tileColor: Color(0xFFFAF1E6), // Changed from Colors.grey[100]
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
      'price': '₹3600'
    },
    {
      'image': 'assets/images/2.jpg',
      'title': 'Summer Linen Dress',
      'brand': 'Ardene',
      'price': '₹4200'
    },
    {
      'image': 'assets/images/3.jpg',
      'title': 'Casual Maxi Dress',
      'brand': 'H&M',
      'price': '₹5200'
    },
    {
      'image': 'assets/images/4.jpg',
      'title': 'Minimalism Cotton Cami Dress',
      'brand': 'Zara',
      'price': '₹3000'
    },
    {
      'image': 'assets/images/5.jpg',
      'title': 'Minimalism Cotton Cami Dress',
      'brand': "Levi's",
      'price': '₹2000'
    },
    {
      'image': 'assets/images/6.jpg',
      'title': 'Minimalism Cotton Cami Dress',
      'brand': 'U.S. Polo',
      'price': '₹4000'
    },
    {
      'image': 'assets/images/7.jpg',
      'title': 'Minimalism Cotton Cami Dress',
      'brand': 'Nike',
      'price': '₹1500'
    },
    {
      'image': 'assets/images/8.jpg',
      'title': 'Minimalism Cotton Cami Dress',
      'brand': 'Benetton',
      'price': '₹2600'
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
      duration:
          const Duration(milliseconds: 1000), // Reduced from 1200ms to 300ms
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
          _currentIndex = 0;
          _swipeDirection = SwipeDirection.none;
          _animationController!.reset();
        });
      }
    });
  }

  void _setupAnimation(SwipeDirection direction) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    _swipeDirection = direction;

    switch (direction) {
      case SwipeDirection.left:
        _translateX =
            Tween<double>(begin: 0, end: -screenWidth).animate(CurvedAnimation(
          parent: _animationController!,
          curve: Curves.easeOutQuart, // Smoother curve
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
                  child: Text('Apply Filters'),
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
                  child: Text('Clear Filters'),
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
      backgroundColor: Color(0xFFFFFFF1),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.undo, color: Color(0xFF800000)),
                    onPressed: _undoLastRejection,
                  ),
                  Expanded(
                    child: Container(
                      child: TextField(
                        cursorColor: Colors
                            .black, // Add this line to set the cursor color to black
                        decoration: InputDecoration(
                          hintText: 'Looking for something specific?',
                          hintStyle: TextStyle(color: Color(0xFF000000)),
                          prefixIcon:
                              Icon(Icons.search, color: Color(0xFF8000000)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Color(0xFFC6AC8F),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 10.0),
                    child: Text(
                      'drobb',
                      style: GoogleFonts.playfairDisplay(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFF800000),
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
                          if (index == _currentIndex) {
                            return GestureDetector(
                              onPanEnd: (details) {
                                final velocity =
                                    details.velocity.pixelsPerSecond;
                                if (velocity.dx > 500) {
                                  _setupAnimation(SwipeDirection.right);
                                  _animationController!.forward();
                                } else if (velocity.dx < -500) {
                                  _setupAnimation(SwipeDirection.left);
                                  _animationController!.forward();
                                } else if (velocity.dy < -500) {
                                  _setupAnimation(SwipeDirection.up);
                                  _animationController!.forward();
                                }
                              },
                              child: _buildAnimatedCard(products[index]),
                            );
                          }
                          return _buildProductCard(products[index]);
                        },
                      ).reversed.toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedCard(Map<String, String> product) {
    return Transform(
      transform: Matrix4.identity()
        ..translate(_translateX?.value ?? 0, _translateY?.value ?? 0)
        ..rotateZ(_rotateZ?.value ?? 0)
        ..scale(_scale?.value ?? 1),
      alignment: Alignment.center,
      child: Opacity(
        opacity: _opacity?.value ?? 1,
        child: Stack(
          children: [
            // Product card
            _buildProductCard(product),

            // Swipe feedback overlay
            if (_swipeDirection != SwipeDirection.none)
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
    );
  }

  Widget _buildProductCard(Map<String, String> product) {
    return Center(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85, // 85% of screen width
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
                  child: const Icon(Icons.image_not_supported, size: 40),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                      Text(
                        product['brand']!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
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
                ),
              ),
            ],
          ),
        ),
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
    super.dispose();
  }
}

class CartScreen extends StatelessWidget {
  final List<Map<String, dynamic>> cartItems = [
    {
      'image': 'assets/images/27.jpg',
      'title': 'Core Contour Bodysuit Blush',
      'brand': 'Hello Molly',
      'price': 3500,
      'arrival': 'Estimated arrival Jan 27 - Jan 31'
    },
    {
      'image': 'assets/images/26.jpg',
      'title': 'Malvina Linen Dress',
      'brand': 'Reformation',
      'price': 2440,
      'arrival': 'Estimated arrival Jan 27 - Feb 03'
    },
    {
      'image': 'assets/images/25.jpg',
      'title': 'Corset top',
      'brand': 'Bershka',
      'price': 3600,
      'arrival': 'Estimated arrival Jan 27 - Jan 31'
    },
  ];

  @override
  Widget build(BuildContext context) {
    double subtotal = cartItems.fold(0, (sum, item) => sum + item['price']);

    return Scaffold(
      backgroundColor: Color(0xFFFFFFF1), // Changed from white to FFFAE3
      appBar: AppBar(
        backgroundColor: Color(0xFFFAF1E6),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'My Cart',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('FAQs', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subtotal:', style: TextStyle(fontSize: 16)),
                Text(
                  '\₹${subtotal.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    color: Color(0xFFFAF1E6), // Add card color
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              item['image'],
                              width: 80,
                              height: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.image_not_supported),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['title'],
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item['brand'],
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                const SizedBox(height: 8),
                                DropdownButton<String>(
                                  hint: const Text('Size:'),
                                  items: ['XS', 'S', 'M', 'L', 'XL']
                                      .map((size) => DropdownMenuItem(
                                            value: size,
                                            child: Text(size),
                                          ))
                                      .toList(),
                                  onChanged: (value) {},
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove),
                                      onPressed: () {},
                                    ),
                                    const Text(
                                      '1',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add),
                                      onPressed: () {},
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {},
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.local_shipping_outlined,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      item['arrival'],
                                      style: const TextStyle(
                                          color: Colors.grey, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '\₹${item['price']}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Color(0xFFFAF1E6),
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                'Find the best deal',
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
      backgroundColor: Color(0xFFFFFFF1), // Changed from white to FFFAE3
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
