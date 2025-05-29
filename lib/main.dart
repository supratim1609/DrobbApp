import 'package:drobb/Screens/mainScreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Screens/onboarding_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:drobb/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

Future<UserCredential?> signInWithGoogle() async {
  try {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null;

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return await FirebaseAuth.instance.signInWithCredential(credential);
  } catch (e) {
    print("Google Sign-In Error: $e");
    return null;
  }
}

void main() async {
  await dotenv.load(fileName: ".env");
  print(dotenv.env['BASE_URL']);
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    if (e.toString().contains('already exists')) {
      print('Firebase already initialized, skipping...');
    } else {
      rethrow;
    }
  }
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final bool hasAllData = prefs.containsKey("user_token") &&
      prefs.getString("user_token")?.isNotEmpty == true &&
      prefs.containsKey("user_date_of_birth") &&
      prefs.getString("user_date_of_birth")?.isNotEmpty == true &&
      prefs.containsKey("user_gender") &&
      prefs.getString("user_gender")?.isNotEmpty == true;
  await dotenv.load(fileName: ".env");
  runApp(MyApp(
      initialScreen:
          hasAllData ? SwipeableProductScreen() : OnboardingScreen()));
}

class MyApp extends StatelessWidget {
  final Widget initialScreen;
  MyApp({required this.initialScreen});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Drobb',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: OnboardingScreen(),
    );
  }
}
