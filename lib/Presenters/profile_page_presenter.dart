import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Models/user_profile_model.dart';
import '../profile_page_repository.dart';

class ProfilePagePresenter {
  final void Function() onProfileUpdated;
  final FirebaseProfilePageRepository repository;

  UserProfileModel _profile = UserProfileModel(
    userId: "test_user",
    email: "guest@example.com",
    username: "TestGamer1",
    description: "Fetching profile data...",
    profileImagePath: "",
    favoriteGames: [],
    favoriteGameGenres: [],
  );

  bool _usingTestProfile = false;

  final String? overrideUserId; 

  ProfilePagePresenter({
    required this.onProfileUpdated,
    required this.repository,
     this.overrideUserId,
  });

  String get name => _profile.username;

  String get email {
  
  final authUser = FirebaseAuth.instance.currentUser;

  bool isOwnProfile =
      authUser != null && authUser.uid == _profile.userId;

  if (isOwnProfile) {
    return authUser.email ?? "Unknown";
  } else {
    return _profile.email.isNotEmpty ? _profile.email : "";
  }
}

  String get description => _profile.description;
  List<String> get favoriteGames => _profile.favoriteGames;
  List<String> get favoriteGameGenres => _profile.favoriteGameGenres;
  String? get profileImagePath => _profile.profileImagePath;

  //Ensures FirebaseAuth is ready before loading Firestore profile.
  Future<void> loadUserProfile() async {
  try {
    print("overrideUserId = $overrideUserId");
    String? targetUserId = overrideUserId;
    final authUser = FirebaseAuth.instance.currentUser;

    // If viewing your own profile (no override)
    if (targetUserId == null) {
      User? user = authUser;

      // retry loop to wait for authentication
      int retries = 0;
      while (user == null && retries < 10) {
        await Future.delayed(const Duration(milliseconds: 200));
        user = FirebaseAuth.instance.currentUser;
        retries++;
      }

      if (user == null) {
        // No logged-in user → show test profile
        _usingTestProfile = true;
        _profile = UserProfileModel(
          userId: "",
          email: "",
          username: "",
          description:
              "This is a local test profile. Log in to load your actual data.",
          profileImagePath: "",
          favoriteGames: ["Catan", "Chess", "Monopoly"],
          favoriteGameGenres: ["Strategy", "Casual"],
        );
        onProfileUpdated();
        return;
      }

      // If logged in, display your own UID
      targetUserId = user.uid;
    }

    // Load the Firestore profile for whoever the profile belongs to
    final loadedProfile =
        await repository.getUserProfileById(targetUserId);

    if (loadedProfile != null) {
     
      if (authUser != null && authUser.uid == targetUserId) {
        _profile = UserProfileModel(
          userId: loadedProfile.userId,
          email: authUser.email ?? "",
          username: loadedProfile.username,
          description: loadedProfile.description,
          profileImagePath: loadedProfile.profileImagePath,
          favoriteGames: loadedProfile.favoriteGames,
          favoriteGameGenres: loadedProfile.favoriteGameGenres,
        );
      } else {
        
        _profile = UserProfileModel(
          userId: loadedProfile.userId,
          email: "",
          username: loadedProfile.username,
          description: loadedProfile.description,
          profileImagePath: loadedProfile.profileImagePath,
          favoriteGames: loadedProfile.favoriteGames,
          favoriteGameGenres: loadedProfile.favoriteGameGenres,
        );
      }

      _usingTestProfile = false;
    }
  } catch (e) {
    _usingTestProfile = true;
    _profile = UserProfileModel(
      userId: "error_user",
      email: "guest@example.com",
      username: "Guest User",
      description: "Profile unavailable.",
      profileImagePath: "",
      favoriteGames: [],
      favoriteGameGenres: [],
    );
  }

  onProfileUpdated();
}

  Future<void> updateProfile({
    String? description,
    List<String>? favoriteGames,
    List<String>? favoriteGameGenres,
    File? profileImage,
  }) async {
    if (description != null) _profile.description = description;
    if (favoriteGames != null) _profile.favoriteGames = favoriteGames;
    if (favoriteGameGenres != null) {
      _profile.favoriteGameGenres = favoriteGameGenres;
    }

    if (profileImage != null) {
      try {
        final url = await repository.uploadProfileImage(profileImage);
        _profile.profileImagePath = url;
      } catch (_) {
        //Handle image upload failure silently
      }
    }

    if (!_usingTestProfile) {
      try {
        await repository.setUserProfile(_profile);
      } catch (_) {
        //Handle save failure silently
      }
    }

    onProfileUpdated();
  }
  
  //Add a sign out button
  Future<void> signOut(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushNamedAndRemoveUntil(context, '/authentication', (route) => false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sign out failed: $e')),
      );
    }
  }

  Future<void> openEditProfile(BuildContext context) async {
    final result = await Navigator.pushNamed(
      context,
      '/edit_profile',
      arguments: _profile, //Pass entire profile not individual components
    );

    if (result != null && result is Map) {
      final newDescription = result['description'] as String?;
      final newGames = List<String>.from(result['games'] ?? []);
      final newGenres = List<String>.from(result['genres'] ?? []);
      final newImagePath = result['profileImagePath'] as String?;

      File? imageFile;
      if (newImagePath != null && File(newImagePath).existsSync()) {
        imageFile = File(newImagePath);
      }

      await updateProfile(
        description: newDescription,
        favoriteGames: newGames,
        favoriteGameGenres: newGenres,
        profileImage: imageFile,
      );
    }
  }
}
