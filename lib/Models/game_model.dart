import 'package:cloud_firestore/cloud_firestore.dart';

class Game {
  final String id;
  final String title;
  final String? genre;
  final String? imageUrl;
  final String? difficulty;
  final int minPlayers;
  final int maxPlayers;
  final int playTime;
  final double? rating;

  Game({
    required this.id,
    required this.title,
    required this.genre,
    required this.imageUrl,
    required this.difficulty,
    required this.minPlayers,
    required this.maxPlayers,
    required this.playTime,
    required this.rating,
  });

  Game copyWith({
    String? id,
    String? title,
    String? genre,
    String? imageUrl,
    String? difficulty,
    int? minPlayers,
    int? maxPlayers,
    int? playTime,
    double? rating,
  }) {
    return Game(
      id: id ?? this.id,
      title: title ?? this.title,
      genre: genre ?? this.genre,
      imageUrl: imageUrl ?? this.imageUrl,
      difficulty: difficulty ?? this.difficulty,
      minPlayers: minPlayers ?? this.minPlayers,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      playTime: playTime ?? this.playTime,
      rating: rating ?? this.rating,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'genre': genre,
    'imageUrl': imageUrl,
    'difficulty': difficulty,
    'minPlayers': minPlayers,
    'maxPlayers': maxPlayers,
    'playTime': playTime,
    'rating': rating,
  };

  factory Game.fromJson(Map<String, dynamic> json) => Game(
    id: json['id'] ?? '',
    title: json['title'] ?? '',
    genre: json['genre'] ?? '',
    imageUrl: json['imageUrl'] ?? '',
    difficulty: json['difficulty'] ?? '',
    minPlayers: json['minPlayers'] ?? 1,
    maxPlayers: json['maxPlayers'] ?? 4,
    playTime: json['playTime'] ?? 30,
    rating: (json['rating'] ?? 0).toDouble(),
  );

  factory Game.fromFirestore(Map<String, dynamic> data, String id) {
    return Game(
      id: id,
      title: data['title'] ?? '',
      genre: data['genre'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      difficulty: data['difficulty'] ?? '',
      minPlayers: data['minPlayers'] ?? 0,
      maxPlayers: data['maxPlayers'] ?? 0,
      playTime: data['playTime'] ?? 0,
      rating: (data['rating'] ?? 0.0).toDouble(),
    );
  }
}

extension GameFirestore on Game {
  // Convert Game to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'genre': genre,
      'imageUrl': imageUrl,
      'minPlayers': minPlayers,
      'maxPlayers': maxPlayers,
      'playTime': playTime,
      'rating': rating,
      'difficulty': difficulty,
      'addedAt': FieldValue.serverTimestamp(),
    };
  }
}
