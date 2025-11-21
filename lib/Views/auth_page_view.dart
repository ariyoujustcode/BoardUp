import 'package:commit_crew_project/Views/navigation_bar.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';

class AuthPageView extends StatelessWidget {
  const AuthPageView({
    super.key,
    required this.clientId,
    required String title,
  });

  final String clientId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SignInScreen(
            providers: [
              EmailAuthProvider(),
              GoogleProvider(
                clientId:
                    "810296251239-g69okljd4ng0rcgv6p017t58ja8kcds1.apps.googleusercontent.com",
              ),
            ],
            headerBuilder: (context, constraints, shrinkOffset) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: AspectRatio(
                  aspectRatio: 1,
                  // child: Image.asset(),                     add this line later once the image is properly merged with main.
                ),
              );
            },

            subtitleBuilder: (context, action) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: action == AuthAction.signIn
                    ? const Text('Welcome to Board Game Nexus')
                    : const Text(
                        'by signing in, you agree to our terms and conitions.',
                        style: TextStyle(color: Colors.black),
                      ),
              );
            },
            // sideBuilder: (context, action) {
            //   return Padding(padding: const EdgeInsets.all(20),
            //   child: AspectRatio(aspectRatio: 1,
            //     //child: Image                                            add Image here after it is added to main.
            //   )

            // },
          );
        }
        return AppNavigationBar(onThemeChanged: (bool enabled) {});
      },
    );
  }
}

typedef HeaderBuilder =
    Widget Function(
      BuildContext context,
      BoxConstraints constraints,
      double shrinkOffset,
    );
