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
          SnackBar(
            content: const Text('You must be logged in to view your games.'),
            backgroundColor: Theme.of(context).colorScheme.error,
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
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.onError,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: Theme.of(context).colorScheme.onError),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  void showGameRemoved(Game game) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              color: Theme.of(context).colorScheme.onSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${game.title} removed from your collection',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSecondary,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Theme.of(context).colorScheme.onSecondary,
          onPressed: () => _presenter.undoRemoveGame(game),
        ),
      ),
    );
  }

  @override
  void navigateToGameDetails(Game game) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _buildGameDetailsSheet(game),
    );
  }

  @override
  void navigateToAddGame() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.background.withOpacity(0),
      builder: (context) => _buildAddGameSheet(context),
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
          ? _buildLoadingState()
          : _showEmptyState
          ? _buildEmptyState()
          : _buildGamesList(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      centerTitle: true,
      elevation: 0,
      title: Text(
        'My Games',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 8),
          child: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.add,
                color: Theme.of(context).colorScheme.onPrimary,
                size: 20,
              ),
            ),
            onPressed: () => _presenter.onAddGameTapped(),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading your games...',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(
                context,
              ).textTheme.bodyMedium?.color?.withOpacity(0.85),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.casino_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Games Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start building your collection by adding\nyour favorite board games',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(
                  context,
                ).textTheme.bodyMedium?.color?.withOpacity(0.9),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _presenter.onAddGameTapped(),
              icon: const Icon(Icons.add, size: 20),
              label: const Text(
                'Add Your First Game',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGamesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          color: Theme.of(context).colorScheme.surface,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${_presenter.gameCount} ${_presenter.gameCount == 1 ? 'Game' : 'Games'}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _games.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildGameCard(_games[index], isFirstGame: index == 0),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGameCard(Game game, {bool isFirstGame = false}) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Hero(
      tag: 'game-${game.id}',
      child: Material(
        color: Theme.of(context).colorScheme.background.withOpacity(0),
        child: InkWell(
          onTap: () => _presenter.onGameTapped(game),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            height: 240,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor.withOpacity(0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Background Image
                  Positioned.fill(
                    child: Image.network(
                      (game.imageUrl != null && game.imageUrl!.isNotEmpty)
                          ? game.imageUrl!
                          : 'https://source.unsplash.com/random/600x400',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint('Image load error: $error');
                        return Container(
                          color: colorScheme.primary,
                          child: Center(
                            child: Icon(
                              Icons.casino,
                              size: 48,
                              color: colorScheme.onPrimary.withOpacity(0.5),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Gradient Overlay
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Theme.of(
                              context,
                            ).colorScheme.background.withOpacity(0),
                            Theme.of(context).colorScheme.background
                                .withOpacity(isDark ? 0.3 : 0.4),
                            Theme.of(context).colorScheme.background
                                .withOpacity(isDark ? 0.75 : 0.85),
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Most Played Badge
                  if (isFirstGame)
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.secondary,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.secondary.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              color: colorScheme.onSecondary,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Most Played',
                              style: TextStyle(
                                color: colorScheme.onSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  // Options Button
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Material(
                      color: colorScheme.onSurface.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () => _presenter.onGameOptionsPressed(game),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            Icons.more_vert,
                            color: colorScheme.onSurface,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Game Info
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Genre Badge
                          if (game.genre != null && game.genre!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.onSurface.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: colorScheme.onSurface.withOpacity(
                                    0.14,
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                game.genre!,
                                style: TextStyle(
                                  color: colorScheme.onSurface,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          const SizedBox(height: 10),
                          // Title
                          Text(
                            game.title,
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          // Stats Row - Responsive
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isSmallScreen = constraints.maxWidth < 320;
                              return isSmallScreen
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildStatChip(
                                                Icons.people_outline,
                                                '${game.minPlayers}-${game.maxPlayers}',
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: _buildStatChip(
                                                Icons.schedule_outlined,
                                                '${game.playTime}m',
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            if (game.difficulty != null &&
                                                game
                                                    .difficulty!
                                                    .isNotEmpty) ...[
                                              Expanded(
                                                child: _buildStatChip(
                                                  Icons.trending_up,
                                                  game.difficulty!,
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                            ],
                                            Expanded(
                                              child: _buildStatChip(
                                                Icons.star,
                                                game.rating?.toStringAsFixed(
                                                      1,
                                                    ) ??
                                                    '0.0',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        _buildStatChip(
                                          Icons.people_outline,
                                          '${game.minPlayers}-${game.maxPlayers}',
                                        ),
                                        const SizedBox(width: 10),
                                        _buildStatChip(
                                          Icons.schedule_outlined,
                                          '${game.playTime}m',
                                        ),
                                        if (game.difficulty != null &&
                                            game.difficulty!.isNotEmpty) ...[
                                          const SizedBox(width: 10),
                                          _buildStatChip(
                                            Icons.trending_up,
                                            game.difficulty!,
                                          ),
                                        ],
                                        const SizedBox(width: 10),
                                        _buildStatChip(
                                          Icons.star,
                                          game.rating?.toStringAsFixed(1) ??
                                              '0.0',
                                        ),
                                      ],
                                    );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.onSurface, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameDetailsSheet(Game game) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle Bar
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Game Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      (game.imageUrl != null && game.imageUrl!.isNotEmpty)
                          ? game.imageUrl!
                          : 'https://source.unsplash.com/random/600x400',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Title
                  Text(
                    game.title,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Genre and Difficulty
                  Row(
                    children: [
                      if (game.genre != null && game.genre!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            game.genre!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                      if (game.difficulty != null &&
                          game.difficulty!.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.secondary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            game.difficulty!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Stats Grid
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailStatCard(
                          Icons.people_outline,
                          'Players',
                          '${game.minPlayers}-${game.maxPlayers}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDetailStatCard(
                          Icons.schedule_outlined,
                          'Duration',
                          '${game.playTime} min',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailStatCard(
                          Icons.star,
                          'Rating',
                          game.rating?.toStringAsFixed(1) ?? 'N/A',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDetailStatCard(
                          Icons.trending_up,
                          'Difficulty',
                          game.difficulty ?? 'N/A',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _showEditGameSheet(context, game);
                          },
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            Navigator.pop(context);
                            final shareText =
                                '🎮 Check out ${game.title}!\n'
                                'Genre: ${game.genre ?? "Unknown"}\n'
                                'Players: ${game.minPlayers}-${game.maxPlayers}\n'
                                'Duration: ${game.playTime} min';
                            await SharePlus.instance.share(
                              ShareParams(
                                text: shareText,
                                subject: 'Check out this game: ${game.title}',
                              ),
                            );
                          },
                          icon: const Icon(Icons.share_outlined, size: 18),
                          label: const Text('Share'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailStatCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(
                context,
              ).textTheme.bodySmall?.color?.withOpacity(0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameOptionsSheet(Game game) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.edit_outlined,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
              ),
              title: const Text(
                'Edit',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(context);
                _showEditGameSheet(context, game);
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.secondary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.share_outlined,
                  color: Theme.of(context).colorScheme.secondary,
                  size: 20,
                ),
              ),
              title: const Text(
                'Share',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () async {
                Navigator.pop(context);
                final shareText =
                    '🎮 Check out ${game.title}!\n'
                    'Genre: ${game.genre ?? "Unknown"}\n'
                    'Players: ${game.minPlayers}-${game.maxPlayers}\n'
                    'Duration: ${game.playTime} min';
                await SharePlus.instance.share(
                  ShareParams(
                    text: shareText,
                    subject: 'Check out this game: ${game.title}',
                  ),
                );
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                  size: 20,
                ),
              ),
              title: Text(
                'Remove',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _presenter.removeGame(game);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditGameSheet(BuildContext context, Game game) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _buildEditGameSheet(context, game),
    );
  }

  Widget _buildEditGameSheet(BuildContext context, Game game) {
    final formKey = GlobalKey<FormState>();
    String title = game.title;
    String? genre = game.genre;
    String? imageUrl = game.imageUrl;
    String? difficulty = game.difficulty;
    int minPlayers = game.minPlayers;
    int maxPlayers = game.maxPlayers;
    int playTime = game.playTime;
    double rating = game.rating ?? 0;

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 16,
        left: 24,
        right: 24,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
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
                    color: Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Center(
                child: Text(
                  'Edit Game',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildFormField(
                label: 'Title',
                initialValue: title,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter a title' : null,
                onSaved: (value) => title = value!.trim(),
              ),
              _buildFormField(
                label: 'Genre',
                initialValue: genre,
                onSaved: (value) => genre = value!.trim(),
              ),
              _buildFormField(
                label: 'Image URL',
                initialValue: imageUrl,
                onSaved: (value) => imageUrl = value!.trim(),
              ),
              _buildFormField(
                label: 'Difficulty',
                initialValue: difficulty,
                onSaved: (value) => difficulty = value!.trim(),
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildFormField(
                      label: 'Min Players',
                      initialValue: minPlayers.toString(),
                      keyboardType: TextInputType.number,
                      onSaved: (value) =>
                          minPlayers = int.tryParse(value ?? '1') ?? 1,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFormField(
                      label: 'Max Players',
                      initialValue: maxPlayers.toString(),
                      keyboardType: TextInputType.number,
                      onSaved: (value) =>
                          maxPlayers = int.tryParse(value ?? '4') ?? 4,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildFormField(
                      label: 'Play Time (min)',
                      initialValue: playTime.toString(),
                      keyboardType: TextInputType.number,
                      onSaved: (value) =>
                          playTime = int.tryParse(value ?? '30') ?? 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFormField(
                      label: 'Rating (0-10)',
                      initialValue: rating.toString(),
                      keyboardType: TextInputType.number,
                      onSaved: (value) =>
                          rating = double.tryParse(value ?? '0') ?? 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        formKey.currentState!.save();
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
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      elevation: 0,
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
    final formKey = GlobalKey<FormState>();
    String title = '';
    String? genre = '';
    String? imageUrl = '';
    String? difficulty = '';
    int minPlayers = 1;
    int maxPlayers = 4;
    int playTime = 30;
    double rating = 0;

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 16,
        left: 24,
        right: 24,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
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
                    color: Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Center(
                child: Text(
                  'Add New Game',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildFormField(
                label: 'Title',
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter a title' : null,
                onSaved: (value) => title = value!.trim(),
              ),
              _buildFormField(
                label: 'Genre',
                onSaved: (value) => genre = value!.trim(),
              ),
              _buildFormField(
                label: 'Image URL',
                onSaved: (value) => imageUrl = value!.trim(),
              ),
              _buildFormField(
                label: 'Difficulty',
                onSaved: (value) => difficulty = value!.trim(),
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildFormField(
                      label: 'Min Players',
                      keyboardType: TextInputType.number,
                      onSaved: (value) =>
                          minPlayers = int.tryParse(value ?? '1') ?? 1,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFormField(
                      label: 'Max Players',
                      keyboardType: TextInputType.number,
                      onSaved: (value) =>
                          maxPlayers = int.tryParse(value ?? '4') ?? 4,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildFormField(
                      label: 'Play Time (min)',
                      keyboardType: TextInputType.number,
                      onSaved: (value) =>
                          playTime = int.tryParse(value ?? '30') ?? 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFormField(
                      label: 'Rating (0-10)',
                      keyboardType: TextInputType.number,
                      onSaved: (value) =>
                          rating = double.tryParse(value ?? '0') ?? 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        formKey.currentState!.save();
                        final newGame = Game(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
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
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      elevation: 0,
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

  Widget _buildFormField({
    required String label,
    String? initialValue,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    required void Function(String?) onSaved,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        initialValue: initialValue,
        keyboardType: keyboardType,
        validator: validator,
        onSaved: onSaved,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Theme.of(
              context,
            ).textTheme.bodySmall?.color?.withOpacity(0.9),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          filled: true,
          fillColor: isDark ? colorScheme.surfaceVariant : colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Theme.of(context).dividerColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colorScheme.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colorScheme.error, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}
