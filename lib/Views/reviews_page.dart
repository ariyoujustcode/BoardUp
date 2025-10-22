import 'package:flutter/material.dart';

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key, required this.title});

  final String title;

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  // Hardcoded list of games with initial reviews
  final List<Map<String, dynamic>> _games = [
    {
      'name': 'Chess',
      'description': 'A strategic board game where you capture pieces to win the game.',
      'reviews': [
        {'rating': 10, 'comment': 'Im the best player in the whole wide world :)'},
        {'rating': 0, 'comment': 'STUPID GAME I HATE IT'},
      ],
    },
  ];

   void _addReview(int gameIndex, int rating, String comment) {
    setState(() {
      _games[gameIndex]['reviews'].add({'rating': rating, 'comment': comment});
    });
  }

void _showAddReviewDialog(BuildContext context, int gameIndex) {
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

                if (rating != null && rating >= 1 && rating <= 10 && comment.isNotEmpty) {
                  _addReview(gameIndex, rating, comment);
                  Navigator.pop(context);
                }
                else{
                   ScaffoldMessenger.of(context).showSnackBar(
                   const SnackBar(
                      content: Text('Invalid rating or comment.'),
                      duration: Duration(seconds: 3), // disappears automatically
                      behavior: SnackBarBehavior.floating, // optional, looks nicer
                    ),
                  );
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
    final game = _games[index];
    final reviews = game['reviews'] as List<Map<String, dynamic>>;

    return Card(
      margin: const EdgeInsets.all(10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ExpansionTile(
          title: Text(game['name'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          subtitle: Text(game['description']),
          children: [
            const Divider(),
            const Text('Reviews:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...reviews.map((review) => ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    child: Text(
                      review['rating'].toString(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(review['comment']),
                )),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _showAddReviewDialog(context, index),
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
        itemCount: _games.length,
        itemBuilder: (context, index) => _buildGameCard(index),
      ),
    );
  }
}