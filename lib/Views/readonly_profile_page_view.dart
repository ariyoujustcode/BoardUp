import 'package:flutter/material.dart';
import '../Models/user_profile_model.dart';

class ReadOnlyProfilePageView extends StatelessWidget {
  final UserProfileModel user;

  const ReadOnlyProfilePageView({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(user.username),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundImage: _getImage(user.profileImagePath),
            ),
            const SizedBox(height: 16),
            Text(
              user.username,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              user.description.isNotEmpty
                  ? user.description
                  : "No description provided.",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 32),
            _buildChipSection(
              title: "Favorite Games",
              items: user.favoriteGames,
            ),
            const SizedBox(height: 32),
            _buildChipSection(
              title: "Favorite Game Genres",
              items: user.favoriteGameGenres,
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  ImageProvider _getImage(String path) {
    if (path.isEmpty) {
      return const AssetImage('assets/images/default_avatar.png');
    } else if (path.startsWith('http')) {
      return NetworkImage(path);
    } else if (path.startsWith('assets/')) {
      return AssetImage(path);
    } else {
      return AssetImage('assets/images/default_avatar.png');
    }
  }

  Widget _buildChipSection({required String title, required List<String> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 8),
        items.isEmpty
            ? const Text("None")
            : Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: items.map((item) => Chip(label: Text(item))).toList(),
              ),
      ],
    );
  }
}
