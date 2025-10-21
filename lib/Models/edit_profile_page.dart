import 'package:flutter/material.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required String title});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _descriptionController;
  late TextEditingController _gameController;
  late List<String> _games;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    _descriptionController =
        TextEditingController(text: args['description'] ?? '');
    _games = List<String>.from(args['games'] ?? []);
    _gameController = TextEditingController();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _gameController.dispose();
    super.dispose();
  }

  void _addGame() {
    final game = _gameController.text.trim();
    if (game.isNotEmpty && !_games.contains(game)) {
      setState(() {
        _games.add(game);
        _gameController.clear();
      });
    }
  }

  void _saveChanges() {
    Navigator.pop(context, {
      'description': _descriptionController.text.trim(),
      'games': _games,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveChanges,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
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
            ),
            const SizedBox(height: 24),

            const Text(
              "Favorite Games",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _games
                  .map((game) => Chip(
                        label: Text(game),
                        onDeleted: () => setState(() => _games.remove(game)),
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
                  onPressed: _addGame,
                  child: const Text("Add"),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(onPressed: _saveChanges,
                icon: const Icon(Icons.save),
                label: const Text("Save Changes"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontSize: 16))
            )
          ],
        ),
      ),
    );
  }
}
