import 'package:flutter/material.dart';
import 'Models/edit_profile_page.dart';
//Import all the views here
import 'Views/home_page.dart';
import 'Views/auth_page.dart';
import 'Views/settings_page.dart';
import 'Views/profile_page.dart';
import 'Views/games_page.dart';
import 'Views/reviews_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Board Game Meet Up Android Application',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomePage(title: 'Demo Home Page'),
      routes: {
        '/home': (context) => const HomePage(title: 'Demo Home Page'),
        '/authentication': (context) => const AuthPage(title: 'Authentication Page'),
        '/settings': (context) => const SettingsPage(title: 'Settings Page'),
        '/profile': (context) => const ProfilePage(title: 'Profile Page'),
        '/editProfile': (context) => const EditProfilePage(title: 'Edit Profile Page'),
        '/myGames': (context) => const GamesPage(title: 'My Games Page'),
        '/reviews': (context) => const ReviewsPage(title: 'Reviews Page'),
      }
    );
  }
}