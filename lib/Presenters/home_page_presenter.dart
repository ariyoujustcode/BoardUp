import 'package:commit_crew_project/Views/games_page_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomePagePresenter {
  void goToAuthentication(BuildContext context) {
    Navigator.pushNamed(context, '/authentication');
  }

  void goToSettings(BuildContext context) {
    Navigator.pushNamed(context, '/settings');
  }

  void goToProfile(BuildContext context) {
    Navigator.pushNamed(context, '/profile');
  }

  void goToMyGames(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be logged in to view your games.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MyGamesPage(
          userId: user.uid, // pass runtime UID
          title: 'My Games',
        ),
      ),
    );
  }

  void goToSearchPage(BuildContext context) {
    Navigator.pushNamed(context, '/search'); 
  }

  void goToReviews(BuildContext context) {
    Navigator.pushNamed(context, '/reviews');
  }

  void goToEvents(BuildContext context) {
    Navigator.pushNamed(context, '/events');
  }
}
