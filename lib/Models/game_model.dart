class Game {
  final String id;
  final String title;
  final String genre;
  final String imageUrl;
  final int minPlayers;
  final int maxPlayers;
  final int playTime;
  final double rating;

  Game({
    required this.id,
    required this.title,
    required this.genre,
    required this.imageUrl,
    required this.minPlayers,
    required this.maxPlayers,
    required this.playTime,
    required this.rating,
  });

  factory Game.fromFirestore(Map<String, dynamic> data, String id) {
    return Game(
      id: id,
      title: data['title'] ?? '',
      genre: data['genre'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      minPlayers: data['minPlayers'] ?? 0,
      maxPlayers: data['maxPlayers'] ?? 0,
      playTime: data['playTime'] ?? 0,
      rating: (data['rating'] ?? 0.0).toDouble(),
    );
  }
}
