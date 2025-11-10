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
      final collectionRef = FirebaseFirestore.instance.collection('games', );

      final querySnapshot = await collectionRef.get(); 

      print('query snapshot refrence: ${querySnapshot.docs.length}'); 
      eventList = querySnapshot.docs.map((doc) {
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
      final collectionRef = FirebaseFirestore.instance.collection('games', );

      final querySnapshot = await collectionRef.get(); 

      print('query snapshot refrence: ${querySnapshot.docs.length}'); 
      userList = querySnapshot.docs.map((doc) {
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
      
      final collectionRef = FirebaseFirestore.instance.collection('games', );
      
      final querySnapshot = await collectionRef.get(); 

      print('query snapshot refrence: ${querySnapshot.docs.length}'); 
      gamesList = querySnapshot.docs.map((doc) {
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
    for(GamesDataHolder dataHolder in gamesList) {
        if(gamesCheck == true) {
          if(SearchName == '' || SearchName.empty) {

            continue; 
          }
          else if(dataHolder.getName().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else {
            gamesList.remove(dataHolder);
          }
        }
        else if(gamesCheck == false && eventsDateCheck == false && eventsTitleCheck == false && userNameCheck == false) {
          if(SearchName == '' || SearchName.empty) {

            continue; 
          }
          else if(dataHolder.getName().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else {
            gamesList.remove(dataHolder);
          }
        }
        else{
          gamesList.remove(dataHolder);
        }
      }
  }

void sortUserData(SearchName) {
    for(userDataHolder dataHolder in userList) {
        if(userNameCheck == true) {
          if(SearchName == '' || SearchName.empty) {

            continue; 
          }
          else if(dataHolder.getName().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else {
            gamesList.remove(dataHolder);
          }
        }
        else if(gamesCheck == false && eventsDateCheck == false && eventsTitleCheck == false && userNameCheck == false) {
          if(SearchName == '' || SearchName.empty) {

            continue; 
          }
          else if(dataHolder.getName().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else {
            gamesList.remove(dataHolder);
          }
        }
        else{
          gamesList.remove(dataHolder);
        }
      }
  }



void sortEventsData(SearchName) {
    for(EventsDataHolder dataHolder in eventList) {
        if(eventsDateCheck == true) {
          if(SearchName == '' || SearchName.empty) {

            continue; 
          }
          else if(dataHolder.getDate().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else {
            eventList.remove(dataHolder); 
          }
        }
        if(eventsTitleCheck == true) {
          if(SearchName == '' || SearchName.empty) {

            continue; 
          }
          if(dataHolder.getTitle().toLowerCase() == SearchName.toLowerCase()) {
            continue;
          }
          else{
            eventList.remove(dataHolder); 
          }
        }
        if(gamesCheck == false && eventsDateCheck == false && eventsTitleCheck == false && userNameCheck == false) {
          if(SearchName == '' || SearchName.empty) {

            continue; 
          }
          else if(dataHolder.getDate().toLowerCase() == SearchName.toLowerCase() ) {
            continue; 
          }
          else if(dataHolder.getTitle().toLowerCase() == SearchName.toLowerCase()) {
            continue;
          }
          
          else {
            eventList.remove(dataHolder); 
          }
        }
        else if(eventsTitleCheck == false && eventsDateCheck == false) {
          eventList.remove(dataHolder);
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
