import 'dart:io';
import 'package:flutter/material.dart';
import '../Presenters/edit_profile_presenter.dart';

class EditProfileView extends StatefulWidget {
  final EditProfilePresenter presenter;

  const EditProfileView({super.key, required this.presenter});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  late TextEditingController _usernameController;
  late TextEditingController _descriptionController;
  late TextEditingController _gameController;
  late TextEditingController _genreController;

  @override
  void initState() {
    super.initState();
    final p = widget.presenter;
    _usernameController = TextEditingController(text: p.username);
    _descriptionController = TextEditingController(text: p.description);
    _gameController = TextEditingController();
    _genreController = TextEditingController();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _descriptionController.dispose();
    _gameController.dispose();
    _genreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final presenter = widget.presenter;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () => presenter.saveChanges(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            //Profile Image
            Center(
              child: GestureDetector(
                onTap: () => presenter.pickProfileImage(context),
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: presenter.profileImagePath.isNotEmpty
                      ? FileImage(File(presenter.profileImagePath))
                      : const AssetImage('images/default_avatar.png')
                          as ImageProvider,
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: CircleAvatar(
                      backgroundColor: Colors.blueAccent,
                      radius: 16,
                      child: const Icon(Icons.camera_alt,
                          size: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            //Username
            const Text(
              "Username",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Enter your username",
              ),
              onChanged: presenter.updateUsername,
            ),
            const SizedBox(height: 24),
            //Description
            const Text(
              "Description",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Write a short description...",
              ),
              onChanged: presenter.updateDescription,
            ),
            const SizedBox(height: 24),
            //Favorite Games
            const Text(
              "Favorite Games",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: presenter.favoriteGames
                  .map((game) => Chip(
                        label: Text(game),
                        onDeleted: () {
                          setState(() => presenter.removeGame(game));
                        },
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _gameController,
                    decoration: const InputDecoration(
                      hintText: "Add a new game...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      presenter.addGame(_gameController.text);
                      _gameController.clear();
                    });
                  },
                  child: const Text("Add"),
                ),
              ],
            ),
            const SizedBox(height: 24),
            //Favorite Genres
            const Text(
              "Favorite Genres",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: presenter.favoriteGenres
                  .map((genre) => Chip(
                        label: Text(genre),
                        onDeleted: () {
                          setState(() => presenter.removeGenre(genre));
                        },
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _genreController,
                    decoration: const InputDecoration(
                      hintText: "Add a new genre...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      presenter.addGenre(_genreController.text);
                      _genreController.clear();
                    });
                  },
                  child: const Text("Add"),
                ),
              ],
            ),
            const SizedBox(height: 32),
            //Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => presenter.saveChanges(context),
                icon: const Icon(Icons.save),
                label: const Text("Save Changes"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
