import 'package:commit_crew_project/Views/auth_page_view.dart';
import 'package:commit_crew_project/Views/clubs_page_view.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../Views/home_page_view.dart';
import '../../Views/profile_page_view.dart';
import '../../Views/events_page_view.dart';
import '../../Views/reviews_page_view.dart';
import '../../Views/games_page_view.dart';
import '../../Presenters/home_page_presenter.dart';
import '../main.dart';
import '../nav_item.dart';

class AppNavigationBar extends StatefulWidget {
  final Function(bool)? onThemeChanged;

  const AppNavigationBar({super.key, this.onThemeChanged});

  static void changeTab(BuildContext context, int index) {
    context.findAncestorStateOfType<_AppNavigationBarState>()?._changeTab(
      index,
    );
  }

  @override
  State<AppNavigationBar> createState() => _AppNavigationBarState();
}

class _AppNavigationBarState extends State<AppNavigationBar> {
  int _selectedIndex = 0;

  void _changeTab(int index) {
    setState(() => _selectedIndex = index);
  }

  List<Widget> _buildPages(User? user) {
    return [
      HomePageView(presenter: HomePagePresenter()),
      user != null
          ? MyGamesPage(userId: user.uid, title: 'My Games')
          : const AuthPageView(clientId: clientId, title: ''),
      const EventsPageView(title: 'Events Page'),
      const ReviewsPageView(title: 'Reviews Page'),
      const ClubsPageView(title: 'Clubs Page'), 

      user != null
          ? ProfilePageView(
              title: 'Profile Page',
              onThemeChanged: widget.onThemeChanged,
            )
          : const AuthPageView(clientId: clientId, title: ''),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        final pages = _buildPages(user);

        return Scaffold(
          body: IndexedStack(index: _selectedIndex, children: pages),
          bottomNavigationBar: _buildBottomNavBar(),
        );
      },
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6B5B95), Color(0xFF8B7BA8), Color(0xFF9D6FDD)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B5B95).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _buildNavItems(),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildNavItems() {
    final items = [
      (Icons.home_rounded, 'Home'),
      (Icons.videogame_asset_rounded, 'Games'),
      (Icons.event_rounded, 'Events'),
      (Icons.star_rounded, 'Reviews'),
      (Icons.groups, 'Clubs'),
      (Icons.person_rounded, 'Profile'), 
    ];

    return List.generate(
      items.length,
      (index) => NavItem(
        icon: items[index].$1,
        label: items[index].$2,
        isSelected: _selectedIndex == index,
        onTap: () => _changeTab(index),
      ),
    );
  }
}
