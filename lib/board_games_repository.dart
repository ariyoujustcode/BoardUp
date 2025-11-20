import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'Models/game_model.dart';

class FirebaseBoardGamesRepository {
  final _boardGamesRef = FirebaseFirestore.instance.collection('boardGames');

  Future<List<Game>> fetchBoardGames() async {
    try {
      final snapshot = await _boardGamesRef.get();
      debugPrint('boardGames snapshot size: ${snapshot.size}');
      return snapshot.docs
          .map((doc) => Game.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e, st) {
      debugPrint('fetchBoardGames error: $e');
      debugPrintStack(stackTrace: st);
      rethrow;
    }
  }
}
