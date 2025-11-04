import 'package:flutter/material.dart';

import '../Models/game_model.dart';
import '../Presenters/my_games_presenter.dart';
import '../my_games_repository.dart';
import 'my_games_contract.dart';
import 'package:share_plus/share_plus.dart';

class MyGamesPage extends StatefulWidget {
  final String userId;
  final String title;

  const MyGamesPage({super.key, required this.userId, this.title = 'My Games'})
    : assert(userId != '', 'userId cannot be empty');

  @override
  State<MyGamesPage> createState() => _MyGamesPageState();
}

class _MyGamesPageState extends State<MyGamesPage> implements MyGamesView {
  late MyGamesPresenter _presenter;
  bool _isLoading = false;
  List<Game> _games = [];
  bool _showEmptyState = false;

  @override
  void initState() {
    super.initState();

    if (widget.userId.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You must be logged in to view your games.'),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.pop(context);
      });
      return;
    }

    _presenter = MyGamesPresenter(
      view: this,
      repository: FirebaseMyGamesRepository(),
      userId: widget.userId,
    );

    _presenter.loadGames();
  }

  // ==================== VIEW CONTRACT IMPLEMENTATION ====================

  @override
  void showLoading() {
    setState(() {
      _isLoading = true;
    });
  }

  @override
  void hideLoading() {
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void displayGames(List<Game> games) {
    setState(() {
      _games = games;
      _showEmptyState = false;
    });
  }

  @override
  void showEmptyState() {
    setState(() {
      _games = [];
      _showEmptyState = true;
    });
  }

  @override
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  void showGameRemoved(Game game) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${game.title} removed from your games'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _presenter.undoRemoveGame(game),
        ),
      ),
    );
  }

  @override
  void navigateToGameDetails(Game game) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildGameDetailsSheet(game),
    );
  }

  @override
  void navigateToAddGame() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _buildAddGameSheet(context);
      },
    );
  }

  @override
  void showGameOptions(Game game) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildGameOptionsSheet(game),
    );
  }

  // ==================== UI BUILD METHODS ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _showEmptyState
          ? _buildEmptyState()
          : _buildGamesList(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      title: const Text(
        'My Games',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: () => _presenter.onAddGameTapped(),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.casino_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No games yet!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start adding your favorite board games',
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _presenter.onAddGameTapped(),
            icon: const Icon(Icons.add),
            label: const Text('Browse Games'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGamesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_presenter.gameCount} Games',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _games.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildGameCard(_games[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGameCard(Game game) {
    final width = MediaQuery.of(context).size.width - 32;
    const height = 220.0;

    return GestureDetector(
      onTap: () => _presenter.onGameTapped(game),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(
                game.imageUrl ?? 'https://picsum.photos/400/220',
              ),
              fit: BoxFit.cover,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        game.genre ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      game.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildInfoChip(
                          Icons.person_outline,
                          '${game.minPlayers}-${game.maxPlayers}',
                        ),
                        const SizedBox(width: 12),
                        _buildInfoChip(Icons.fastfood, '${game.difficulty}'),
                        const SizedBox(width: 12),
                        _buildInfoChip(
                          Icons.schedule_outlined,
                          '${game.playTime} min',
                        ),
                        const SizedBox(width: 12),
                        _buildInfoChip(Icons.star, game.rating.toString()),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onPressed: () => _presenter.onGameOptionsPressed(game),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // Clickable game card
  Widget _buildGameDetailsSheet(Game game) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    game.genre ?? '',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                  Text(
                    game.difficulty ?? '',
                    style: TextStyle(fontSize: 16, color: Colors.red[600]),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Game details would go here',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Three dots
  Widget _buildGameOptionsSheet(Game game) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit'),
            onTap: () {
              Navigator.pop(context);
              _showEditGameSheet(context, game);
            },
          ),
          ListTile(
            leading: const Icon(Icons.share_outlined),
            title: const Text('Share'),
            onTap: () async {
              Navigator.pop(context);

              // ✅ New share_plus API
              final shareText =
                  '🎮 Check out my game: ${game.title}\n'
                  'Genre: ${game.genre ?? "Unknown"}\n'
                  'Players: ${game.minPlayers}-${game.maxPlayers}\n'
                  'Play Time: ${game.playTime} min';

              await SharePlus.instance.share(
                ShareParams(
                  text: shareText,
                  subject: 'Check out this game: ${game.title}',
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('Remove', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _presenter.removeGame(game);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _showEditGameSheet(BuildContext context, Game game) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildEditGameSheet(context, game),
    );
  }

  Widget _buildEditGameSheet(BuildContext context, Game game) {
    final _formKey = GlobalKey<FormState>();
    String title = game.title;
    String? genre = game.genre;
    String? imageUrl = game.imageUrl;
    String? difficulty = game.difficulty;
    int minPlayers = game.minPlayers;
    int maxPlayers = game.maxPlayers;
    int playTime = game.playTime;
    double rating = game.rating ?? 0;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 16,
        left: 24,
        right: 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'Edit Game',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Title
              TextFormField(
                initialValue: title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter a title' : null,
                onSaved: (value) => title = value!.trim(),
              ),
              // Genre
              TextFormField(
                initialValue: genre,
                decoration: const InputDecoration(labelText: 'Genre'),
                onSaved: (value) => genre = value!.trim(),
              ),

              // Image URL
              TextFormField(
                initialValue: imageUrl,
                decoration: const InputDecoration(labelText: 'Image URL'),
                onSaved: (value) => imageUrl = value!.trim(),
              ),
              TextFormField(
                initialValue: difficulty,
                decoration: const InputDecoration(labelText: 'Difficulty'),
                onSaved: (value) => difficulty = value!.trim(),
              ),
              // Min Players
              TextFormField(
                initialValue: minPlayers.toString(),
                decoration: const InputDecoration(labelText: 'Min Players'),
                keyboardType: TextInputType.number,
                onSaved: (value) =>
                    minPlayers = int.tryParse(value ?? '1') ?? 1,
              ),

              // Max Players
              TextFormField(
                initialValue: maxPlayers.toString(),
                decoration: const InputDecoration(labelText: 'Max Players'),
                keyboardType: TextInputType.number,
                onSaved: (value) =>
                    maxPlayers = int.tryParse(value ?? '4') ?? 4,
              ),

              // Play Time
              TextFormField(
                initialValue: playTime.toString(),
                decoration: const InputDecoration(labelText: 'Play Time (min)'),
                keyboardType: TextInputType.number,
                onSaved: (value) =>
                    playTime = int.tryParse(value ?? '30') ?? 30,
              ),

              // Rating
              TextFormField(
                initialValue: rating.toString(),
                decoration: const InputDecoration(labelText: 'Rating (0–10)'),
                keyboardType: TextInputType.number,
                onSaved: (value) => rating = double.tryParse(value ?? '0') ?? 0,
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        final updatedGame = game.copyWith(
                          title: title,
                          genre: genre,
                          imageUrl: imageUrl,
                          difficulty: difficulty,
                          minPlayers: minPlayers,
                          maxPlayers: maxPlayers,
                          playTime: playTime,
                          rating: rating,
                        );

                        Navigator.pop(context);

                        try {
                          await _presenter.repository.updateGameInCollection(
                            _presenter.userId,
                            updatedGame,
                          );
                          await _presenter.loadGames();
                        } catch (e) {
                          _presenter.view.showError(
                            'Failed to update game: $e',
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Save Changes'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddGameSheet(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    String id = '';
    String title = '';
    String? genre = '';
    String? imageUrl = '';
    String? difficulty = '';
    int minPlayers = 1;
    int maxPlayers = 4;
    int playTime = 30;
    double rating = 0;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 16,
        left: 24,
        right: 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'Add New Game',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Title
              TextFormField(
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter a title' : null,
                onSaved: (value) => title = value!.trim(),
              ),

              // Genre
              TextFormField(
                decoration: const InputDecoration(labelText: 'Genre'),
                onSaved: (value) => genre = value!.trim(),
              ),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Difficulty'),
                onSaved: (value) => genre = value!.trim(),
              ),

              // Image URL
              TextFormField(
                decoration: const InputDecoration(labelText: 'Image URL'),
                onSaved: (value) => imageUrl = value!.trim(),
              ),

              // Min Players
              TextFormField(
                decoration: const InputDecoration(labelText: 'Min Players'),
                keyboardType: TextInputType.number,
                onSaved: (value) =>
                    minPlayers = int.tryParse(value ?? '1') ?? 1,
              ),

              // Max Players
              TextFormField(
                decoration: const InputDecoration(labelText: 'Max Players'),
                keyboardType: TextInputType.number,
                onSaved: (value) =>
                    maxPlayers = int.tryParse(value ?? '4') ?? 4,
              ),

              // Play Time
              TextFormField(
                decoration: const InputDecoration(labelText: 'Play Time (min)'),
                keyboardType: TextInputType.number,
                onSaved: (value) =>
                    playTime = int.tryParse(value ?? '30') ?? 30,
              ),

              // Rating
              TextFormField(
                decoration: const InputDecoration(labelText: 'Rating (0–10)'),
                keyboardType: TextInputType.number,
                onSaved: (value) => rating = double.tryParse(value ?? '0') ?? 0,
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        final newGame = Game(
                          id: id,
                          title: title,
                          genre: genre ?? '',
                          imageUrl: imageUrl ?? '',
                          difficulty: difficulty ?? '',
                          minPlayers: minPlayers,
                          maxPlayers: maxPlayers,
                          playTime: playTime,
                          rating: rating,
                        );
                        Navigator.pop(context);
                        _presenter.addGame(newGame);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Add Game'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
