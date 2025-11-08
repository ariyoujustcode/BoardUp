import 'package:commit_crew_project/Models/search_bar_page_model.dart';

 class SearchPagePresenter {

  late final SearchBarViewModel _view; 

  List<EventsDataHolder> searchFirebaseForEvents(String SearchName) {
    
  } 


  List<userDataHolder> searchFirebaseForUsers(String SearchName) {


  }

  List<GamesDataHolder> searchFirebaseForGames(String SearchName) {
    
  }

  void changeCheckGames() {
    _view.changeCheckGames();
  }

  void changeCheckUser() {
    _view.changeCheckUserName();

  }

  void changeCheckEventsByDate() {
    _view.changeCheckEventsByDate();
  }

  void changeCheckEventsByTitle() {
    _view.changeCheckEventsByTitle();
  }










  
}