import 'dart:core';
import 'package:commit_crew_project/Models/event_model.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../Presenters/search_bar_page_presenter.dart';

class EventsDataHolder {
  //variables for Events
  late String creatorID;
  late String date;
  late String description;
  late String imageURL;
  late String location;
  late String subtitle;
  late String time;
  late String title;
  late double rating = 0;

  //constructors

  EventsDataHolder({
    required this.creatorID,
    required this.date,
    required this.description,
    required this.imageURL,
    required this.location,
    required this.subtitle,
    required this.time,
    required this.title,
  });

  //methods
  void findRatingOfReletivity(
    String searchedName,
    bool dateCheck,
    bool titleCheck,
  ) {
    int numOfLettersCorrelatingTitle = 0;
    int numOfLettersCorrelatingDate = 0;
    if (searchedName == '' || title.isEmpty && date.isEmpty) {
      rating = 0;
    } else if (title.isNotEmpty && date.isNotEmpty) {
      for (int i = 0; i < searchedName.length; i++) {
        if (i < title.length) {
          if (title[i].toLowerCase() == searchedName[i].toLowerCase() && titleCheck) {
            numOfLettersCorrelatingTitle++;
          }
        }
        if (i < date.length) {
          if (date[i].toLowerCase() == searchedName[i].toLowerCase() && dateCheck) {
            numOfLettersCorrelatingDate++;
          }
        }
      }
      if (numOfLettersCorrelatingDate >= numOfLettersCorrelatingTitle) {
        rating = numOfLettersCorrelatingDate / title.length;
      } else {
        rating = numOfLettersCorrelatingTitle / title.length;
      }
    } else if (title.isEmpty) {
      for (int i = 0; i < searchedName.length; i++) {
        if (i < date.length && (dateCheck)) {
          if (date[i].toLowerCase() == searchedName[i].toLowerCase()) {
            numOfLettersCorrelatingDate++;
          }
        }
      }
      rating = numOfLettersCorrelatingDate / title.length;
    } else if (date.isEmpty) {
      for (int i = 0; i < searchedName.length; i++) {
        if (i < title.length && (titleCheck)) {
          if (title[i].toLowerCase() == searchedName[i].toLowerCase()) {
            numOfLettersCorrelatingDate++;
          }
        }
      }
      rating = numOfLettersCorrelatingTitle / title.length;
    }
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
    if (imageURL == '') {
      return ("https://upload.wikimedia.org/wikipedia/commons/1/14/No_Image_Available.jpg");
    } else {
      return imageURL;
    }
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

  double getRating() {
    return rating;
  }
}

class GamesDataHolder {
  // variables for Games
  late String description;
  late String name;
  late double rating = 0;

  // constructors
  GamesDataHolder({required this.description, required this.name});

  //methods

  void findRatingOfReletivity(String searchedName) {
    int numOfLettersCorrelating = 0;
    for (int i = 0; i < searchedName.length; i++) {
      if (i < name.length) {
        if (name[i].toLowerCase() == searchedName[i].toLowerCase()) {
          numOfLettersCorrelating++;
        }
      }
    }
    rating = numOfLettersCorrelating / name.length;
  }

  // getters
  String getDescription() {
    return description;
  }

  String getName() {
    return name;
  }

  double getRating() {
    return rating;
  }
}

class userDataHolder {
  // variables
  late String userId;
  late String name;
  late String profileImagePath;
  late double rating = 0;

  //constructors
  userDataHolder({required this.name, required this.profileImagePath, required this.userId});

  //Methods

  void findRatingOfReletivity(String searchedName) {
    int numOfLettersCorrelating = 0;
    if (searchedName == '' || name.isEmpty) {
      rating = 0;
    } else {
      for (int i = 0; i < searchedName.length; i++) {
        if (i < name.length) {
          if (name[i].toLowerCase() == searchedName[i].toLowerCase()) {
            numOfLettersCorrelating++;
          }
        }
      }
      rating = numOfLettersCorrelating / name.length;
    }
  }

  // getters
  String getName() {
    return name;
  }

  String getProfileImagePath() {
    if (profileImagePath == '') {
      return ("assets/images/default_avatar.png");
    } else {
      return profileImagePath;
    }
  }

  double getRating() {
    return rating;
  }
}

class SearchBarViewModel {
  //bools for the filter checkboxes

  late bool gamesCheck;
  late bool eventsDateCheck;
  late bool userNameCheck;
  late bool eventsTitleCheck;
  late List<GamesDataHolder> gamesList = [];
  late List<userDataHolder> userList = [];
  late List<EventsDataHolder> eventList = [];
  late List<GamesDataHolder> sortedGamesList = [];
  late List<userDataHolder> sortedUserList = [];
  late List<EventsDataHolder> SortedEventList = [];

  //constructors

  SearchBarViewModel() {
    gamesCheck = false;
    eventsDateCheck = false;
    userNameCheck = false;
    eventsTitleCheck = false;
  }

  //methods to get the data from firebase
  Future<void> searchFirebaseForEvents() async {
    try {
      final collectionRefEvents = FirebaseFirestore.instance.collection(
        'events',
      );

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
    } catch (e) {
      print('Error getting Games List: $e');
    }
  }

  Future<void> searchFirebaseForUsers() async {
    try {
      final collectionRefUsers = FirebaseFirestore.instance.collection('users');

      final querySnapshotUsers = await collectionRefUsers.get();

      print('query snapshot refrence: ${querySnapshotUsers.docs.length}');
      userList = querySnapshotUsers.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return userDataHolder(
            userId: doc.id,
          profileImagePath: data['profileImagePath']?.toString() ?? '',

          name: data['username']?.toString() ?? '',
        );
      }).toList();
    } catch (e) {
      print('Error getting Games List: $e');
    }
  }

  Future<void> getFirebaseDataGames() async {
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
    } catch (e) {
      print('Error getting Games List: $e');
    }
  }

  // methods for sorting through based on the searched name.

  void sortGamesData(SearchName) {
    bool rating1Changed = false;
    bool rating2Changed = false;
    bool rating3Changed = false;
    int counter = 0;
    late GamesDataHolder rating1 = new GamesDataHolder(description: '', name: '');
    late GamesDataHolder rating2 = new GamesDataHolder(description: '', name: '');
    late GamesDataHolder rating3 = new GamesDataHolder(description: '', name: '');

    rating1.findRatingOfReletivity(SearchName);
    rating2.findRatingOfReletivity(SearchName);
    rating3.findRatingOfReletivity(SearchName);
    for (GamesDataHolder dataHolder in gamesList) {
      dataHolder.findRatingOfReletivity(SearchName);
      if (((gamesCheck == false &&
                  eventsDateCheck == false &&
                  eventsTitleCheck == false &&
                  userNameCheck == false) ||
              (gamesCheck == true &&
                  eventsDateCheck == true &&
                  eventsTitleCheck == true &&
                  userNameCheck == true) || gamesCheck == true) &&
          (counter == 0 || counter == 1 || counter == 2) &&
          SearchName.isNotEmpty) {
        switch (counter) {
          case 0:
            rating1 = dataHolder;
            counter++;
            rating1Changed = true;
            break;

          case 1:
            if (dataHolder.getRating() > rating1.getRating()) {
              rating2 = rating1;
              rating1 = dataHolder;
            } else {
              rating2 = dataHolder;
            }
            rating2Changed = true;
            counter++;
            break;

          case 2:
            if (dataHolder.getRating() > rating1.getRating()) {
              rating3 = rating2;
              rating2 = rating1;
              rating1 = dataHolder;
            } else if (dataHolder.getRating() > rating2.getRating()) {
              rating3 = rating2;
              rating2 = dataHolder;
            } else {
              rating3 = dataHolder;
            }
            rating3Changed = true;
            counter++;
            break;

          default:
            //do nothing here
            break;
        }
        continue;
      }
      if (gamesCheck == true) {
        if (SearchName == '') {
          sortedGamesList.add(dataHolder);
        } else if (dataHolder.getRating() > rating1.getRating()) {
          rating3 = rating2;
          rating2 = rating1;
          rating1 = dataHolder;
        } else if (dataHolder.getRating() > rating2.getRating()) {
          rating3 = rating2;
          rating2 = dataHolder;
        } else if (dataHolder.getRating() > rating3.getRating()) {
          rating3 = dataHolder;
        } else {
          continue;
        }
      } else if (gamesCheck == false &&
              eventsDateCheck == false &&
              eventsTitleCheck == false &&
              userNameCheck == false ||
          gamesCheck == true &&
              eventsDateCheck == true &&
              eventsTitleCheck == true &&
              userNameCheck == true) {
        if (SearchName == '') {
          sortedGamesList.add(dataHolder);
        } else if (dataHolder.getRating() > rating1.getRating()) {
          rating3 = rating2;
          rating2 = rating1;
          rating1 = dataHolder;
        } else if (dataHolder.getRating() > rating2.getRating()) {
          rating3 = rating2;
          rating2 = dataHolder;
        } else if (dataHolder.getRating() > rating3.getRating()) {
          rating3 = dataHolder;
        } else {
          continue;
        }
      } else {
        continue;
      }
    }
    if (SearchName != '') {
      if (rating1Changed) {
        sortedGamesList.add(rating1);
      }
      if (rating2Changed) {
        sortedGamesList.add(rating2);
      }
      if (rating3Changed) {
        sortedGamesList.add(rating3);
      }
    }
  }

  void sortUserData(SearchName) {
    bool rating1Changed = false;
    bool rating2Changed = false;
    bool rating3Changed = false;
    int counter = 0;
    late userDataHolder rating1 = new userDataHolder(
      userId: '',
      name: '',
      profileImagePath: '',
    );
    late userDataHolder rating2 = new userDataHolder(
      userId: '',
      name: '',
      profileImagePath: '',
    );
    late userDataHolder rating3 = new userDataHolder(
      userId: '',
      name: '',
      profileImagePath: '',
    );
    rating1.findRatingOfReletivity(SearchName);
    rating2.findRatingOfReletivity(SearchName);
    rating3.findRatingOfReletivity(SearchName);
    for (userDataHolder dataHolder in userList) {
      dataHolder.findRatingOfReletivity(SearchName);
      if (((gamesCheck == false &&
                  eventsDateCheck == false &&
                  eventsTitleCheck == false &&
                  userNameCheck == false) ||
              (gamesCheck == true &&
                  eventsDateCheck == true &&
                  eventsTitleCheck == true &&
                  userNameCheck == true)|| userNameCheck == true) &&
          (counter == 0 || counter == 1 || counter == 2) &&
          SearchName.isNotEmpty) {
        switch (counter) {
          case 0:
            rating1 = dataHolder;
            counter++;
            rating1Changed = true;
            break;

          case 1:
            if (dataHolder.getRating() > rating1.getRating()) {
              rating2 = rating1;
              rating1 = dataHolder;
            } else {
              rating2 = dataHolder;
            }
            rating2Changed = true;
            counter++;
            break;

          case 2:
            if (dataHolder.getRating() > rating1.getRating()) {
              rating3 = rating2;
              rating2 = rating1;
              rating1 = dataHolder;
            } else if (dataHolder.getRating() > rating2.getRating()) {
              rating3 = rating2;
              rating2 = dataHolder;
            } else {
              rating3 = dataHolder;
            }
            rating3Changed = true;
            counter++;
            break;

          default:
            //do nothing here
            break;
        }
        continue;
      }
      if (userNameCheck == true) {
        if (SearchName == '') {
          sortedUserList.add(dataHolder);
        } else if (dataHolder.getRating() > rating1.getRating()) {
          rating3 = rating2;
          rating2 = rating1;
          rating1 = dataHolder;
        } else if (dataHolder.getRating() > rating2.getRating()) {
          rating3 = rating2;
          rating2 = dataHolder;
        } else if (dataHolder.getRating() > rating3.getRating()) {
          rating3 = dataHolder;
        } else {
          continue;
        }
      } else if (gamesCheck == false &&
              eventsDateCheck == false &&
              eventsTitleCheck == false &&
              userNameCheck == false ||
          gamesCheck == true &&
              eventsDateCheck == true &&
              eventsTitleCheck == true &&
              userNameCheck == true) {
        if (SearchName == '') {
          sortedUserList.add(dataHolder);
        } else if (dataHolder.getRating() > rating1.getRating()) {
          rating3 = rating2;
          rating2 = rating1;
          rating1 = dataHolder;
        } else if (dataHolder.getRating() > rating2.getRating()) {
          rating3 = rating2;
          rating2 = dataHolder;
        } else if (dataHolder.getRating() > rating3.getRating()) {
          rating3 = dataHolder;
        } else {
          continue;
        }
      } else {
        continue;
      }
    }
    if (SearchName != '') {
      if (rating1Changed) {
        sortedUserList.add(rating1);
      }
      if (rating2Changed) {
        sortedUserList.add(rating2);
      }
      if (rating3Changed) {
        sortedUserList.add(rating3);
      }
    }
  }

  //sorts the Events data
  void sortEventsData(SearchName) {
    int counter = 0;
    bool rating1Changed = false;
    bool rating2Changed = false;
    bool rating3Changed = false;
    //initialization of the current top ranking
    late EventsDataHolder rating1 = new EventsDataHolder(
      creatorID: '',
      date: '',
      description: '',
      imageURL: '',
      location: '',
      subtitle: '',
      time: '',
      title: '',
    );
    late EventsDataHolder rating2 = new EventsDataHolder(
      creatorID: '',
      date: '',
      description: '',
      imageURL: '',
      location: '',
      subtitle: '',
      time: '',
      title: '',
    );
    late EventsDataHolder rating3 = new EventsDataHolder(
      creatorID: '',
      date: '',
      description: '',
      imageURL: '',
      location: '',
      subtitle: '',
      time: '',
      title: '',
    );
    //change this stuff to start with an i++ type of thing so it can add the first three items to the ratings;
    rating1.findRatingOfReletivity(SearchName, true, true);
    rating2.findRatingOfReletivity(SearchName, true, true);
    rating3.findRatingOfReletivity(SearchName, true, true);
    //sorts through the firebase data and finds the best rated data to display to the user
    for (EventsDataHolder dataHolder in eventList) {
      if ((gamesCheck == false &&
                  eventsDateCheck == false &&
                  eventsTitleCheck == false &&
                  userNameCheck == false ||
              gamesCheck == true &&
                  eventsDateCheck == true &&
                  eventsTitleCheck == true &&
                  userNameCheck == true ||
              eventsDateCheck == true && eventsTitleCheck == true) &&
          (counter == 1 || counter == 2 || counter == 0) &&
          SearchName.isNotEmpty) {
        dataHolder.findRatingOfReletivity(SearchName, true, true);
        switch (counter) {
          case 0:
            rating1 = dataHolder;
            counter++;
            rating1Changed = true;
            break;

          case 1:
            if (dataHolder.getRating() > rating1.getRating()) {
              rating2 = rating1;
              rating1 = dataHolder;
            } else {
              rating2 = dataHolder;
            }
            rating2Changed = true;
            counter++;
            break;

          case 2:
            if (dataHolder.getRating() > rating1.getRating()) {
              rating3 = rating2;
              rating2 = rating1;
              rating1 = dataHolder;
            } else if (dataHolder.getRating() > rating2.getRating()) {
              rating3 = rating2;
              rating2 = dataHolder;
            } else {
              rating3 = dataHolder;
            }
            rating3Changed = true;
            counter++;
            break;

          default:
            //do nothing here
            break;
        }
        continue;
      } else if (eventsDateCheck == true &&
          (counter == 1 || counter == 2 || counter == 0) &&
          SearchName.isNotEmpty) {
        dataHolder.findRatingOfReletivity(SearchName, true, false);
        switch (counter) {
          case 0:
            rating1 = dataHolder;
            rating1Changed = true;
            counter++;
            break;

          case 1:
            if (dataHolder.getRating() > rating1.getRating()) {
              rating2 = rating1;
              rating1 = dataHolder;
            } else {
              rating2 = dataHolder;
            }
            counter++;
            rating2Changed = true;
            break;

          case 2:
            if (dataHolder.getRating() > rating1.getRating()) {
              rating3 = rating2;
              rating2 = rating1;
              rating1 = dataHolder;
            } else if (dataHolder.getRating() > rating2.getRating()) {
              rating3 = rating2;
              rating2 = dataHolder;
            } else {
              rating3 = dataHolder;
            }
            counter++;
            rating3Changed = true;
            break;

          default:
            break;
        }
        continue;
      } else if (eventsTitleCheck == true &&
          (counter == 1 || counter == 2 || counter == 0) &&
          SearchName.isNotEmpty) {
        dataHolder.findRatingOfReletivity(SearchName, false, true);
        switch (counter) {
          case 0:
            rating1 = dataHolder;
            rating1Changed = true;
            counter++;
            break;

          case 1:
            if (dataHolder.getRating() > rating1.getRating()) {
              rating2 = rating1;
              rating1 = dataHolder;
            } else {
              rating2 = dataHolder;
            }
            counter++;
            rating2Changed = true;
            break;

          case 2:
            if (dataHolder.getRating() > rating1.getRating()) {
              rating3 = rating2;
              rating2 = rating1;
              rating1 = dataHolder;
            } else if (dataHolder.getRating() > rating2.getRating()) {
              rating3 = rating2;
              rating2 = dataHolder;
            } else {
              rating3 = dataHolder;
            }
            counter++;
            rating3Changed = true;
            break;

          default:
            break;
        }
        continue;
      }
      if (gamesCheck == false &&
              eventsDateCheck == false &&
              eventsTitleCheck == false &&
              userNameCheck == false ||
          gamesCheck == true &&
              eventsDateCheck == true &&
              eventsTitleCheck == true &&
              userNameCheck == true) {
        dataHolder.findRatingOfReletivity(SearchName, true, true);
        if (SearchName == '') {
          SortedEventList.add(dataHolder);
        } else if (dataHolder.getRating() > rating1.getRating()) {
          rating3 = rating2;
          rating2 = rating1;
          rating1 = dataHolder;
        } else if (dataHolder.getRating() > rating2.getRating()) {
          rating3 = rating2;
          rating2 = dataHolder;
        } else if (dataHolder.getRating() > rating3.getRating()) {
          rating3 = dataHolder;
        } else {
          continue;
        }
      } else if (eventsDateCheck == true && eventsTitleCheck == true) {
        dataHolder.findRatingOfReletivity(SearchName, true, true);
        if (SearchName == '') {
          SortedEventList.add(dataHolder);
        } else if (dataHolder.getRating() > rating1.getRating()) {
          rating3 = rating2;
          rating2 = rating1;
          rating1 = dataHolder;
        } else if (dataHolder.getRating() > rating2.getRating()) {
          rating3 = rating2;
          rating2 = dataHolder;
        } else if (dataHolder.getRating() > rating3.getRating()) {
          rating3 = dataHolder;
        } else {
          continue;
        }
      } else if (eventsDateCheck == true) {
        dataHolder.findRatingOfReletivity(SearchName, true, false);
        if (SearchName == '') {
          SortedEventList.add(dataHolder);
        } else if (dataHolder.getRating() > rating1.getRating()) {
          rating3 = rating2;
          rating2 = rating1;
          rating1 = dataHolder;
        } else if (dataHolder.getRating() > rating2.getRating()) {
          rating3 = rating2;
          rating2 = dataHolder;
        } else if (dataHolder.getRating() > rating3.getRating()) {
          rating3 = dataHolder;
        } else {
          continue;
        }
      }
      else if (eventsTitleCheck == true) {
        dataHolder.findRatingOfReletivity(SearchName, false, true);
        if (SearchName == '') {
          SortedEventList.add(dataHolder);
        } else if (dataHolder.getRating() > rating1.getRating()) {
          rating3 = rating2;
          rating2 = rating1;
          rating1 = dataHolder;
        } else if (dataHolder.getRating() > rating2.getRating()) {
          rating3 = rating2;
          rating2 = dataHolder;
        } else if (dataHolder.getRating() > rating3.getRating()) {
          rating3 = dataHolder;
        } else {
          continue;
        }
      } else if (eventsTitleCheck == false && eventsDateCheck == false) {
        continue;
      }
    }
    if (SearchName != '') {
      if (rating1Changed) {
        SortedEventList.add(rating1);
      }
      if (rating2Changed) {
        SortedEventList.add(rating2);
      }
      if (rating3Changed) {
        SortedEventList.add(rating3);
      }
    }
  }

  // getters for the data found from firebase

  List<GamesDataHolder> returnSortedGamesList() {
    return sortedGamesList.cast<GamesDataHolder>();
  }

  List<userDataHolder> returnSortedUserList() {
    return sortedUserList.cast<userDataHolder>();
  }

  List<EventsDataHolder> returnSortedEventsList() {
    return SortedEventList.cast<EventsDataHolder>();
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
    if (gamesCheck == true) {
      gamesCheck = false;
    } else {
      gamesCheck = true;
    }
  }

  void changeCheckUserName() {
    if (userNameCheck == true) {
      userNameCheck = false;
    } else {
      userNameCheck = true;
    }
  }

  void changeCheckEventsByDate() {
    if (eventsDateCheck == true) {
      eventsDateCheck = false;
    } else {
      eventsDateCheck = true;
    }
  }

  void changeCheckEventsByTitle() {
    if (eventsTitleCheck == true) {
      eventsTitleCheck = false;
    } else {
      eventsTitleCheck = true;
    }
  }

  //method for clearing the old search data
  void clearSortedData() {
    sortedGamesList = [];
    sortedUserList = [];
    SortedEventList = [];
  }
}
