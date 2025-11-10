import 'package:flutter/material.dart';
import '../Presenters/home_page_presenter.dart';

class HomePageView extends StatelessWidget {
  final HomePagePresenter presenter;

  const HomePageView({super.key, required this.presenter});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Board Game Meet and Play'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Navigation Hub',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: () => presenter.goToAuthentication(context),
                child: const Text('Go to Authentication Page'),
              ),
              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () => presenter.goToSettings(context),
                child: const Text('Go to Settings Page'),
              ),
              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () => presenter.goToProfile(context),
                child: const Text('Go to Profile Page'),
              ),
              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () => presenter.goToMyGames(context),
                child: const Text('Go to My Games Page'),
              ),
              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () => presenter.goToReviews(context),
                child: const Text('Go to Reviews Page'),
              ),
              const SizedBox(height: 10),

              ElevatedButton (
                onPressed: () => presenter.goToEvents(context),
                child: const Text('Go to Events Page'),

              ), 
              ElevatedButton(
                onPressed: () => presenter.goToSearchPage(context), 
                child: Text('go to Search Page')
              ), 
            ],
          ),
        ),
      ),
    );
  }
}
