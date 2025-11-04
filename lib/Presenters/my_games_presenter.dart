import '../Models/game_model.dart';
import '../Views/my_games_contract.dart';
import '../my_games_repository.dart';

class MyGamesPresenter {
  final MyGamesView view;
  final MyGamesRepository repository;
  final String userId;

  List<Game> _games = [];

  MyGamesPresenter({
    required this.view,
    required this.repository,
    required this.userId,
  });

  Future<void> loadGames() async {
    view.showLoading();
    try {
      _games = await repository.fetchUserGames(userId);
      view.hideLoading();

      if (_games.isEmpty) {
        view.showEmptyState();
      } else {
        view.displayGames(_games);
      }
    } catch (e) {
      view.hideLoading();
      view.showError('Failed to load games: ${e.toString()}');
    }
  }

  void onGameTapped(Game game) {
    view.navigateToGameDetails(game);
  }

  void onGameOptionsPressed(Game game) {
    view.showGameOptions(game);
  }

  void onAddGameTapped() {
    view.navigateToAddGame();
  }

  Future<void> addGame(Game game) async {
    try {
      view.showLoading();
      await repository.addGameToCollection(userId, game);
      await loadGames(); // ✅ now this works
    } catch (e) {
      view.showError('Failed to add game: $e');
    } finally {
      view.hideLoading();
    }
  }

  Future<void> removeGame(Game game) async {
    try {
      await repository.removeGameFromCollection(userId, game.id);
      _games.remove(game);

      if (_games.isEmpty) {
        view.showEmptyState();
      } else {
        view.displayGames(_games);
      }

      view.showGameRemoved(game);
    } catch (e) {
      view.showError('Failed to remove game: ${e.toString()}');
    }
  }

  // Updated to pass full Game object
  Future<void> undoRemoveGame(Game game) async {
    try {
      await repository.addGameToCollection(userId, game);
      _games.add(game);
      view.displayGames(_games);
    } catch (e) {
      view.showError('Failed to undo: ${e.toString()}');
    }
  }

  void onSortTapped() {
    // Implement sorting logic
    // Could show a dialog with sort options
  }

  int get gameCount => _games.length;
}
