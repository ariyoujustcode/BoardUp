import 'package:flutter/material.dart';
import '../Models/reviews_page_model.dart';
import '../Presenters/review_page_presenter.dart';

class ReviewsPageView extends StatefulWidget {
  const ReviewsPageView({super.key, required this.title});

  final String title;

  @override
  State<ReviewsPageView> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPageView> implements ReviewsView {
  late ReviewsPresenter _presenter;

  @override
void initState() {
  super.initState();
  _presenter = ReviewsPresenter(this);
  _presenter.loadGames(); // fetch from Firebase
}

  @override
  void refresh() {
    setState(() {});
  }

  @override
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

double _calculateAverageRating(List<Review> reviews) {
  if (reviews.isEmpty) return 0.0;
  final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
  return total / reviews.length;
}

Color _getRatingColor(int rating) {
  if (rating >= 8) return Colors.green;
  if (rating >= 5) return Colors.orange;
  return Colors.red;
}

  void _showAddReviewDialog(int gameIndex) {
    final ratingController = TextEditingController();
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Leave a Review'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ratingController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Rating (0-10)',
                ),
              ),
              TextField(
                controller: commentController,
                decoration: const InputDecoration(
                  labelText: 'Add a Comment',
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                final rating = int.tryParse(ratingController.text);
                final comment = commentController.text.trim();

                if (rating != null) {
                  _presenter.addReview(gameIndex, rating, comment);
                  Navigator.pop(context);
                } else {
                  showError('Invalid rating.');
                }
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }

<<<<<<< HEAD
  void _showAddCommentDialog(int gameIndex, int reviewIndex) {
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Comment'),
          content: TextField(
            controller: commentController,
            decoration: const InputDecoration(labelText: 'Your comment'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final text = commentController.text.trim();
                _presenter.addCommentToReview(gameIndex, reviewIndex, text); 
                Navigator.pop(context);
              },
              child: const Text('Post'),
            ),
          ],
        );
      },
    );
  }
=======
  Widget _buildGameCard(int index) {
    final game = _presenter.games[index];
    final avgRating = _calculateAverageRating(game.reviews);

    return Card(
    margin: const EdgeInsets.all(10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    elevation: 3,
    child: Padding(
      padding: const EdgeInsets.all(12.0),
      child: ExpansionTile(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                game.name,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            if (game.reviews.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  Text(
                    avgRating.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
          ],
        ),
        subtitle: Text(game.description),
        children: [
          const Divider(),
          const Text('Reviews:', style: TextStyle(fontWeight: FontWeight.bold)),
          ...game.reviews.map(
            (review) => ListTile(
              leading: CircleAvatar(
                backgroundColor: _getRatingColor(review.rating),
                child: Text(
                  review.rating.toString(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(review.comment),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _showAddReviewDialog(index),
              icon: const Icon(Icons.add_comment),
              label: const Text('Add Review'),
            ),
          ),
        ],
      ),
    ),
  );
}
>>>>>>> ari-homepage

  Widget _buildGameCard(int index) {
    final game = _presenter.games[index];
    final avgRating = _calculateAverageRating(game.reviews);

    return Card(
    margin: const EdgeInsets.all(10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    elevation: 3,
    child: Padding(
      padding: const EdgeInsets.all(12.0),
      child: ExpansionTile(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                game.name,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            if (game.reviews.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  Text(
                    avgRating.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
          ],
        ),
        subtitle: Text(game.description),
        children: [
          const Divider(),
          const Text('Reviews:', style: TextStyle(fontWeight: FontWeight.bold)),
          ...game.reviews.map(
            (review) => ListTile(
              leading: CircleAvatar(
                backgroundColor: _getRatingColor(review.rating),
                child: Text(
                  review.rating.toString(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(review.comment),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _showAddReviewDialog(index),
              icon: const Icon(Icons.add_comment),
              label: const Text('Add Review'),
            ),
          ),
        ],
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: ListView.builder(
        itemCount: _presenter.games.length,
        itemBuilder: (context, index) => _buildGameCard(index),
      ),
    );
  }
}