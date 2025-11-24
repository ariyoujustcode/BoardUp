import 'package:flutter/material.dart';
import '../Presenters/edit_profile_presenter.dart';

class EditProfileView extends StatefulWidget {
  final EditProfilePresenter presenter;

  const EditProfileView({
    super.key,
    required this.presenter,
    required String title,
  });

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  late TextEditingController _usernameController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    final p = widget.presenter;

    _usernameController = TextEditingController(text: p.username);
    _descriptionController = TextEditingController(text: p.description);

    //Load games
    widget.presenter.loadAvailableGames();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _openGameSelectionSheet() {
    final presenter = widget.presenter;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, refreshSheet) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Select Favorite Games",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView(
                      children: presenter.allGames.map((game) {
                        final selected =
                            presenter.favoriteGames.contains(game.name);
                        return CheckboxListTile(
                          title: Text(game.name),
                          value: selected,
                          onChanged: (_) {
                            presenter.toggleFavoriteGame(game.name);
                            refreshSheet(() {});
                            setState(() {});
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Done"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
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
                onTap: () => presenter.chooseProfileAvatar(context),
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: presenter.profileImagePath.startsWith("http")
                      ? NetworkImage(presenter.profileImagePath)
                      : AssetImage(presenter.profileImagePath)
                          as ImageProvider,
                ),
              ),
            ),
            const SizedBox(height: 16),
            //Username
            const Text("Username",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
            const Text("Description",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
            const Text("Favorite Games",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: presenter.favoriteGames
                  .map((game) => Chip(
                        label: Text(game),
                        onDeleted: () {
                          setState(() {
                            presenter.toggleFavoriteGame(game);
                          });
                        },
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            //Game Selection
            ElevatedButton(
              onPressed: _openGameSelectionSheet,
              child: const Text("Select Favorite Games"),
            ),
            const SizedBox(height: 24),
            //Genres
            const Text("Favorite Genres",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  EditProfilePresenter.availableGenres.map((genre) {
                final selected = presenter.isGenreSelected(genre);
                return FilterChip(
                  label: Text(genre),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => presenter.toggleGenre(genre)),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => presenter.saveChanges(context),
              icon: const Icon(Icons.save),
              label: const Text("Save Changes"),
            ),
          ],
        ),
      ),
    );
  }
}
