import 'dart:io';
import 'package:flutter/material.dart';
import '../Models/user_profile_model.dart';
import '../profile_page_repository.dart';

class ProfilePagePresenter {
  final void Function() onProfileUpdated;
  final FirebaseProfilePageRepository repository;

  UserProfileModel _profile = UserProfileModel(
    userId: "test_user",
    username: "Loading...",
    description: "Fetching profile data...",
    profileImagePath: "",
    favoriteGames: [],
    favoriteGameGenres: [],
  );

  bool _usingTestProfile = false;

  ProfilePagePresenter({
    required this.onProfileUpdated,
    required this.repository,
  });

  String get name => _profile.username;
  String get email => _usingTestProfile ? "guest@example.com" : repository.userId;
  String get description => _profile.description;
  List<String> get favoriteGames => _profile.favoriteGames;
  List<String> get favoriteGameGenres => _profile.favoriteGameGenres;
  String? get profileImagePath => _profile.profileImagePath;

  Future<void> loadUserProfile() async {
    try {
      final loadedProfile = await repository.getUserProfile();

      if (loadedProfile == null) {
        _usingTestProfile = true;
        _profile = UserProfileModel(
          userId: "",
          username: "Guest User",
          description: "This is a local test profile. Log in to load your actual data.",
          profileImagePath: "",
          favoriteGames: ["Catan", "Chess", "Monopoly"],
          favoriteGameGenres: ["Strategy", "Casual"],
        );
      } else {
        _profile = loadedProfile;
      }
    } catch (e) {
      debugPrint("Error loading profile: $e");
      _profile = UserProfileModel(
        userId: "error_user",
        username: "Guest User",
        description: "Profile unavailable.",
        profileImagePath: "",
        favoriteGames: [],
        favoriteGameGenres: [],
      );
      _usingTestProfile = true;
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
    if (favoriteGameGenres != null) _profile.favoriteGameGenres = favoriteGameGenres;

    if (profileImage != null) {
      try {
        final url = await repository.uploadProfileImage(profileImage);
        _profile.profileImagePath = url;
      } catch (e) {
        debugPrint("Image upload failed: $e");
      }
    }

    if (!_usingTestProfile) {
      try {
        await repository.setUserProfile(_profile);
      } catch (e) {
        debugPrint("Failed to save profile: $e");
      }
    }

    onProfileUpdated();
  }

  Future<void> openEditProfile(BuildContext context) async {
    final result = await Navigator.pushNamed(
      context,
      '/edit_profile',
      arguments: {
        'description': _profile.description,
        'games': _profile.favoriteGames,
        'genres': _profile.favoriteGameGenres,
        'profileImagePath': _profile.profileImagePath,
      },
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
