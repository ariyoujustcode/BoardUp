import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'Models/game_model.dart';

// ==================== REPOSITORY INTERFACE ====================
abstract class MyGamesRepository {
  Future<List<Game>> fetchUserGames(String userId);
  Future<void> addGameToCollection(String userId, Game game);
  Future<void> removeGameFromCollection(String userId, String gameId);
}

// ==================== FIREBASE IMPLEMENTATION ====================
class FirebaseMyGamesRepository implements MyGamesRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Future<List<Game>> fetchUserGames(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('favoriteGames')
          .orderBy('addedAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Game.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Error fetching user games: $e');
      throw Exception('Failed to fetch games');
    }
  }

  @override
  Future<void> addGameToCollection(String userId, Game game) async {
    final doc = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favoriteGames')
        .doc();

    await doc.set(game.toJson());
  }

  @override
  Future<void> removeGameFromCollection(String userId, String gameId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('favoriteGames')
          .doc(gameId)
          .delete();
    } catch (e) {
      print('Error removing game from collection: $e');
      throw Exception('Failed to remove game');
    }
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
      'addedAt': FieldValue.serverTimestamp(),
    };
  }
}
