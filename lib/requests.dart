import 'package:flutter/material.dart';
import 'package:drobb/state/UserPreferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:razorpay_flutter/razorpay_flutter.dart';
Future<void> addToCart(BuildContext context, String productId, String size) async {
  final String? token = await UserPreferences.getUserToken(); // Retrieve auth token
  final String baseUrl = dotenv.env['BASE_URL']!; // Get base URL from environment

  final Map<String, dynamic> requestBody = {
    'productId': productId,
    'quantity': 1,
    'size': size,
  };

  try {
    final response = await http.post(
      Uri.parse('$baseUrl/cart/add'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product added to cart successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add product to cart: ${response.statusCode}')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error adding product to cart: $e')),
    );
  }
}

Future<void> addAddress(BuildContext context, String name, String phone, String address) async {
  // Retrieve the existing addresses JSON string
  final String? addressesJson = await UserPreferences.getUserAddress();

  // Decode the JSON string into a list
  List<dynamic> addresses = [];
  if (addressesJson != null && addressesJson.isNotEmpty) {
    addresses = List<Map<String, dynamic>>.from(jsonDecode(addressesJson));
  }

  // Create the new address object
  final Map<String, dynamic> newAddress = {
    'name': name,
    'phone': phone,
    'address': address,
  };

  // Add the new address to the list
  addresses.add(newAddress);

  // Encode the updated list back into a JSON string
  final String updatedAddressesJson = jsonEncode(addresses);

  // Save the updated JSON string to UserPreferences
  await UserPreferences.saveUserAddress(updatedAddressesJson);
  await UserPreferences.printUserData();
  try {
    final String? token = await UserPreferences.getUserToken(); // Retrieve auth token
    final String baseUrl = dotenv.env['BASE_URL']!; // Get base URL from environment

    final response = await http.put(
      Uri.parse('$baseUrl/profile/user/update'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'address': updatedAddressesJson}),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Address added successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add address: ${response.statusCode}')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error adding address: $e')),
    );
  }
}

Future<void> likeProduct(
    BuildContext context, String productId) async {
  final String? token =
      await UserPreferences.getUserToken(); // Retrieve auth token
  final String baseUrl =
      dotenv.env['BASE_URL']!; // Get base URL from environment

  final Map<String, dynamic> requestBody = {
    'productId': productId,
    'status': "LIKED",
  };

  try {
    final response = await http.post(
      Uri.parse('$baseUrl/matches/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product Saved to My Drobb')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Failed to save product to My Drobb: ${response.statusCode}')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error while trying to save product to My Drobb: $e')),
    );
  }
}

Future<void> initiateOrder(BuildContext context, String address) async {
  final String? token = await UserPreferences.getUserToken(); // Retrieve auth token
  final String baseUrl = dotenv.env['BASE_URL']!; // Get base URL from environment

  final Map<String, dynamic> requestBody = {
    'address': address,
  };

  try {
    final response = await http.post(
      Uri.parse('$baseUrl/orders/initiate'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      final String razorpayOrderId = responseData['razorpayOrder']['id'];
      final String orderId = responseData['orderId'];

      // Initialize Razorpay
      Razorpay razorpay = Razorpay();
      razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) async {
        final String? token = await UserPreferences.getUserToken(); // Retrieve auth token
        final String baseUrl = dotenv.env['BASE_URL']!; // Get base URL from environment

        final Map<String, dynamic> requestBody = {
          'razorpay_order_id': response.orderId,
          'razorpay_payment_id': response.paymentId,
          'razorpay_signature': response.signature,
          'orderId': orderId, // Pass the orderId from the initiateOrder response
        };

        try {
          final verifyResponse = await http.post(
            Uri.parse('$baseUrl/orders/verify'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(requestBody),
          );

          if (verifyResponse.statusCode == 200) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Payment verified successfully')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to verify payment: ${verifyResponse.statusCode}')),
            );
          }
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error verifying payment: $e')),
          );
        }
      });
      razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Payment Failed: ${response.message}")),
        );
      });
      razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse response) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("External Wallet Selected: ${response.walletName}")),
        );
      });

      // Open Razorpay payment dialog
      var options = {
        'key': dotenv.env['RAZOR_PAY_KEY_ID'], // Replace with your Razorpay key
        'amount': responseData['amount'], // Amount in paise
        'order_id': razorpayOrderId, // Razorpay order ID
        'name': 'Drobb',
        'description': 'Payment for order',
        'theme': {
          'color': '#550970',
        },
      };

      razorpay.open(options);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to initiate order: ${response.statusCode}')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error initiating order: $e')),
    );
  }
}