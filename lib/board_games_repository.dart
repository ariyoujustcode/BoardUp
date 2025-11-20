import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commit_crew_project/Models/board_game_model.dart';

import 'Models/game_model.dart';

class FirebaseBoardGamesRepository {
  final _boardGamesRef = FirebaseFirestore.instance.collection('boardGames');

  Future<List<BoardGame>> fetchBoardGames() async {
    final snapshot = await _boardGamesRef.get();
    return snapshot.docs
        .map((doc) => BoardGame.fromFirestore(doc.data(), doc.id))
        .toList();
  }
}