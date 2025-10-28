import 'package:flutter/material.dart';
import '../Presenters/profile_page_presenter.dart';

class ProfilePageView extends StatefulWidget {
  const ProfilePageView({super.key, required String title});

  @override
  State<ProfilePageView> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePageView> {
  late ProfilePagePresenter _presenter;

  @override
  void initState() {
    super.initState();
    _presenter = ProfilePagePresenter(onProfileUpdated: () => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _presenter.openEditProfile(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile header
            Row(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundImage: AssetImage('images/board_game.png'),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _presenter.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _presenter.email,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Description
            const Text(
              "Description",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey.shade100,
              ),
              child: Text(
                _presenter.description.isNotEmpty
                    ? _presenter.description
                    : "No description provided.",
                style: const TextStyle(fontSize: 14),
              ),
            ),

            const SizedBox(height: 24),

            // Favorite games
            const Text(
              "Favorite Games",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _presenter.favoriteGames.isNotEmpty
                ? Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _presenter.favoriteGames
                        .map((game) => Chip(label: Text(game)))
                        .toList(),
                  )
                : const Text("No favorite games added yet."),
          ],
        ),
      ),
    );
  }
}
