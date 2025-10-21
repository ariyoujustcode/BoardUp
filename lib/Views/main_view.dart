import 'package:flutter/material.dart';

class games {
    final String name;
    final String description;
    
    games({required this.name, required this.description});
}

games sampleGame = games(
    name: "Chess",
    description: "A strategic board game played on a checkered board."
);


class AuthPage extends StatelessWidget {
  const AuthPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
      ),
      body: Center(
        child: Text('This is the games page\n'
            'Game Name: ${sampleGame.name}\n'
            'Description: ${sampleGame.description}'),
      ),
    );
  }
}