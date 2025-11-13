import 'package:cloud_firestore/cloud_firestore.dart';
import '../Models/reviews_page_model.dart';
import '../reviews_repository.dart';

abstract class ReviewsView {
  void refresh();
  void showError(String message);
}

class ReviewsPresenter {
  final ReviewsView view;
<<<<<<< HEAD
  final List<Game> games = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  ReviewsPresenter(this.view);

  Future<void> loadGames() async {
    try {
      final snapshot = await _firestore.collection('games').get();
      games.clear();

      for (var doc in snapshot.docs) {
        games.add(Game.fromJson(doc.id, doc.data()));
      }

      view.refresh();
    } catch (e) {
      view.showError("Failed to load games: $e");
=======
  final FirebaseReviewsRepository repository;

  ReviewsPresenter(this.view) : repository = FirebaseReviewsRepository();

  List<Game> _games = [];
  List<Game> get games => _games;

  Future<void> loadGames() async {
    try {
      _games = await repository.fetchGames();
      view.refresh();
    } catch (e) {
      view.showError('Failed to load games: $e');
>>>>>>> ari-homepage
    }
  }

  Future<void> addReview(int gameIndex, int rating, String comment) async {
<<<<<<< HEAD
    try {
      final game = games[gameIndex];
      final review = Review(rating: rating, comment: comment, comments: []);
      game.reviews.add(review);

      await _firestore.collection('games').doc(game.name).update({
        'Reviews': game.reviews.map((r) => r.toMap()).toList(),
      });

      view.refresh();
    } catch (e) {
      view.showError("Failed to add review: $e");
    }
  }

  Future<void> addCommentToReview(int gameIndex, int reviewIndex, String text) async {
    try {
      if (text.trim().isEmpty) {
        view.showError("Comment cannot be empty.");
        return;
      }

      final game = games[gameIndex];
      final review = game.reviews[reviewIndex];
      review.comments.add(Comment(text: text));

      // Update Firestore
      await _firestore.collection('games').doc(game.name).update({
        'Reviews': game.reviews.map((r) => r.toMap()).toList(),
      });

      view.refresh();
    } catch (e) {
      view.showError("Failed to add comment: $e");
=======
    if (rating < 0 || rating > 10 || comment.trim().isEmpty) {
      view.showError('Invalid rating or comment.');
      return;
    }

    final game = _games[gameIndex];
    final newReview = Review(rating: rating, comment: comment);

    try {
      await repository.addReview(game.name, newReview);
      game.reviews.add(newReview);
      view.refresh();
    } catch (e) {
      view.showError('Failed to add review: $e');
>>>>>>> ari-homepage
    }
  }
}