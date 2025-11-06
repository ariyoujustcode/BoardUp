import 'dart:core';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../Presenters/search_bar_page_presenter.dart';

class EventsDataHolder {

    //variables for Events
    late final String creatorID; 
    late final String date; 
    late final String description; 
    late final String imageURL; 
    late final String location;
    late final String subtitle;
    late final String time; 
    late final String title; 

  


    //constructors 

    EventsDataHolder(String _creatorId, String _date, String _description, 
      String _imageURL, String _location, String _subtitle, String _time, String _title  ) {

      creatorID = _creatorId ; 
      date = _date; 
      description = _description; 
      imageURL = _imageURL; 
      location = _location;
      subtitle = _subtitle;
      time = _time; 
      title = _title; 

    }
    //getters 
    String getCreatorID() { 
      return creatorID; 
    }

    String getDate() { 
      return date; 
    }
    String getDescription() { 
      return description; 
    }
    String getimageURL() { 
      return imageURL; 
    }
    String getLocation() { 
      return location; 
    }
    String getSubtitle() { 
      return subtitle; 
    }
    String getTime() { 
      return time; 
    }
    String getTitle() { 
      return title; 
    }



}


class GamesDataHolder {
  // variables for Games
  late final String description; 
  late final String name; 

  // constructors
  GamesDataHolder({required String description, required String name});

  // getters 
  String getDescription() {
    return description;
  }

  String getName() {
    return name;
  }

}


class userDataHolder {
  // variables
  late final String name; 
  late final String profileImagePath; 

  //constructors
  userDataHolder(String _name, String _profileImagePath) {
    name = _name;
    profileImagePath = _profileImagePath;
  }
  // getters
  String getName() {
    return name;
  }
  String getProfileImagePath() {
    return profileImagePath;
  }

}




class SearchBarViewModel {
//bools for the filter checkboxes

late bool gamesCheck; 
late bool eventsGameCheck; 
late bool userNameCheck; 
late bool eventsTitleCheck; 
late bool gamesByGenreCheck; 
late List<GamesDataHolder> gamesSearchList;


//constructors

SearchBarViewModel(){
  
  
  gamesCheck = false;
  eventsGameCheck = false;
  userNameCheck = false; 
  eventsTitleCheck = false;

  


}


  //methods to search for the data
  Future List<EventsDataHolder> searchFirebaseForEvents(String SearchName) async {
    
  } 


  Future List<userDataHolder> searchFirebaseForUsers(String SearchName) async{


  }

  Future<List<GamesDataHolder>> searchFirebaseForGames(String SearchName) async{
    try { 
      final collectionRef = FirebaseFirestore.instance.collection('games', );

      final querySnapshot = await collectionRef.get(); 

      print('query snapshot refrence: ${querySnapshot.docs.length}')
      final GamesList = querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return GamesDataHolder(
          
          description: data['games']?.toString() ?? '', 
        
          name: data['name']?.toString() ?? '', 
           
        ); 
        

      }).toList();

      for(GamesDataHolder dataHolder in GamesList) {
        if(gamesCheck == true) {
          if(dataHolder.getDescription().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else {
            GamesList.remove(dataHolder);
          }
        }
      }

      return GamesList;

    }
    catch(e) {
      print('Error getting Games List: $e');
      
       
    }

    return <GamesDataHolder>[];
    
  }
  //methods to change the filter options
  void changeCheckGames() {
    if(gamesCheck == true) {
      gamesCheck = false;
    }
    else {
      gamesCheck = true; 
    }
  }

  void changeCheckUserName() {
    if(userNameCheck == true) {
      userNameCheck = false;
    }
    else {
      userNameCheck = true; 
    }
  }

 
  void changeCheckEventsByGame() {
    if(eventsGameCheck == true) {
      eventsGameCheck = false;
    }
    else {
      eventsGameCheck = true; 
    }
  }


  void changeCheckEventsByTitle() {
    if(eventsTitleCheck == true) {
      eventsTitleCheck = false;
    }
    else {
      eventsTitleCheck = true; 
    }
  }



}
