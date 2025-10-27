import 'dart:io';
import 'package:flutter/material.dart';
import '../Presenters/profile_page_presenter.dart';
import '../profile_page_repository.dart';

//Profile Page View (works with or without Firebase)
class ProfilePageView extends StatefulWidget {
  const ProfilePageView({super.key, required String title});

  @override
  State<ProfilePageView> createState() => _ProfilePageViewState();
}

class _ProfilePageViewState extends State<ProfilePageView> {
  late final ProfilePagePresenter _presenter;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _presenter = ProfilePagePresenter(onProfileUpdated: () => setState((){}),
        repository: FirebaseProfilePageRepository(),
    );
    _initializeProfile();
  }

  Future<void> _initializeProfile() async {
    setState(() => _isLoading = true);
    await _presenter.loadUserProfile();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_presenter.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await _presenter.openEditProfile(context);
              await _initializeProfile(); //refresh after edit
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _initializeProfile,
        child: Center(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  //Profile Image
                  CircleAvatar(
                    radius: 60,
                    backgroundImage:
                        _presenter.profileImagePath != null &&
                                _presenter.profileImagePath!.isNotEmpty
                            ? _presenter.profileImagePath!.startsWith('http')
                                ? NetworkImage(_presenter.profileImagePath!)
                                : FileImage(File(_presenter.profileImagePath!))
                                    as ImageProvider
                            : const AssetImage('images/default_avatar.png'),
                  ),
                  const SizedBox(height: 16),

                  //Username
                  Text(
                    _presenter.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  //Email
                  Text(
                    _presenter.email,
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  //Description
                  Text(
                    _presenter.description.isNotEmpty
                        ? _presenter.description
                        : "No description provided.",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 32),

                  //Favorite Games
                  _buildSection("Favorite Games", _presenter.favoriteGames),
                  const SizedBox(height: 32),

                  //Favorite Genres
                  _buildSection(
                      "Favorite Genres", _presenter.favoriteGameGenres),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<String> items) {
    return Align(
      alignment: Alignment.center,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          items.isEmpty
              ? const Text("No items added yet.",
                  style: TextStyle(color: Colors.grey))
              : Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: items.map((e) => Chip(label: Text(e))).toList(),
                ),
        ],
      ),
    );
  }
}
