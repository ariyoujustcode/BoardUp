import 'package:flutter/material.dart';
import '../Presenters/edit_profile_presenter.dart';

class EditProfileView extends StatefulWidget {
  final EditProfilePresenter presenter;

  const EditProfileView({super.key, required this.presenter, required String title});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  late TextEditingController _descriptionController;
  late TextEditingController _gameController;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(
      text: widget.presenter.description,
    );
    _gameController = TextEditingController();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _gameController.dispose();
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
            const Text(
              "Favorite Games",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: presenter.favoriteGames
                  .map(
                    (game) => Chip(
                      label: Text(game),
                      onDeleted: () {
                        setState(() => presenter.removeGame(game));
                      },
                    ),
                  )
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
            ElevatedButton.icon(
              onPressed: () => presenter.saveChanges(context),
              icon: const Icon(Icons.save),
              label: const Text("Save Changes"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
