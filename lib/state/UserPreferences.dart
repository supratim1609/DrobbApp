import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  static const String _keyEmail = "user_email";
  static const String _keyName = "user_name";
  static const String _keyDisplayName = "display_name";
  static const String _keyToken = "user_token";
  static const String _keyDateOfBirth = "user_date_of_birth";
  static const String _keyGender = "user_gender";
  static const String _keySubcategories = "user_subcategories";

  // Save user data
  static Future<void> saveUserData(String email, String name, String token) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyEmail, email);
    await prefs.setString(_keyName, name);
    await prefs.setString(_keyToken, token);
  }

  static Future<void> saveUserSubcategories(List<String> subcategories) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySubcategories, jsonEncode(subcategories));
  }

  static Future<List<String>> getUserSubcategories() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? subcategoriesJson = prefs.getString(_keySubcategories);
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