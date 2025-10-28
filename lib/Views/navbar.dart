import 'package:flutter/material.dart';

import '../Presenters/home_page_presenter.dart';
import 'home_page_view.dart';
import 'settings_page_view.dart';
import 'profile_page_view.dart';
import 'games_page_view.dart';
import 'reviews_page_view.dart';

class NavBar extends StatefulWidget {
  const NavBar({super.key});

  @override
  State<NavBar> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<NavBar> {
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
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.videogame_asset),
            label: 'Games',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.reviews), label: 'Reviews'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
