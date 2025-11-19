import 'package:cloud_firestore/cloud_firestore.dart';

import 'Models/game_model.dart';

class FirebaseBoardGamesRepository {
  final _boardGamesRef = FirebaseFirestore.instance.collection('boardGames');

  Future<List<Game>> fetchBoardGames() async {
    final snapshot = await _boardGamesRef.get();
    return snapshot.docs
        .map((doc) => Game.fromFirestore(doc.data(), doc.id))
        .toList();
  }
}
