import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';

class AuthPageView extends StatelessWidget {
  static const String _googleClientId =
      "810296251239-g69okljd4ng0rcgv6p017t58ja8kcds1.apps.googleusercontent.com";

  const AuthPageView({
    super.key,
    required this.clientId,
    required String title,
  });

  final String clientId;

  @override
  Widget build(BuildContext context) {
    return SignInScreen(
      providers: [
        EmailAuthProvider(),
        GoogleProvider(clientId: _googleClientId),
      ],
    );
  }
}

typedef HeaderBuilder =
    Widget Function(
      BuildContext context,
      BoxConstraints constraints,
      double shrinkOffset,
    );
