import 'package:commit_crew_project/Models/search_bar_page_model.dart';

 class SearchPagePresenter {
  


  final SearchBarViewModel _Model = SearchBarViewModel(); 

  Future<List<EventsDataHolder>>  searchFirebaseForEvents(String SearchName) async{
    await _Model.searchFirebaseForEvents(); 
    _Model.sortEventsData(SearchName); 
    return _Model.eventList;
  } 


  Future<List<userDataHolder>> searchFirebaseForUsers(String SearchName) async{
    await _Model.searchFirebaseForUsers(); 
    _Model.sortUserData(SearchName); 
    return _Model.userList;

  }

  Future<List<GamesDataHolder>> searchFirebaseForGames(String SearchName) async{
    await _Model.getFirebaseDataGames(); 
    _Model.sortGamesData(SearchName); 
    return _Model.gamesList;
  }

  void changeCheckGames() {
    _Model.changeCheckGames();
  }

  void changeCheckUser() {
    _Model.changeCheckUserName();

  }

  void changeCheckEventsByDate() {
    _Model.changeCheckEventsByDate();
  }

  void changeCheckEventsByTitle() {
    _Model.changeCheckEventsByTitle();
  }










  
}