import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  static const String _keyEmail = "user_email";
  static const String _keyName = "user_name";
  static const String _keyPhone = "user_phone";
  static const String _keyDisplayName = "display_name";
  static const String _keyToken = "user_token";
  static const String _keyDateOfBirth = "user_date_of_birth";
  static const String _keyGender = "user_gender";
  static const String _keySubcategories = "user_subcategories";
  static const String _keyStyles = "user_styles";
  static const String addresses = "user_addresses";

  // Save user data
  static Future<void> saveUserData(String email, String name, String token) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyEmail, email);
    await prefs.setString(_keyName, name);
    await prefs.setString(_keyToken, token);
  }

  static Future<void> saveUserDataToPreferences(String responseBody) async {
    final Map<String, dynamic> responseData = jsonDecode(responseBody);
    final Map<String, dynamic> user = responseData['user']['user'];
    final Map<String, dynamic> profile = user['profile'];

    await UserPreferences.saveUserPhone(user['phone'] ?? '');
    await UserPreferences.saveUserAddress(user['address'] ?? '');
    await UserPreferences.updateDisplayName(profile['name'] ?? '');
    await UserPreferences.saveUserGender(profile['gender'] ?? '');
    await UserPreferences.updateUserEmail(user['email'] ?? '');
    await UserPreferences.saveUserDateOfBirth(profile['birthDate'] ?? '');
    await UserPreferences.saveUserSubcategories(List<String>.from(profile['aesthetic'] ?? []));
  }

  //print all user data
  static Future<void> printUserData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    print("User Email: ${prefs.getString(_keyEmail)}");
    print("User Name: ${prefs.getString(_keyName)}");
    print("User Token: ${prefs.getString(_keyToken)}");
    print("User Phone: ${prefs.getString(_keyPhone)}");
    print("User Display Name: ${prefs.getString(_keyDisplayName)}");
    print("User Addresses: ${prefs.getString(addresses)}");
    print("User Gender: ${prefs.getString(_keyGender)}");
    print("User Subcategories: ${prefs.getString(_keySubcategories)}");
    print("User Styles: ${prefs.getString(_keyStyles)}");
    print("User Date of Birth: ${prefs.getString(_keyDateOfBirth)}");
  }

  // Save user phone number
  static Future<void> saveUserPhone(String phone) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPhone, phone);
  }

  // Save user address
  static Future<void> saveUserAddress(String address) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(addresses, address);
  }

  // Get user address
  static Future<String?> getUserAddress() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(addresses);
  }

  // Get user phone number
  static Future<String?> getUserPhone() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPhone);
  }

  static Future<void> saveUserSubcategories(List<String> subcategories) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySubcategories, jsonEncode(subcategories));
  }

  static Future<void> saveUserStyles(List<String> styles) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyStyles, jsonEncode(styles));
  }

  static Future<List<String>> getUserSubcategories() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? subcategoriesJson = prefs.getString(_keySubcategories);
    if (subcategoriesJson != null) {
      List<String> subcategories = List<String>.from(jsonDecode(subcategoriesJson));
      subcategories.addAll(await getUserStyles());
      return subcategories;
    }
    return [];
  }

  static Future<List<String>> getUserStyles() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? subcategoriesJson = prefs.getString(_keyStyles);
    if (subcategoriesJson != null) {
      return List<String>.from(jsonDecode(subcategoriesJson));
    }
    return [];
  }

  //save gender
  static Future<void> saveUserGender(String gender) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyGender, gender);
  }

  static Future<String?> getUserGender() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyGender);
  }

  // Save user date of birth
  static Future<void> saveUserDateOfBirth(String dateOfBirth) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDateOfBirth, dateOfBirth);
  }

  // Get user date of birth
  static Future<String?> getUserDateOfBirth() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDateOfBirth);
  }

  // Get user email
  static Future<String?> getUserEmail() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyEmail);
  }

  // Get user name
  static Future<String?> getUserName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyName);
  }

  // Get user token
  static Future<String?> getUserToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  static Future<void> updateDisplayName(String name) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDisplayName, name);
  }

  // Get user display name
  static Future<String?> getDisplayName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDisplayName);
  }

  // Update user email
  static Future<void> updateUserEmail(String email) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyEmail, email);
  }

  // Update user token
  static Future<void> updateUserToken(String token) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }



  // Clear user data
  static Future<void> clearUserData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyName);
    await prefs.remove(_keyToken);
  }
}