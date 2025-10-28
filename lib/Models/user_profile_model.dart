class UserProfileModel {
  String description;
  List<String> favoriteGames;

  UserProfileModel({this.description = '', List<String>? favoriteGames})
    : favoriteGames = favoriteGames ?? [];
}
