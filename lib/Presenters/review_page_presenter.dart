import '../Models/reviews_page_model.dart';
import '../reviews_repository.dart';

abstract class ReviewsView {
  void refresh();
  void showError(String message);
}

class ReviewsPresenter {
  final ReviewsView view;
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
    }
  }

  Future<void> addReview(int gameIndex, int rating, String comment) async {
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
    }
  }
}