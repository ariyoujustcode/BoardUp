import 'package:flutter/material.dart';
import '../Models/review_model.dart';
import '../Presenters/review_presenter.dart';

<<<<<<< HEAD:lib/Views/reviews_page.dart
class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key, required this.title});
=======
class ReviewsPageView extends StatelessWidget {
  const ReviewsPageView({super.key, required this.title});
>>>>>>> 7d3a7a0bec61b193400e3208bf34c2cf14938daf:lib/Views/reviews_page_view.dart

  final String title;

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> implements ReviewsView {
  late ReviewsPresenter _presenter;

  @override
  void initState() {
    super.initState();
    _presenter = ReviewsPresenter(this);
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
                  labelText: 'Rating (1-10)',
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

  Widget _buildGameCard(int index) {
    final game = _presenter.games[index];

    return Card(
      margin: const EdgeInsets.all(10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ExpansionTile(
          title: Text(
            game.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(game.description),
          children: [
            const Divider(),
            const Text('Reviews:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...game.reviews.map(
              (review) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blueAccent,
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