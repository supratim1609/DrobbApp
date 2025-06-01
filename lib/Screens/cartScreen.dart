import 'dart:convert';

import 'package:drobb/requests.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:ui';
import '../state/UserPreferences.dart';
import 'mainScreen.dart';

class SavedAddressesWidget extends StatefulWidget {
  final Map<String, dynamic>? selectedAddress;
  final Function(Map<String, dynamic>) onAddressSelected;

  const SavedAddressesWidget({
    Key? key,
    required this.selectedAddress,
    required this.onAddressSelected,
  }) : super(key: key);

  @override
  _SavedAddressesWidgetState createState() => _SavedAddressesWidgetState();
}

class _SavedAddressesWidgetState extends State<SavedAddressesWidget> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getSavedAddresses(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error loading addresses'));
        } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final addresses = snapshot.data!;
          return Column(
            children: addresses.map((address) {
              return GestureDetector(
                onTap: () {
                  widget.onAddressSelected(address);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: widget.selectedAddress?['address'] == address['address']
                            ? Colors.blue
                            : Colors.grey,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(address['name'] ?? ''),
                        Text(address['phone'] ?? ''),
                        Text(address['address'] ?? ''),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        } else {
          return Center(child: Text('No saved addresses found'));
        }
      },
    );
  }
}

class CartScreen extends StatefulWidget {
  @override
  _CartScreenState createState() => _CartScreenState();
}



class _CartScreenState extends State<CartScreen> {
  Map<String, dynamic>? selectedAddress;
  List<Map<String, dynamic>> cartItems = [];
  num totalPrice = 0;
  num discount = 0;
  num shippingFee = 0;
  num platformFee = 0;
  num totalCost = 0;
  @override
  void initState() {
    super.initState();
    _fetchCart();
  }

  void _showAddressModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,

      builder: (context) {
        return Stack(
          children: [
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Container(
                color: Colors.black.withOpacity(0.2),
              ),
            ),
            DraggableScrollableSheet(
              initialChildSize: 0.7,
              minChildSize: 0.5,
              maxChildSize: 0.9,
              builder: (_, controller) => Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: EdgeInsets.all(20),
                child: ListView(
                  controller: controller,
                  children: [
                    Text('Delivered to:',
                        style: GoogleFonts.montserrat(
                            color: Color(0xFF550970),
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Color(0xFF550970)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${selectedAddress?['name']?? ''}, ${selectedAddress?['phone']?? ''}',
                              style: GoogleFonts.montserrat(
                                  fontWeight: FontWeight.w600)),
                          Text(
                              '${selectedAddress?['address'] ?? 'No address selected'}',
                              style: GoogleFonts.montserrat(fontSize: 13)),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () {},
                            child: Text('Edit address',
                                style: GoogleFonts.montserrat(
                                    color: Color(0xFF550970),
                                    decoration: TextDecoration.underline)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text('or', style: GoogleFonts.montserrat()),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Select saved location',
                        style: GoogleFonts.montserrat(
                            color: Color(0xFF550970),
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    StatefulBuilder(
                      builder: (context, setModalState) {
                        return SavedAddressesWidget(
                          selectedAddress: selectedAddress,
                          onAddressSelected: (address) {
                            setState(() {
                              selectedAddress = address;
                            });
                            setModalState(() {}); // This is valid here
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => AddAddressScreen()));
                      },
                      child: Text('+ Add new address',
                          style: GoogleFonts.montserrat(
                              color: Color(0xFF550970),
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: 345,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xFF550970),
                            Color(0xFF080930),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          initiateOrder(context, '${selectedAddress?['name']}, ${selectedAddress?['phone']}, ${selectedAddress?['address']}');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          elevation: 0,
                          padding:
                          EdgeInsets.symmetric(horizontal: 41, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                        ),
                        child: Text(
                          'Continue',
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            fontStyle: FontStyle.normal,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSavedAddresses() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getSavedAddresses(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error loading addresses'));
        } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final addresses = snapshot.data!;
          //selectedAddress = selectedAddress ?? addresses.first;
          return Column(
            children: addresses.map((address) {
              return GestureDetector(
                onTap: () {
                  // print("Selected address: ${address['address']}");
                  setState(() {
                    selectedAddress = address;
                    print("Selected address set: $selectedAddress");
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: selectedAddress?['address'] == address['address']
                            ? Colors.blue
                            : Colors.grey,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          address['name'] ?? '',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          address['phone'] ?? '',
                          style: GoogleFonts.montserrat(fontSize: 13),
                        ),
                        Text(
                          address['address'] ?? '',
                          style: GoogleFonts.montserrat(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        } else {
          return Center(child: Text('No saved addresses found'));
        }
      },
    );
  }

  Future<void> _fetchCart() async {

    try {
      final String? token = await UserPreferences.getUserToken();

      final response = await http.get(
        Uri.parse('${dotenv.env['BASE_URL']}/cart'),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> fetchedProducts = responseData['items'];
        // final int totalPages = responseData['pagination']['pages'];

        setState(() {
          cartItems.addAll(fetchedProducts.map((item) {
            return {
              'id': item['productId'],
              'images': item['product']['images'],
              'title': item['product']['name'],
              'brand': item['product']['supplier']['businessName'],
              'price': num.parse(item['product']['price'].toString()),
              'description': item['product']['description'],
              'size': item['size'],
              'quantity': num.parse(item['quantity'].toString()),
              'arrival': "7 days",
              'rating': "5",
            };
          }).toList());
          totalPrice = cartItems.fold(0, (sum, item) => sum + (item['price'] * item['quantity']));
          discount = 0; // Assuming no discount for now
          shippingFee = 0; // Assuming free shipping for now
          platformFee = 0; // Assuming no platform fee for now
          totalCost = totalPrice - discount + shippingFee + platformFee;
        });
      } else {
        print('Failed to fetch cart products: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching cart products: $e');
    } finally {
    }
  }

  void clearCart() {
    setState(() {
      cartItems.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFFFFF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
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
          'Bags(${cartItems.length})',
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: clearCart,
            child: Text(
              'Clear',
              style: GoogleFonts.montserrat(
                color: Colors.black,
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Product image - make it taller
                          Container(
                            width: 150,
                            height: 220,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: NetworkImage(item['images'][0] as String),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['title'] as String,
                                  style: GoogleFonts.montserrat(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  item['brand'] as String,
                                  style: GoogleFonts.montserrat(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  '₹${item['price']}',
                                  style: GoogleFonts.montserrat(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(height: 12),
                                // Add quantity selector here
                                Row(
                                  children: [
                                    Text(
                                      'Quantity:',
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    InkWell(
                                      onTap: () {
                                        setState(() {
                                          if (item['quantity'] > 1) {
                                            item['quantity']--;
                                          }
                                        });
                                      },
                                      borderRadius: BorderRadius.circular(4),
                                      child: Container(
                                        width: 24,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey[300]!),
                                          borderRadius:
                                          BorderRadius.circular(4),
                                        ),
                                        child: Icon(Icons.remove, size: 18),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Container(
                                      width: 24,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Colors.grey[300]!),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${item['quantity']}',
                                          style: GoogleFonts.montserrat(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    InkWell(
                                      onTap: () {
                                        setState(() {
                                          item['quantity']++;
                                        });
                                      },
                                      borderRadius: BorderRadius.circular(4),
                                      child: Container(
                                        width: 24,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey[300]!),
                                          borderRadius:
                                          BorderRadius.circular(4),
                                        ),
                                        child: Icon(Icons.add, size: 18),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12),
                                // Size selection row - Made clickable
                                Row(
                                  children: [
                                    Text(
                                      'Size: ',
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    for (String size in [
                                      'XS',
                                      'S',
                                      'M',
                                      'L',
                                      'XL',
                                      'XXL'
                                    ])
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            cartItems[index]['size'] = size;
                                          });
                                        },
                                        child: Container(
                                          margin: EdgeInsets.only(right: 8),
                                          width: 25,
                                          height: 30,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: size == item['size']
                                                  ? Colors.black
                                                  : Colors.grey[300]!,
                                            ),
                                            color: size == item['size']
                                                ? Colors.black
                                                : Colors.white,
                                            borderRadius:
                                            BorderRadius.circular(5),
                                          ),
                                          child: Center(
                                            child: Text(
                                              size,
                                              style: GoogleFonts.montserrat(
                                                color: size == item['size']
                                                    ? Colors.white
                                                    : Colors.black,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                SizedBox(height: 12),
                                // Delivery and return info - aligned to the left
                                Text(
                                  'Delivery by ${item['arrival']}',
                                  style: GoogleFonts.montserrat(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  '7 days return & size exchange',
                                  style: GoogleFonts.montserrat(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (index < cartItems.length - 1) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Divider(color: Colors.grey[400]),
                      ),
                      SizedBox(height: 8), // Maintain gap consistency
                    ],
                  ],
                );
              },
            ),
            // Updated bottom section - now inside SingleChildScrollView
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Bag Total',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              '₹${totalPrice}',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Discount on MRP',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              '₹${discount}',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Shipping Fee',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              'Free',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Platform Fee',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              'Free',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Divider(color: Colors.grey[400]),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total cost',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              '₹${totalCost}',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Image.asset(
                            'assets/images/genuine.jpg',
                            width: 40,
                            height: 40,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Genuine Products',
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Image.asset(
                            'assets/images/contactless.jpg',
                            width: 40,
                            height: 40,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Contactless Delivery',
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Image.asset(
                            'assets/images/secure.jpg',
                            width: 40,
                            height: 40,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Secure Payment',
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Container(
          width: 345,
          height: 50,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFF550970),
                Color(0xFF080930),
              ],
            ),
            borderRadius: BorderRadius.circular(32),
          ),
          child: ElevatedButton(
            onPressed: () => _showAddressModal(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              elevation: 0,
              padding: EdgeInsets.symmetric(horizontal: 41, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
              ),
            ),
            child: Text(
              'Place Order',
              style: GoogleFonts.montserrat(
                fontSize: 16,
                fontStyle: FontStyle.normal,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CartItemCard extends StatefulWidget {
  final Map<String, dynamic> item;
  final Function(String) onSizeChanged;
  final VoidCallback onRemove;

  const CartItemCard({
    Key? key,
    required this.item,
    required this.onSizeChanged,
    required this.onRemove,
  }) : super(key: key);

  @override
  _CartItemCardState createState() => _CartItemCardState();
}

class _CartItemCardState extends State<CartItemCard> {
  late String selectedSize;
  final List<String> sizes = ['XS', 'S', 'M', 'L', 'XL'];

  @override
  void initState() {
    super.initState();
    selectedSize = widget.item['size'];
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image - Made taller
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      widget.item['image'],
                      width: 110,
                      height: 170,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 110,
                        height: 170,
                        color: Colors.grey[300],
                        child: Icon(Icons.image_not_supported, size: 40),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  // Product Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.item['title'],
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          widget.item['brand'],
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '₹${widget.item['price']}',
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Size:',
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8),
                        // Size selector boxes moved here
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children:
                          sizes.map((size) => _buildSizeBox(size)).toList(),
                        ),
                        SizedBox(height: 12),
                        // Delivery and return info - now aligned to the left
                        Text(
                          'Delivery by ${widget.item['arrival']}',
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '7 days return & exchange',
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Cross button for removal
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            icon: Icon(Icons.close, color: Colors.black),
            onPressed: widget.onRemove,
          ),
        ),
      ],
    );
  }

  Widget _buildSizeBox(String size) {
    final isSelected = selectedSize == size;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedSize = size;
        });
        widget.onSizeChanged(size);
      },
      child: Container(
        width: 35,
        height: 35,
        margin: EdgeInsets.only(right: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(0),
        ),
        child: Text(
          size,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}

class AddAddressScreen extends StatefulWidget {
  @override
  _AddAddressScreenState createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();
  final FocusNode _pinCodeFocusNode = FocusNode();
  final FocusNode _addressFocusNode = FocusNode();
  final FocusNode _localityFocusNode = FocusNode();
  final FocusNode _cityFocusNode = FocusNode();
  final FocusNode _stateFocusNode = FocusNode();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _localityController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  // State for Address Type
  String? _addressType = 'Home'; // Default to "Home"
  bool _isDefaultAddress = false; // Default to unchecked

  @override
  void initState() {
    super.initState();
    _nameFocusNode.addListener(() => setState(() {}));
    _phoneFocusNode.addListener(() => setState(() {}));
    _pinCodeFocusNode.addListener(() => setState(() {}));
    _addressFocusNode.addListener(() => setState(() {}));
    _localityFocusNode.addListener(() => setState(() {}));
    _cityFocusNode.addListener(() => setState(() {}));
    _stateFocusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _phoneFocusNode.dispose();
    _pinCodeFocusNode.dispose();
    _addressFocusNode.dispose();
    _localityFocusNode.dispose();
    _cityFocusNode.dispose();
    _stateFocusNode.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _pinCodeController.dispose();
    _addressController.dispose();
    _localityController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  Future<void> _saveAddress(BuildContext context) async {
    final String name = _nameController.text.trim();
    final String phone = _phoneController.text.trim();
    final String address = '${_addressController.text.trim()}, ${_localityController.text.trim()}, ${_cityController.text.trim()}, ${_stateController.text.trim()}, ${_pinCodeController.text.trim()}';

    if (name.isNotEmpty && phone.isNotEmpty && address.isNotEmpty) {
      await addAddress(context, name, phone, address);
      Navigator.pop(context); // Close the screen after saving
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all required fields')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Select Address',
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contact Details Section
            Text(
              'Contact Details',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                fontStyle: FontStyle.normal,
                fontWeight: FontWeight.w600,
                color: Color(0xFF550970),
                height: 1,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 361,
              height: 130,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Color(0xFFF6F2F8), width: 0.5),
                color: Color(0xFFFCFCFC),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: 309,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _nameFocusNode.hasFocus
                            ? Color(0xFF550970)
                            : Color.fromRGBO(126, 126, 126, 0.80),
                        width: 0.883,
                      ),
                      borderRadius: BorderRadius.circular(44.143),
                    ),
                    child: TextField(
                      focusNode: _nameFocusNode,
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: 'Name',
                        border: InputBorder.none,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: 309,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _phoneFocusNode.hasFocus
                            ? Color(0xFF550970)
                            : Color.fromRGBO(126, 126, 126, 0.80),
                        width: 0.883,
                      ),
                      borderRadius: BorderRadius.circular(44.143),
                    ),
                    child: TextField(
                      focusNode: _phoneFocusNode,
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: '+91 | 9999888822',
                        border: InputBorder.none,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Address Section
            Text(
              'Address',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                fontStyle: FontStyle.normal,
                fontWeight: FontWeight.w600,
                color: Color(0xFF550970),
                height: 1,
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {},
              child: Text(
                'Use my current Location',
                style: GoogleFonts.montserrat(
                  color: Color(0xFF550970),
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 361,
              height: 310,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Color(0xFFF6F2F8), width: 0.5),
                color: Color(0xFFFCFCFC),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: 309,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _pinCodeFocusNode.hasFocus
                            ? Color(0xFF550970)
                            : Color.fromRGBO(126, 126, 126, 0.80),
                        width: 0.883,
                      ),
                      borderRadius: BorderRadius.circular(44.143),
                    ),
                    child: TextField(
                      focusNode: _pinCodeFocusNode,
                      controller: _pinCodeController,
                      decoration: InputDecoration(
                        hintText: 'Pin code*',
                        border: InputBorder.none,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: 309,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _addressFocusNode.hasFocus
                            ? Color(0xFF550970)
                            : Color.fromRGBO(126, 126, 126, 0.80),
                        width: 0.883,
                      ),
                      borderRadius: BorderRadius.circular(44.143),
                    ),
                    child: TextField(
                      focusNode: _addressFocusNode,
                      controller: _addressController,
                      decoration: InputDecoration(
                        hintText: 'Address (Flat No./House No./ Street/ Area*',
                        border: InputBorder.none,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
// Add the new phone number input field
                  Container(
                    width: 309,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _addressFocusNode.hasFocus
                            ? Color(0xFF550970)
                            : Color.fromRGBO(126, 126, 126, 0.80),
                        width: 0.883,
                      ),
                      borderRadius: BorderRadius.circular(44.143),
                    ),
                    child: TextField(
                      focusNode: _phoneFocusNode,
                      controller: _phoneController,
                      decoration: InputDecoration(
                        hintText: 'Phone number',
                        border: InputBorder.none,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: 309,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _localityFocusNode.hasFocus
                            ? Color(0xFF550970)
                            : Color.fromRGBO(126, 126, 126, 0.80),
                        width: 0.883,
                      ),
                      borderRadius: BorderRadius.circular(44.143),
                    ),
                    child: TextField(
                      focusNode: _localityFocusNode,
                      controller: _localityController,
                      decoration: InputDecoration(
                        hintText: 'Locality / town*',
                        border: InputBorder.none,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 150, // Adjusted width to match upper fields
                        height: 40,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _cityFocusNode.hasFocus
                                ? Color(0xFF550970)
                                : Color.fromRGBO(126, 126, 126, 0.80),
                            width: 0.883,
                          ),
                          borderRadius: BorderRadius.circular(44.143),
                        ),
                        child: TextField(
                          focusNode: _cityFocusNode,
                          controller: _cityController,
                          decoration: InputDecoration(
                            hintText: 'City / District*',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(
                          width: 9), // Reduced spacing between fields
                      Container(
                        width: 150, // Adjusted width to match upper fields
                        height: 40,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _stateFocusNode.hasFocus
                                ? Color(0xFF550970)
                                : Color.fromRGBO(126, 126, 126, 0.80),
                            width: 0.883,
                          ),
                          borderRadius: BorderRadius.circular(44.143),
                        ),
                        child: TextField(
                          focusNode: _stateFocusNode,
                          controller: _stateController,
                          decoration: InputDecoration(
                            hintText: 'State*',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Address Type Section
            Text(
              'Address Type',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                fontStyle: FontStyle.normal,
                fontWeight: FontWeight.w600,
                color: Color(0xFF550970),
                height: 1,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 361,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Color(0xFFF6F2F8), width: 0.5),
                color: Color(0xFFFCFCFC),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Radio<String>(
                        value: 'Home',
                        groupValue: _addressType,
                        onChanged: (String? value) {
                          setState(() {
                            _addressType = value;
                          });
                        },
                      ),
                      Text('Home', style: GoogleFonts.montserrat()),
                      const SizedBox(width: 16),
                      Radio<String>(
                        value: 'Office',
                        groupValue: _addressType,
                        onChanged: (String? value) {
                          setState(() {
                            _addressType = value;
                          });
                        },
                      ),
                      Text('Office', style: GoogleFonts.montserrat()),
                    ],
                  ),
                  Row(
                    children: [
                      Checkbox(
                        value: _isDefaultAddress,
                        onChanged: (bool? value) {
                          setState(() {
                            _isDefaultAddress = value ?? false;
                          });
                        },
                      ),
                      Text('Make this as my default address',
                          style: GoogleFonts.montserrat()),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Container(
                    width: 345,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Color(0xFF550970)),
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        padding:
                        EdgeInsets.symmetric(horizontal: 41, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.montserrat(
                          fontSize: 16,
                          fontStyle: FontStyle.normal,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF550970),
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    width: 345,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFF550970),
                          Color(0xFF080930),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        _saveAddress(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        padding:
                        EdgeInsets.symmetric(horizontal: 41, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32),
                        ),
                      ),
                      child: Text(
                        'Save',
                        style: GoogleFonts.montserrat(
                          fontSize: 16,
                          fontStyle: FontStyle.normal,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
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

Future<List<Map<String, dynamic>>> _getSavedAddresses() async {
  final String? addressesJson = await UserPreferences.getUserAddress();
  if (addressesJson != null && addressesJson.isNotEmpty) {
    return List<Map<String, dynamic>>.from(jsonDecode(addressesJson));
  }
  return [];
}




