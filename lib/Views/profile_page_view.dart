import 'dart:io';
import 'package:commit_crew_project/Views/events_page_view.dart';
import 'package:flutter/material.dart';
import '../Presenters/profile_page_presenter.dart';
import '../profile_page_repository.dart';
import '../Views/settings_page_view.dart';
import '../Presenters/events_page_presenter.dart';
import 'package:commit_crew_project/main.dart';

class ProfilePageView extends StatefulWidget {
  final String title; // Add this
  final Function(bool)? onThemeChanged; // Add this

  const ProfilePageView({
    super.key,
    required this.title, // Change to this.title
    this.onThemeChanged, // Change to this.onThemeChanged
  });

  @override
  State<ProfilePageView> createState() => _ProfilePageViewState();
}

class _ProfilePageViewState extends State<ProfilePageView> {
  late final ProfilePagePresenter _presenter;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _presenter = ProfilePagePresenter(
      onProfileUpdated: () => setState(() {}),
      repository: FirebaseProfilePageRepository(),
      eventsPresenter: EventsPresenter(),
    );
    _initializeProfile();
  }

  Future<void> _initializeProfile() async {
    setState(() => _isLoading = true);
    await _presenter.loadUserProfile();
    await _presenter.loadMyEvents();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_presenter.name),
        leading: IconButton(
          icon: const Icon(Icons.settings),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SettingsPageView(
                  onThemeChanged: widget.onThemeChanged,
                  title: '',
                ),
              ),
            );
            setState(() {});
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await _presenter.openEditProfile(context);
              await _initializeProfile(); //Refresh after edit
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _initializeProfile,
        child: Column(
          children: [
            //Scrollable content
            Expanded(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        //Profile Image
                        CircleAvatar(
                          radius: 60,
                          backgroundImage: _getProfileImage(
                            _presenter.profileImagePath,
                          ),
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
                        _buildChipSection(
                          context,
                          title: "Favorite Games",
                          items: _presenter.favoriteGames,
                          emptyText: "No games added yet.",
                        ),
                        const SizedBox(height: 32),
                        //Favorite Genres
                        _buildChipSection(
                          context,
                          title: "Favorite Board Game Genres",
                          items: _presenter.favoriteGameGenres,
                          emptyText: "No genres selected yet.",
                        ),
                        const SizedBox(height: 48),
                        //Events Created
                        _buildCreatedEventsSection(),
                        const SizedBox(height: 48),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            //Sign Out Button
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await _presenter.signOut(context);
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text("Sign Out"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.errorContainer,
                      foregroundColor: Theme.of(
                        context,
                      ).colorScheme.onErrorContainer,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider _getProfileImage(String? path) {
    if (path == null || path.isEmpty) {
      return const AssetImage('assets/images/default_avatar.png');
    } else if (path.startsWith('http')) {
      return NetworkImage(path);
    } else if (path.startsWith('assets/')) {
      return AssetImage(path);
    } else {
      return FileImage(File(path));
    }
  }

  Widget _buildChipSection(
    BuildContext context, {
    required String title,
    required List<String> items,
    required String emptyText,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final chipBackground = theme.brightness == Brightness.dark
        ? colorScheme.primaryContainer.withValues(alpha: 0.3)
        : colorScheme.primaryContainer;
    final chipTextColor = colorScheme.onPrimaryContainer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        items.isEmpty
            ? Text(
                emptyText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              )
            : Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: items
                    .map(
                      (item) => Chip(
                        label: Text(
                          item,
                          style: TextStyle(
                            color: chipTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        backgroundColor: chipBackground,
                        side: BorderSide(
                          color: colorScheme.secondary.withValues(alpha: 0.6),
                        ),
                        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    )
                    .toList(),
              ),
      ],
    );
  }

  Widget _buildCreatedEventsSection() {
    //TODO: Rearrange what information is shown and ensure events page opens to event you tap on or add edit/delete functionality here
    final events = _presenter.myEvents;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Events You Created",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        if (events.isEmpty)
          const Text(
            "You haven't created any events yet.",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          )
        else
          Column(
            children: events.map((event) {
              return Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      event.imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.image_not_supported),
                        );
                      },
                    ),
                  ),
                  title: Text(event.title),
                  subtitle: Text(
                    "${event.location}\n${event.date} at ${event.time}",
                  ),
                  isThreeLine: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EventsPageView(
                          title: event.title,
                          focusEventId: event.id,
                        ),
                      ),
                    );
                  },
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}
