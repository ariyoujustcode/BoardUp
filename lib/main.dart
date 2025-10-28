import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart'; 

import 'Views/auth_page_view.dart';
import 'Models/user_profile_model.dart';
import 'profile_page_repository.dart';
import 'Presenters/edit_profile_presenter.dart';
import 'Views/settings_page_view.dart';
import 'Views/profile_page_view.dart';
import 'Views/edit_profile_view.dart';
import 'Views/navbar.dart';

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
      home: const NavBar(),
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

