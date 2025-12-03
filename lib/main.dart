import 'package:commit_crew_project/Views/navigation_bar.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'Models/user_profile_model.dart';
import 'Presenters/edit_profile_presenter.dart';
import 'Views/Search_Bar_Page_view.dart';
import 'Views/edit_profile_view.dart';
import 'firebase_options.dart';
import 'profile_page_repository.dart';
import 'settings_repository.dart';

const clientId = 'YOUR_CLIENT_ID';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static MyAppState? of(BuildContext context) =>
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
    //Apply theme if a user is already signed in
    final user = _auth.currentUser;
    if (user != null) {
      _applyUserSettings(); 
    } else {
      //If not logged in, default to light mode
      setState(() => _themeMode = ThemeMode.light);
    }
    //Listen for auth state changes and apply theme when user logs in
    _setupAuthListener();
  }

  void _setupAuthListener() {
    _auth.authStateChanges().listen((user) {
      if (mounted) {
        if (user != null) {
          _applyUserSettings();
        } else {
          //User logged out, default to light mode
          setState(() => _themeMode = ThemeMode.light);
        }
      }
    });
  }

  Future<void> _applyUserSettings() async {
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
      home: AppNavigationBar(onThemeChanged: _toggleDarkMode),
      routes: {
        '/search': (context) => const SearchBarPageView(title: 'Search Page'),
        '/edit_profile': (context) {
          final profile =
              ModalRoute.of(context)!.settings.arguments as UserProfileModel;
          return EditProfileView(
            presenter: EditProfilePresenter(
              userProfile: profile,
              onUpdate: () {},
              repository: FirebaseProfilePageRepository(),
            ),
            title: 'Edit Profile',
          );
        },
      },
    );
  }
}
