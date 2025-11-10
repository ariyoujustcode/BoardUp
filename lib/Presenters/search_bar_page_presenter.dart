import 'package:commit_crew_project/Models/search_bar_page_model.dart';

 class SearchPagePresenter {

  late final SearchBarViewModel _view; 

  Future<List<EventsDataHolder>>  searchFirebaseForEvents(String SearchName) async{
    await _view.searchFirebaseForEvents(); 
    _view.sortEventsData(SearchName); 
    return _view.eventList;
  } 


  Future<List<userDataHolder>> searchFirebaseForUsers(String SearchName) async{
    await _view.searchFirebaseForUsers(); 
    _view.sortUserData(SearchName); 
    return _view.userList;

  }

  Future<List<GamesDataHolder>> searchFirebaseForGames(String SearchName) async{
    await _view.getFirebaseDataGames(); 
    _view.sortGamesData(SearchName); 
    return _view.gamesList;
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