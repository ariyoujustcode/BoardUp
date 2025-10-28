import 'package:flutter/material.dart';

class ReviewsPageView extends StatelessWidget {
  const ReviewsPageView({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
      ),
      body: const Center(child: Text('This is the reviews page')),
    );
  }
}
