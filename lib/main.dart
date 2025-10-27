import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart'; 

import 'Views/auth_page_view.dart';
import 'Models/user_profile_model.dart';
import 'profile_page_repository.dart';
import 'Presenters/edit_profile_presenter.dart';
import 'Presenters/home_page_presenter.dart';
import 'Views/home_page_view.dart';
import 'Views/auth_page_view.dart';
import 'Views/settings_page_view.dart';
import 'Views/profile_page_view.dart';
import 'Views/games_page_view.dart';
import 'Views/reviews_page_view.dart';
import 'Views/edit_profile_view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

const clientId = 'YOUR_CLIENT_ID';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(

      debugShowCheckedModeBanner: false,
      title: 'Board Game Nexus',
      theme: ThemeData.dark(),
      home: const MainNavigation(),
      routes: {
        '/authentication': (context) =>
            const AuthPageView(clientId: clientId,),
        '/settings': (context) =>
            const SettingsPageView(title: 'Settings Page'),
        '/profile': (context) => 
            ProfilePageView(title: 'Profile Page'), //ProfileView creates/fetches the user model
        '/edit_profile': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final userProfile = UserProfileModel(
            userId: args?['userId'] ?? 'guest_user',
            username: args?['username'] ?? 'Guest User',
            description: args?['description'] ?? '',
            profileImagePath: args?['profileImagePath'] ?? '',
            favoriteGames: List<String>.from(args?['games'] ?? const []),
            favoriteGameGenres: List<String>.from(args?['genres'] ?? const []),
          );
          return EditProfileView(
            presenter: EditProfilePresenter(
              userProfile: userProfile,
              onUpdate: () {},
              repository: FirebaseProfilePageRepository(),
            ),
          );
        },
      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    HomePageView(presenter: HomePagePresenter()),
    const MyGamesPage(title: 'My Games Page', userId: ''),
    const ReviewsPageView(title: 'Reviews Page'),
    ProfilePageView(title: 'Profile Page'),
    const SettingsPageView(title: 'Settings Page'),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.videogame_asset),
            label: 'Games',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.reviews),
            label: 'Reviews',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
