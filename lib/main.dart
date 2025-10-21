import 'package:flutter/material.dart';
//Import all the views here
import 'Views/main_view.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Board Game Nexus Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const AuthPage(title: 'Demo Home Page'),
      routes: {
        //'/home': (context) => const HomePage(title: 'Demo Home Page'),
        '/authentication': (context) => const AuthPage(title: 'Authentication Page'),
        //'/settings': (context) => const SettingsPage(title: 'Settings Page'),
       // '/profile': (context) => const ProfilePage(title: 'Profile Page'),
        //'/myGames': (context) => const GamesPage(title: 'My Games Page'),
        //'/reviews': (context) => const ReviewsPage(title: 'Reviews Page'),
      }
    );
  }
}