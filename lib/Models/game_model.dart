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
    minPlayers: _parseInt(json['minPlayers'], 1),
    maxPlayers: _parseInt(json['maxPlayers'], 4),
    playTime: _parseInt(json['playTime'], 30),
    rating: _parseDouble(json['rating']),
  );

  factory Game.fromFirestore(Map<String, dynamic> data, String id) {
    return Game(
      id: id,

      // Firestore uses "name" instead of "title"
      title: data['title'] ?? data['name'] ?? '',

      // Firestore field names
      genre: data['genre'] ?? '',
      // Accept multiple possible image field names and coerce to String
      imageUrl: (() {
        final raw =
            data['imageUrl'] ??
            data['image'] ??
            data['image_url'] ??
            data['photo'];
        if (raw == null) return null;
        return raw is String ? raw : raw.toString();
      })(),

      // "complexity" instead of "difficulty"
      difficulty: data['difficulty'] ?? data['complexity'] ?? '',

      // Firestore stores only "playerCount"
      minPlayers: Game._parseInt(data['minPlayers'] ?? data['playerCount'], 1),
      maxPlayers: Game._parseInt(data['maxPlayers'] ?? data['playerCount'], 1),

      // Firestore uses lowercase "playtime"
      playTime: Game._parseInt(data['playTime'] ?? data['playtime'], 0),

      rating: Game._parseDouble(data['rating']),
    );
  }

  static double _parseDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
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
