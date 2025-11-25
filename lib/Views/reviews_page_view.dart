import 'package:flutter/material.dart';
import '../Models/reviews_page_model.dart';
import '../Presenters/review_page_presenter.dart';

class ReviewsPageView extends StatefulWidget {
  final String title;
  final String? openGameName;
  
  const ReviewsPageView({super.key, required this.title, this.openGameName});
  @override
  State<ReviewsPageView> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPageView> implements ReviewsView {
  late ReviewsPresenter _presenter;
  String? _openGameName;
  final List<GlobalKey> _tileKeys = [];
  int? _openIndex;


  @override
void initState() {
  super.initState();
  _presenter = ReviewsPresenter(this);
  _openGameName = widget.openGameName;

  _presenter.loadGames().then((_) {
    if (_openGameName != null) {
      _openIndex = _presenter.games.indexWhere(
        (g) => g.name.toLowerCase() == _openGameName!.toLowerCase(),
      );
    }

    setState(() {}); // refresh so initial expansion works

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_openIndex != null && _openIndex! >= 0) {
        _scrollToGame(_openIndex!);
      }
    });
  });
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

  void expandGameIfNeeded() {
  if (_openGameName == null) return;

  final index = _presenter.games.indexWhere(
    (g) => g.name.toLowerCase() == _openGameName!.toLowerCase(),
  );

  if (index == -1) return;

  Scrollable.ensureVisible(
    context,
    duration: const Duration(milliseconds: 300),
  );
}

void _scrollToGame(int index) {
  final key = _tileKeys[index];
  final context = key.currentContext;

  if (context != null) {
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 400),
    );
  }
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
        key: _tileKeys[index],
        initiallyExpanded: index == _openIndex,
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
          ...game.reviews.asMap().entries.map((entry) {
              final reviewIndex = entry.key;
              final review = entry.value;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Card(
                  elevation: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: _getRatingColor(review.rating),
                      child: Text(
                        review.rating.toString(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(review.comment),
                    subtitle: review.comments.isEmpty
                        ? const Text('0 Comments') 
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Comments:',
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                              ...review.comments.map((c) => Padding(
                                    padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                                    child: Text(c.text), 
                                  )),
                            ],
                          ),
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.add_comment_outlined),
                        label: const Text('Add Comment'),
                        onPressed: () => _showAddCommentDialog(index, reviewIndex), 
                      ),
                    ],
                  ),
                ),
              );
            }),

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
    _tileKeys.clear(); 
    _tileKeys.addAll( List.generate(_presenter.games.length, (_) => GlobalKey()), );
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