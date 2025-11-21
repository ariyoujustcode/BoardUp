import 'package:commit_crew_project/Views/games_page_view.dart';
import 'package:commit_crew_project/Views/navigation_bar.dart';
import 'package:commit_crew_project/Views/Search_Bar_Page_view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'Views/auth_page_view.dart';
import 'Models/user_profile_model.dart';
import 'profile_page_repository.dart';
import 'Presenters/edit_profile_presenter.dart';
import 'Presenters/home_page_presenter.dart';
import 'Views/home_page_view.dart';
import 'Views/settings_page_view.dart';
import 'Views/profile_page_view.dart';
import 'Views/reviews_page_view.dart';
import 'Views/edit_profile_view.dart';
import 'Views/events_page_view.dart';
import 'settings_repository.dart';

const clientId = 'YOUR_CLIENT_ID';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static MyAppState? of (BuildContext context) =>
      context.findAncestorStateOfType<MyAppState>();

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserSettingsRepository _settingsRepo = UserSettingsRepository();

  ThemeMode get themeMode => _themeMode;
  void toggleDarkMode(bool enabled) async {
    setState(() => _themeMode = enabled ? ThemeMode.dark : ThemeMode.light);
    await _settingsRepo.setUserSetting("Dark Mode", enabled);
  }

  @override
  void initState() {
    super.initState();
    _auth.authStateChanges().listen((user) async {
      if (user != null) {
        //Load settings on sign in
        await _applyUserSettings();
      } else {
        //Revert settings when logged out
        setState(() => _themeMode = ThemeMode.light);
      }
    });
  }

  Future<void> _applyUserSettings() async {
    //Load settings from Firebase
    try {
      final settings = await _settingsRepo.fetchUserSettings();
      final darkMode = settings['Dark Mode'] ?? false;
      setState(() {
        _themeMode = darkMode ? ThemeMode.dark : ThemeMode.light;
      });
    } catch (e) {
      debugPrint("Error applying user settings: $e");
    }
  }

  void _toggleDarkMode(bool enabled) async {
    setState(() => _themeMode = enabled ? ThemeMode.dark : ThemeMode.light);
    await _settingsRepo.setUserSetting("Dark Mode", enabled);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Board Up',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _themeMode,
      home: AppNavigationBar(
        onThemeChanged: _toggleDarkMode,
      ), //Change to authpage for release
      routes: {
        '/home': (context) => HomePageView(presenter: HomePagePresenter()),
        '/authentication': (context) =>
            const AuthPageView(clientId: clientId, title: ''),
        '/settings': (context) => SettingsPageView(
          title: 'Settings Page',
          onThemeChanged: _toggleDarkMode,
          isDarkMode: _themeMode == ThemeMode.dark,
        ),
        '/profile': (context) => ProfilePageView(title: 'Profile Page'),
        '/edit_profile': (context) {
          final profile =
              ModalRoute.of(context)!.settings.arguments as UserProfileModel;
          return EditProfileView(
            presenter: EditProfilePresenter(
              userProfile: profile,
              onUpdate: () {},
              repository: FirebaseProfilePageRepository(),
            ),
            title: '',
          );
        },
        '/reviews': (context) => const ReviewsPageView(title: 'Reviews Page'),
        '/events': (context) => const EventsPageView(title: 'Events Page'),
        '/games': (context) {
          final user = FirebaseAuth.instance.currentUser;
          if (user == null) {
            // Redirect to authentication if not logged in
            return const AuthPageView(clientId: clientId, title: '');
          }
          return MyGamesPage(userId: user.uid, title: 'My Games');
        },
        '/search': (context) => const SearchBarPageView(title: 'Search Page'),
      },
    );
  }
}
