import 'package:commit_crew_project/Models/user_profile_model.dart';
import 'package:flutter/material.dart';

class EditProfilePresenter {
  final UserProfileModel _userProfile;
  final VoidCallback onUpdate; // callback to refresh the view

  EditProfilePresenter({
    required UserProfileModel userProfile,
    required this.onUpdate,
  }) : _userProfile = userProfile;

  String get description => _userProfile.description;
  List<String> get favoriteGames => _userProfile.favoriteGames;

  void updateDescription(String newDescription) {
    _userProfile.description = newDescription;
    onUpdate();
  }

  void addGame(String game) {
    final trimmed = game.trim();
    if (trimmed.isNotEmpty && !_userProfile.favoriteGames.contains(trimmed)) {
      _userProfile.favoriteGames.add(trimmed);
      onUpdate();
    }
  }

  void removeGame(String game) {
    _userProfile.favoriteGames.remove(game);
    onUpdate();
  }

  void saveChanges(BuildContext context) {
    Navigator.pop(context, {
      'description': _userProfile.description,
      'games': _userProfile.favoriteGames,
    });
  }
}
