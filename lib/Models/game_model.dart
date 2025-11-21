import 'package:cloud_firestore/cloud_firestore.dart';

class Game {
  final String id;
  final String title;
  final String? genre;
  final String? imageUrl;
  final String? difficulty;
  final int? minPlayers;
  final int? maxPlayers;
  final int? playTime;
  final String? rating;

  // General 'boardGames' collection
  final String? age;
  final String? complexity;
  final String?
  playtime; // different from playTime above for 'favoriteGames' collection
  final String? description;
  final String? name;
  final String? playerCount;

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
    required this.age,
    required this.complexity,
    required this.playtime,
    required this.description,
    required this.name,
    required this.playerCount,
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
    String? rating,

    // General 'boardGames' collection
    final String? age,
    final String? complexity,
    final String?
    playtime, // different from playTime above for 'favoriteGames' collection
    final String? description,
    final String? name,
    final String? playerCount,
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
      age: age ?? this.age,
      complexity: complexity ?? this.complexity,
      playtime: playtime ?? this.playtime,
      description: description ?? this.description,
      name: name ?? this.name,
      playerCount: playerCount ?? this.playerCount,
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
    'age': age,
    'complexity': complexity,
    'playtime': playtime,
    'description': description,
    'name': name,
    'playerCount': playerCount,
  };

  factory Game.fromJson(Map<String, dynamic> json) => Game(
    id: json['id'] ?? '',
    title: json['title'] ?? '',
    genre: json['genre'] ?? '',
    imageUrl: json['imageUrl'] ?? '',
    difficulty: json['difficulty'] ?? '',
    minPlayers: _parseInt(json['minPlayers'], 1),
    maxPlayers: _parseInt(json['maxPlayers'], 4),
    playTime: _parseInt(json['playTime'], 30),
    rating: json['rating'] ?? '',
    age: json['age'] ?? '',
    complexity: json['complexity'] ?? '',
    playtime: json['playtime'] ?? '',
    description: json['description'] ?? '',
    name: json['name'] ?? '',
    playerCount: json['playerCount'] ?? '',
  );

  factory Game.fromFirestore(Map<String, dynamic> data, String id) {
    return Game(
      id: id,
      title: data['title'] ?? '',
      genre: data['genre'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      difficulty: data['difficulty'] ?? '',
      minPlayers: _parseInt(data['minPlayers'], 1),
      maxPlayers: _parseInt(data['maxPlayers'], 4),
      playTime: _parseInt(data['playTime'], 30),
      rating: data['rating'] ?? '',
      age: data['age'] ?? '',
      complexity: data['complexity'] ?? '',
      playtime: data['playtime'] ?? '',
      description: data['description'] ?? '',
      name: data['name'] ?? '',
      playerCount: data['playerCount'] ?? '',
    );
  }

  static int _parseInt(dynamic v, [int fallback = 0]) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) {
      final i = int.tryParse(v);
      if (i != null) return i;
      final d = double.tryParse(v);
      if (d != null) return d.toInt();
      return fallback;
    }
    return fallback;
  }
}

extension GameFirestore on Game {
  // Convert Game to Firestore map
  Map<String, dynamic> toFirestore() {
    final map = <String, dynamic>{
      'title': title,
      'genre': genre,
      'imageUrl': imageUrl,
      'minPlayers': minPlayers,
      'maxPlayers': maxPlayers,
      'playtime': playTime,
      'rating': rating,
      'difficulty': difficulty,
      'addedAt': FieldValue.serverTimestamp(),
      'age': age,
      'complexity': complexity,
      'description': description,
      'name': name,
      'playerCount': playerCount,
    };
    return map;
  }
}
