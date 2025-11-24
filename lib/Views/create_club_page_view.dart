import 'dart:core';

import 'package:commit_crew_project/Models/clubs_page_model.dart';
import 'package:commit_crew_project/Presenters/create_club_page_presenter.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';




class CreateClubPageView extends StatefulWidget {
  final clubDataHolder? currClub;

  const CreateClubPageView({
    super.key,
    this.currClub,
  });

  @override
  State<CreateClubPageView> createState() => _create_club_page_view(currClub);
}


class _create_club_page_view extends State<CreateClubPageView> {
  
  late String clubName = ''; 
  late String clubPicture = ''; 
  late List<String> clubMembers = []; 
  late int maxClubMembers; 
  late String weeklyMeetUpDate = ''; 
  late String weeklyMeetUpTime = ''; 
  late String owner = ''; 
  clubDataHolder? club; 
  late bool checkIfEditing = false; 
  late String oldName;
  late String dateChanged;
 

  _create_club_page_view(clubDataHolder? currentClub) {
    if(currentClub == null) {
      clubName = ''; 
      clubPicture = ''; 
      clubMembers = []; 
      maxClubMembers = 0; 
      weeklyMeetUpDate = ''; 
      weeklyMeetUpTime = ''; 
      owner = ''; 
      checkIfEditing = false; 
    }
    else {
      club = currentClub;  
      checkIfEditing = true;
      oldName = currentClub.clubName; 
      dateChanged = currentClub.weeklyMeetUpDate; 
      
      
    }
  }

  late final List<int> numbers; 

  late final CreateClubPagePresenter _presenter; 
  String? _currentUserId; 
  final _auth = FirebaseAuth.instance;

  
  @override
  void initState() {
    _presenter = new CreateClubPagePresenter(); 
    _currentUserId = _auth.currentUser?.uid;
    numbers = List.generate(100, (index) => index + 1); 
    maxClubMembers = 1;
    if(club != null) {
    WidgetsBinding.instance.addPostFrameCallback((_)async{
      setState(() {
        clubName = club?.clubName ?? ''; 
        clubPicture = club?.clubPicture ?? '';
        clubMembers = club?.clubMembers ?? [];
        maxClubMembers = club?.maxClubMembers ?? 1;
        weeklyMeetUpDate = club?.weeklyMeetUpDate ?? '';
        weeklyMeetUpTime = club?.weeklyMeetUpTime ?? '';
        owner = club?.owner ?? ''; 

      });
    }); 
    }

  }

  void EditClub() {
    _presenter.EditClubInFirebase(oldName, clubName, clubPicture, 
              clubMembers, maxClubMembers, weeklyMeetUpDate, weeklyMeetUpTime, _currentUserId.toString()); 
  }

  void CreateClub() {
    _presenter.createClubInFirebase(clubName, clubPicture, 
              clubMembers, maxClubMembers, weeklyMeetUpDate, weeklyMeetUpTime, _currentUserId.toString()); 
  }
  
  
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      appBar: AppBar(
        title: Text('Create A Club')
        ,), 


        body: Padding (
      
      
        padding: const EdgeInsets.all(20.0),
        

        child: Center(
          child: Column(
            children: [
              

              TextField(
                onChanged:(nameChange) =>  {
                  setState(() {
                    clubName = nameChange; 
                  }),
                   
                },
                decoration: InputDecoration(
                  hintText: "Name of Club?", 
                ),
              ), 
              TextField(
                onChanged:(pictureChange) =>  {
                  setState(() {
                    clubPicture = pictureChange; 
                  }),
                },
                decoration: InputDecoration(
                  hintText: "image URL", 
                ),
              ), 
              Row(
              children: [ 
                
                Text('Max Members Allowed: '), 
                
                DropdownButton(
                value: maxClubMembers,
                hint: Text('select Max Members'), 
                items: numbers.map((num) {
                  return DropdownMenuItem(
                    value: num,
                    child: Text(num.toString()), );
                }).toList(),
                onChanged: (numPlayers) {
                  setState(() {
                    maxClubMembers = numPlayers ?? 1;
                  });
                  
                },
            
              ),] ),  TextField(
                onChanged:(dateChange) =>  {
                  setState(() {
                    weeklyMeetUpDate = dateChange; 

                  }),
                  
                  
                  
                },
                decoration: InputDecoration(
                  hintText: "Days of weekly meetup?", 
                ),
              ), 
              
              TextField(
                onChanged:(timeChange) =>  {
                  setState(() {
                    weeklyMeetUpTime = timeChange;
                  }),
                    
                  
                  
                   
                },
                decoration: InputDecoration(
                  hintText: "Time of weekly meetup?", 
                ),
              ), 
              if(checkIfEditing)
              ElevatedButton(onPressed: () {
                EditClub(); 
                Navigator.pop(context); 
                }, 
              child: Text('Edit Club')), 
              if(!checkIfEditing)
              ElevatedButton(onPressed: () {
                CreateClub(); 
                Navigator.pop(context); 
                }, 
              child: Text('Create Club?')),

            ],
          )
        )
        ), 
        );
    
    
  }


  
}