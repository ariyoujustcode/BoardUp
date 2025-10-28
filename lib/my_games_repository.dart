import 'Models/game_model.dart';

abstract class MyGamesRepository {
  Future<List<Game>> fetchUserGames(String userId);
  Future<void> addGameToCollection(String userId, String gameId);
  Future<void> removeGameFromCollection(String userId, String gameId);
}

class FirebaseMyGamesRepository implements MyGamesRepository {
  // Inject your Firebase/Firestore instance here

  @override
  Future<List<Game>> fetchUserGames(String userId) async {
    // TODO: Replace with actual Firebase query
    // Example:
    // final snapshot = await FirebaseFirestore.instance
    //     .collection('users')
    //     .doc(userId)
    //     .collection('games')
    //     .get();
    // return snapshot.docs.map((doc) => Game.fromFirestore(doc.data(), doc.id)).toList();

    // Mock data for now
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Game(
        id: '1',
        title: 'Catan',
        genre: 'Strategy',
        imageUrl:
            'https://images.unsplash.com/photo-1610890716171-6b1bb98ffd09?w=800',
        minPlayers: 3,
        maxPlayers: 4,
        playTime: 90,
        rating: 4.5,
      ),
      Game(
        id: '2',
        title: 'Ticket to Ride',
        genre: 'Family',
        imageUrl:
            'https://images.unsplash.com/photo-1566694271453-390536dd1f0d?w=800',
        minPlayers: 2,
        maxPlayers: 5,
        playTime: 60,
        rating: 4.8,
      ),
      Game(
        id: '3',
        title: 'Pandemic',
        genre: 'Cooperative',
        imageUrl:
            'https://images.unsplash.com/photo-1606167668584-78701c57f13d?w=800',
        minPlayers: 2,
        maxPlayers: 4,
        playTime: 45,
        rating: 4.6,
      ),
    ];
  }

  @override
  Future<void> addGameToCollection(String userId, String gameId) async {
    // TODO: Add to Firebase
    // await FirebaseFirestore.instance
    //     .collection('users')
    //     .doc(userId)
    //     .collection('games')
    //     .doc(gameId)
    //     .set({'addedAt': FieldValue.serverTimestamp()});
  }

  @override
  Future<void> removeGameFromCollection(String userId, String gameId) async {
    // TODO: Remove from Firebase
    // await FirebaseFirestore.instance
    //     .collection('users')
    //     .doc(userId)
    //     .collection('games')
    //     .doc(gameId)
    //     .delete();
  }
}
