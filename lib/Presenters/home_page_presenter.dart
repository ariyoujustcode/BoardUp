import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../Views/navigation_bar.dart';

class HomePagePresenter {
  void goToProfile(BuildContext context) {
    AppNavigationBar.changeTab(context, 5);
  }

  void goToAuthentication(BuildContext context) {
    AppNavigationBar.changeTab(context, 4);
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

    // Games is already at index 1 in the navbar
    AppNavigationBar.changeTab(context, 1);
  }

  void goToSearchPage(BuildContext context) {
    // Navigate to search as a separate page since it's not in navbar
    Navigator.pushNamed(context, '/search');
  }

  void goToReviews(BuildContext context) {
    // Reviews is at index 3 in the navbar
    AppNavigationBar.changeTab(context, 3);
  }

  void goToEvents(BuildContext context) {
    // Events is at index 2 in the navbar
    AppNavigationBar.changeTab(context, 2);
  }
}
