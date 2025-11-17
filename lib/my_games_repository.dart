import 'package:cloud_firestore/cloud_firestore.dart';
import 'Models/game_model.dart';

// ==================== REPOSITORY INTERFACE ====================
abstract class MyGamesRepository {
  Future<List<Game>> fetchUserGames(String userId);
  Future<void> addGameToCollection(String userId, Game game);
  Future<void> removeGameFromCollection(String userId, String gameId);
  Future<void> updateGameInCollection(String userId, Game game);
}

// ==================== FIREBASE IMPLEMENTATION ====================
class FirebaseMyGamesRepository implements MyGamesRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<Game>> fetchUserGames(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('favoriteGames')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Game(
        id: doc.id,
        title: data['title'] ?? '',
        genre: data['genre'] ?? '',
        minPlayers: data['minPlayers'] ?? 1,
        maxPlayers: data['maxPlayers'] ?? 4,
        playTime: data['playTime'] ?? 30,
        rating: (data['rating'] ?? 0).toDouble(),
        imageUrl: data['imageUrl'] ?? '',
        difficulty: data['difficulty'] ?? '',
      );
    }).toList();
  }

  @override
  Future<void> addGameToCollection(String userId, Game game) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('favoriteGames')
        .add({
          'title': game.title,
          'genre': game.genre,
          'minPlayers': game.minPlayers,
          'maxPlayers': game.maxPlayers,
          'playTime': game.playTime,
          'rating': game.rating,
          'imageUrl': game.imageUrl,
          'difficulty': game.difficulty,
        });
  }

  @override
  Future<void> removeGameFromCollection(String userId, String gameId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('favoriteGames')
        .doc(gameId)
        .delete();
  }

  @override
  Future<void> updateGameInCollection(String userId, Game game) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection(
          'favoriteGames',
        ) // ✅ Changed from 'games' to 'favoriteGames'
        .doc(game.id)
        .update({
          'title': game.title,
          'genre': game.genre,
          'imageUrl': game.imageUrl,
          'minPlayers': game.minPlayers,
          'maxPlayers': game.maxPlayers,
          'playTime': game.playTime,
          'rating': game.rating,
          'difficulty': game.difficulty,
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }
}

// ==================== UPDATED GAME MODEL ====================
// Add this to your existing Game class:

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
