import '../Models/reviews_page_model.dart';

abstract class ReviewsView {
  void refresh(); // called when data changes
  void showError(String message);
}

class ReviewsPresenter {
  final ReviewsView view;

  ReviewsPresenter(this.view);

  final List<Game> _games = [
    Game(
      name: 'Chess',
      description:
          'A strategic board game where you capture pieces to win the game.',
      reviews: [
        Review(rating: 10, comment: 'Im the best player in the whole wide world :)'),
        Review(rating: 0, comment: 'STUPID GAME I HATE IT'),
      ],
    ),
  ];

  List<Game> get games => _games;

  void addReview(int gameIndex, int rating, String comment) {
    if (rating >= 1 && rating <= 10 && comment.trim().isNotEmpty) {
      _games[gameIndex].reviews.add(Review(rating: rating, comment: comment));
      view.refresh();
    } else {
      view.showError('Invalid rating or comment.');
    }
  }
}