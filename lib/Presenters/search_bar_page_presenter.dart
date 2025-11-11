import 'package:commit_crew_project/Models/search_bar_page_model.dart';

 class SearchPagePresenter {



  final SearchBarViewModel _Model = SearchBarViewModel(); 


  // constructor


  // methods to communicate for search data from firebase to the view

  Future<void> initLists() async{
    await _Model.searchFirebaseForEvents(); 
    await _Model.searchFirebaseForUsers(); 
    await _Model.getFirebaseDataGames();
  }

  List<EventsDataHolder>  searchFirebaseForEvents(String SearchName) {
    try {
      _Model.sortEventsData(SearchName); 
      return _Model.eventList;
    }
    catch(e) {
      print("Exception $e"); 
            return <EventsDataHolder>[];


    }
  } 


  List<userDataHolder> searchFirebaseForUsers(String SearchName) {
    
    try {
    _Model.sortUserData(SearchName); 
    return _Model.userList;
    }
    catch(e) {
      print("Exception $e"); 
      return <userDataHolder>[];
    }
  }

  List<GamesDataHolder> searchFirebaseForGames(String SearchName) {
    try{
    _Model.sortGamesData(SearchName); 
    return _Model.gamesList;
    }
    catch(e) {
      print("Exception $e");
      return <GamesDataHolder>[];
    
    }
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