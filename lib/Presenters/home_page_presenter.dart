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
    Navigator.pushNamed(context, '/my_games');
  }

  void goToReviews(BuildContext context) {
    Navigator.pushNamed(context, '/reviews');
  }
}
