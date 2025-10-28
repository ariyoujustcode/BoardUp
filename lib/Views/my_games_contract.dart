import '../Models/game_model.dart';

abstract class MyGamesView {
  void showLoading();
  void hideLoading();
  void displayGames(List<Game> games);
  void showEmptyState();
  void showError(String message);
  void showGameRemoved(Game game);
  void navigateToGameDetails(Game game);
  void navigateToAddGame();
  void showGameOptions(Game game);
}
