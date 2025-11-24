import 'dart:io';
import 'package:flutter/material.dart';
import '../Models/user_profile_model.dart';
import '../profile_page_repository.dart';
import '../Models/board_game_model.dart';
import '../board_games_repository.dart';

class EditProfilePresenter {
  final UserProfileModel _userProfile;
  final VoidCallback onUpdate;
  final FirebaseProfilePageRepository _repository;

  EditProfilePresenter({
    required UserProfileModel userProfile,
    required this.onUpdate,
    required FirebaseProfilePageRepository repository,
  }) : _userProfile = userProfile,
       _repository = repository;

  List<BoardGame> _allGames = [];
  List<BoardGame> get allGames => _allGames;

  //Load games from Firestore
  Future<void> loadAvailableGames() async {
    try {
      final repo = FirebaseBoardGamesRepository();
      _allGames = (await repo.fetchBoardGames()).cast<BoardGame>();
      onUpdate();
    } catch (e) {
      print("Error loading games: $e");
    }
  }

  //Genres
  static const List<String> availableGenres = [
    "Abstract",
    "Adventure",
    "Area Control",
    "Card Game",
    "Cooperative",
    "Deck-Building",
    "Dice Game",
    "Economic",
    "Engine-Building",
    "Family",
    "Legacy",
    "Party",
    "Puzzle",
    "Social Deduction",
    "Strategy",
    "Thematic",
    "Tile Placement",
    "Trivia",
    "War",
    "Worker Placement",
  ];

  static const userAvatars = [
    'assets/images/default_avatar.png',
    'assets/images/avatar1.png',
    'assets/images/avatar2.png',
    'assets/images/avatar3.png',
    'assets/images/avatar4.png',
    'assets/images/avatar5.png',
  ];

  //Getters
  String get username => _userProfile.username;
  String get description => _userProfile.description;
  String get profileImagePath => _userProfile.profileImagePath;
  List<String> get favoriteGames => _userProfile.favoriteGames;
  List<String> get favoriteGenres => _userProfile.favoriteGameGenres;

  bool isGenreSelected(String genre) => favoriteGenres.contains(genre);
  void toggleGenre(String genre) {
    if (isGenreSelected(genre)) {
      favoriteGenres.remove(genre);
    } else {
      favoriteGenres.add(genre);
    }
    onUpdate();
  }

  void updateUsername(String newUsername) {
    _userProfile.username = newUsername.trim();
    onUpdate();
  }

  void updateDescription(String newDescription) {
    _userProfile.description = newDescription.trim();
    onUpdate();
  }

  void toggleFavoriteGame(String gameName) {
    if (favoriteGames.contains(gameName)) {
      favoriteGames.remove(gameName);
    } else {
      favoriteGames.add(gameName);
    }
    onUpdate();
  }

  //Avatar Picker
  Future<void> chooseProfileAvatar(BuildContext context) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Choose an Avatar"),
        content: SizedBox(
          width: 300,
          height: 300,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: userAvatars.length,
            itemBuilder: (context, index) {
              final avatar = userAvatars[index];
              return InkWell(
                onTap: () => Navigator.pop(context, avatar),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.5),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(avatar, fit: BoxFit.cover),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    if (selected != null) {
      _userProfile.profileImagePath = selected;
      onUpdate();
    }
  }

  Future<void> saveChanges(BuildContext context) async {
    try {
      final path = _userProfile.profileImagePath;

      //Only upload if it's an actual file, not asset/URL
      if (path.isNotEmpty &&
          !path.startsWith('https://') &&
          !path.startsWith('assets/')) {
        final url = await _repository.uploadProfileImage(File(path));
        _userProfile.profileImagePath = url;
      }
      await _repository.setUserProfile(_userProfile);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile saved successfully.")),
      );
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to save profile: $e")));
    }
  }
}
