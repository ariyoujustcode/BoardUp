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
      headerBuilder: _buildHeader,
      subtitleBuilder: _buildSubtitle,
      footerBuilder: _buildFooter,
    );
  }

  Widget _buildHeader(
    BuildContext context,
    BoxConstraints constraints,
    double shrinkOffset,
  ) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.casino_rounded, size: 30),
          ),
          const SizedBox(height: 12),
          Text(
            'BoardUp',
            style: Theme.of(
              context,
            ).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context, AuthAction action) {
    final String message = action == AuthAction.signIn
        ? 'Welcome to BoardUp!'
        : 'By signing in, you agree to our terms and conditions.';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }

  Widget _buildFooter(BuildContext context, AuthAction action) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        'Play. Host. Enjoy.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

typedef HeaderBuilder =
    Widget Function(
      BuildContext context,
      BoxConstraints constraints,
      double shrinkOffset,
    );
