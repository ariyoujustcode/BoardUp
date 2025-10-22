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
              alignment: Alignment.centerRight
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