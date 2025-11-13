import 'package:cloud_firestore/cloud_firestore.dart';
import 'Models/reviews_page_model.dart';

class FirebaseReviewsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Game>> fetchGames() async {
    final snapshot = await _firestore.collection('games').get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      final reviewsData = data['Reviews'] as List<dynamic>? ?? [];

      return Game(
        name: data['name'] ?? '',
        description: data['Description'] ?? '',
        reviews: reviewsData.map((r) {
          return Review(
            rating: r['rating'] ?? 0,
            comment: r['comment'] ?? '',
<<<<<<< HEAD
            comments: (r['comments'] as List<dynamic>? ?? []).map((c) {
              return Comment(text: c as String);
            }).toList(),
=======
>>>>>>> ari-homepage
          );
        }).toList(),
      );
    }).toList();
  }

  Future<void> addReview(String gameName, Review review) async {
    final gameRef = _firestore.collection('games').doc(gameName);

    final snapshot = await gameRef.get();
    if (!snapshot.exists) return;

    final gameData = snapshot.data()!;
    final reviews = List<Map<String, dynamic>>.from(gameData['Reviews'] ?? []);
    reviews.add(review.toMap());

    await gameRef.update({'Reviews': reviews});
  }
}