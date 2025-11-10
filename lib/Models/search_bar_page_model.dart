import 'dart:core';
import 'package:commit_crew_project/Models/event_model.dart';
import 'package:flutter/material.dart';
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

    EventsDataHolder({required String creatorID, required String date, required String description, 
      required String imageURL, required String location, required String subtitle, required String time, required String title  });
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
  userDataHolder({required String name, required String profileImagePath});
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
  late bool eventsDateCheck; 
  late bool userNameCheck; 
  late bool eventsTitleCheck; 
  late final List<GamesDataHolder> gamesList;
  late final List<userDataHolder> userList;
  late final List<EventsDataHolder> eventList;
  late final List<GamesDataHolder> sortedGamesList;
  late final List<userDataHolder> sortedUserList;
  late final List<EventsDataHolder> SortedEventList;
  



  //constructors

  SearchBarViewModel(){
  
  
    gamesCheck = false;
    eventsDateCheck = false;
    userNameCheck = false; 
    eventsTitleCheck = false;

  


  }


  




  //methods to get the data from firebase
  Future <void> searchFirebaseForEvents() async {
    try { 
      final collectionRefEvents = FirebaseFirestore.instance.collection('events', );

      final querySnapshotEvents = await collectionRefEvents.get(); 

      print('query snapshot refrence: ${querySnapshotEvents.docs.length}'); 
      eventList = querySnapshotEvents.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return EventsDataHolder(
          
          creatorID: data['creatorId']?.toString() ?? '', 
          date: data['date']?.toString() ?? '', 
          description: data['description']?.toString() ?? '', 
          imageURL: data['imageUrl']?.toString() ?? '', 
          location: data['location']?.toString() ?? '', 
          subtitle: data['subtitle']?.toString() ?? '', 
          time: data['time']?.toString() ?? '', 
          title: data['title']?.toString() ?? '', 
        ); 
        

      }).toList();
    }
    catch(e) {
      print('Error getting Games List: $e');
      
       
    }
    
  } 


  Future <void> searchFirebaseForUsers() async{
    try { 
      final collectionRefUsers = FirebaseFirestore.instance.collection('users', );

      final querySnapshotUsers = await collectionRefUsers.get(); 

      print('query snapshot refrence: ${querySnapshotUsers.docs.length}'); 
      userList = querySnapshotUsers.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return userDataHolder(
          
          profileImagePath: data['profileImagePath']?.toString() ?? '', 
        
          name: data['username']?.toString() ?? '', 
           
        ); 
        

      }).toList();
    }
    catch(e) {
      print('Error getting Games List: $e');
      
       
    }
    

  }

  Future<void> getFirebaseDataGames() async{
    try { 
      
      final collectionRefGames = FirebaseFirestore.instance.collection('games');
      
      final querySnapshotGames = await collectionRefGames.get(); 

      print('query snapshot refrence: ${querySnapshotGames.docs.length}'); 
      gamesList = querySnapshotGames.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return GamesDataHolder(
          
          description: data['games']?.toString() ?? '', 
        
          name: data['name']?.toString() ?? '', 
           
        ); 
        

      }).toList();
    }
    catch(e) {
      print('Error getting Games List: $e');
      
       
    }
    
  }

  // methods for sorting through based on the searched name. 

  void sortGamesData(SearchName) {
    sortedGamesList = gamesList; 
    for(GamesDataHolder dataHolder in sortedGamesList) {
        if(gamesCheck == true) {
          if(SearchName == '' ) {

            continue; 
          }
          else if(dataHolder.getName().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else {
            sortedGamesList.remove(dataHolder);
          }
        }
        else if(gamesCheck == false && eventsDateCheck == false && eventsTitleCheck == false && userNameCheck == false) {
          if(SearchName == '' ) {

            continue; 
          }
          else if(dataHolder.getName().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else {
            sortedGamesList.remove(dataHolder);
          }
        }
        else{
          sortedGamesList.remove(dataHolder);
        }
      }
  }

  void sortUserData(SearchName) {
    sortedUserList = userList;
    for(userDataHolder dataHolder in sortedUserList) {
        if(userNameCheck == true) {
          if(SearchName == '') {

            continue; 
          }
          else if(dataHolder.getName().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else {
            sortedUserList.remove(dataHolder);
          }
        }
        else if(gamesCheck == false && eventsDateCheck == false && eventsTitleCheck == false && userNameCheck == false) {
          if(SearchName == '') {

            continue; 
          }
          else if(dataHolder.getName().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else {
            sortedUserList.remove(dataHolder);
          }
        }
        else{
          sortedUserList.remove(dataHolder);
        }
      }
  }



void sortEventsData(SearchName) {
  SortedEventList = eventList; 

    for(EventsDataHolder dataHolder in SortedEventList) {
        if(eventsDateCheck == true) {
          if(SearchName == '' ) {

            continue; 
          }
          else if(dataHolder.getDate().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else {
            SortedEventList.remove(dataHolder); 
          }
        }
        if(eventsTitleCheck == true) {
          if(SearchName == '') {

            continue; 
          }
          if(dataHolder.getTitle().toLowerCase() == SearchName.toLowerCase()) {
            continue;
          }
          else{
            SortedEventList.remove(dataHolder); 
          }
        }
        if(gamesCheck == false && eventsDateCheck == false && eventsTitleCheck == false && userNameCheck == false) {
          if(SearchName == '') {

            continue; 
          }
          else if(dataHolder.getDate().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else if(dataHolder.getTitle().toLowerCase() == SearchName.toLowerCase()) {
            continue;
          }
          
          else {
            SortedEventList.remove(dataHolder); 
          }
        }
        else if(eventsTitleCheck == false && eventsDateCheck == false) {
          SortedEventList.remove(dataHolder);
        }
      }
  }

  // getters for the data found from firebase

  List<GamesDataHolder> returnSortedGamesList() {
    return gamesList.cast<GamesDataHolder>();
  }

  List<userDataHolder> returnSortedUserList() {
    return userList.cast<userDataHolder>();
  }

  List<EventsDataHolder> returnSortedEventsList() {
    return eventList.cast<EventsDataHolder>();
  }

  //getters for true false values for filter

  bool getEventTitleCheck() {
    return eventsTitleCheck;
  }
  bool getEventDateCheck() {
    return eventsDateCheck; 
  }
  bool getUsernameCheck() {
    return userNameCheck; 
  }
  bool getGameTitleCheck() {
    return gamesCheck; 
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

 
  void changeCheckEventsByDate() {
    if(eventsDateCheck == true) {
      eventsDateCheck = false;
    }
    else {
      eventsDateCheck = true; 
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
