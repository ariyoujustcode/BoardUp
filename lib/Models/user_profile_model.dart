class UserProfileModel {
  String userId;
  String email;
  String username;
  String description;
  String profileImagePath;
  List<String> favoriteGames;
  List<String> favoriteGameGenres;

  UserProfileModel({
    required this.userId,
    required this.email,
    required this.username,
    required this.description,
    required this.profileImagePath,
    required this.favoriteGames,
    required this.favoriteGameGenres,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'description': description,
      'profileImagePath': profileImagePath,
      'favoriteGames': favoriteGames,
      'favoriteGameGenres': favoriteGameGenres,
    };
  }

  factory UserProfileModel.fromFirestore(Map<String, dynamic> data, String userId) {
    return UserProfileModel(
      userId: userId,
      email: data['email'] ?? '',
      username: data['username'] ?? '',
      description: data['description'] ?? '',
      profileImagePath: data['profileImagePath'] ?? '',
      favoriteGames:
        List<String>.from(data['favoriteGames'] ?? const <String>[]),
      favoriteGameGenres:
        List<String>.from(data['favoriteGameGenres'] ?? const <String>[]),
    );
  }
}
