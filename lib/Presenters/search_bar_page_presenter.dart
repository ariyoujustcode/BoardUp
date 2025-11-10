import 'package:commit_crew_project/Models/search_bar_page_model.dart';

 class SearchPagePresenter {



  final SearchBarViewModel _Model = SearchBarViewModel(); 


  // constructor
  SearchPagePresenter() {
    _Model.searchFirebaseForEvents(); 
    _Model.searchFirebaseForUsers(); 
    _Model.getFirebaseDataGames(); 
  }
  // methods to communicate for search data from firebase to the view
  Future<List<EventsDataHolder>>  searchFirebaseForEvents(String SearchName) async{
    _Model.sortEventsData(SearchName); 
    return _Model.eventList;
  } 


  Future<List<userDataHolder>> searchFirebaseForUsers(String SearchName) async{
    _Model.sortUserData(SearchName); 
    return _Model.userList;

  }

  Future<List<GamesDataHolder>> searchFirebaseForGames(String SearchName) async{
    _Model.sortGamesData(SearchName); 
    return _Model.gamesList;
  }
  // methods to change the check marks for the filter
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

  //methods to get the checkmark values for the filter

  bool returnGamesCheck () {
    return _Model.getGameTitleCheck();
  }
  bool returnEventNameCheck() {
    return _Model.getEventTitleCheck();
  }
  bool returnEventDateCheck() {
    return _Model.getEventDateCheck();
  }
  bool returnUserCheck() {
    return _Model.getUsernameCheck();
  }









  
}