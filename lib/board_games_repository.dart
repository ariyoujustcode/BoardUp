import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'Models/game_model.dart';
import 'Models/board_game_model.dart';

class FirebaseBoardGamesRepository {
  final _boardGamesRef = FirebaseFirestore.instance.collection('boardGames');

  Future<List<BoardGame>> fetchBoardGames() async {
    try {
      final snapshot = await _boardGamesRef.get();

      final games = snapshot.docs
          .map((doc) => Game.fromFirestore(doc.data(), doc.id))
          .toList();

      //Convert Game → BoardGame 
      return games.map((g) {
        return BoardGame(
          id: g.id,
          name: g.name ?? g.title,
          description: g.description ?? "",
          genre: g.genre ?? "",
          imageUrl: g.imageUrl ?? "",
          age: g.age ?? "",
          playerCount: g.playerCount ?? "",
          playtime: g.playtime ?? "",
          complexity: g.complexity ?? "",
          rating: g.rating ?? "",
        );
      }).toList();
    } catch (e, st) {
      debugPrintStack(stackTrace: st);
      rethrow;
    }
  }
}
