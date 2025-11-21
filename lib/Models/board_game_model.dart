class BoardGame {
  final String id;
  final String name;
  final String description;
  final String genre;
  final String imageUrl;
  final String age;
  final String playerCount;
  final String playtime;
  final String complexity;
  final String rating;

  BoardGame({
    required this.id,
    required this.name,
    required this.description,
    required this.genre,
    required this.imageUrl,
    required this.age,
    required this.playerCount,
    required this.playtime,
    required this.complexity,
    required this.rating,
  });

  //Create a BoardGame from Firestore document data
  factory BoardGame.fromFirestore(Map<String, dynamic> data, String documentId) {
    return BoardGame(
      id: documentId,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      genre: data['genre'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      age: data['age'] ?? '',
      playerCount: data['playerCount'] ?? '',
      playtime: data['playtime'] ?? '',
      complexity: data['complexity'] ?? '',
      rating: data['rating'] ?? '',
    );
  }

  //Convert to map (for saving to Firestore)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'genre': genre,
      'imageUrl': imageUrl,
      'age': age,
      'playerCount': playerCount,
      'playtime': playtime,
      'complexity': complexity,
      'rating': rating,
    };
  }
}
