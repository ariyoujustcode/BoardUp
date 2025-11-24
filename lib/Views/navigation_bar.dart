import 'package:commit_crew_project/Views/clubs_page_view.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../Views/home_page_view.dart';
import '../../Views/profile_page_view.dart';
import '../../Views/events_page_view.dart';
import '../../Views/reviews_page_view.dart';
import '../../Views/games_page_view.dart';
import '../../Presenters/home_page_presenter.dart';

class AppNavigationBar extends StatefulWidget {
  const AppNavigationBar({super.key});

  @override
  State<AppNavigationBar> createState() => _AppNavigationBarState();
}

class _AppNavigationBarState extends State<AppNavigationBar> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;

        final pages = [
          HomePageView(presenter: HomePagePresenter()),
          if (user != null)
            MyGamesPage(userId: user.uid, title: 'My Games')
          else
            const Center(child: Text('Please sign in to view your games')),
          const ClubsPageView(title: 'Events Page'),
          const ReviewsPageView(title: 'Reviews Page'),
          if (user != null)
            const ProfilePageView(title: 'Profile Page')
          else
            const Center(child: Text('Please sign in to view your profile')),
        ];

        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
              NavigationDestination(
                  icon: Icon(Icons.videogame_asset), label: 'Games'),
              NavigationDestination(icon: Icon(Icons.event), label: 'Clubs'),
              NavigationDestination(icon: Icon(Icons.reviews), label: 'Reviews'),
              NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        );
      },
    );
  }
}
