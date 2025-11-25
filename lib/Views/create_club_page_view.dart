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
  late String location = ''; 
  clubDataHolder? club; 
  late bool checkIfEditing = false; 
  late String oldName;
  late String dateChanged;
  late TextEditingController dateController; 
  late TextEditingController timeController;
  late TextEditingController imageURLController;
  late TextEditingController clubNameController;
  late TextEditingController locationController; 
  late List<String> currentMembers; 
  late String memberholder; 

 

  _create_club_page_view(clubDataHolder? currentClub) {
    if(currentClub == null) {
      clubName = ''; 
      clubPicture = ''; 
      clubMembers = []; 
      maxClubMembers = 0; 
      weeklyMeetUpDate = ''; 
      weeklyMeetUpTime = ''; 
      owner = ''; 
      location = ''; 
      memberholder = ''; 
      checkIfEditing = false; 
      dateController = TextEditingController(text: ''); 
      timeController = TextEditingController(text: ''); 
      imageURLController = TextEditingController(text: '');
      clubNameController = TextEditingController(text: '');
      locationController = TextEditingController(text: ''); 

    }
    else {
      club = currentClub;  
      checkIfEditing = true;
      oldName = currentClub.clubName; 
      dateController = TextEditingController(text: currentClub.weeklyMeetUpDate);
      timeController = TextEditingController(text: currentClub.weeklyMeetUpTime);
      clubNameController = TextEditingController(text: currentClub.clubName);
      imageURLController = TextEditingController(text: currentClub.clubPicture);
      locationController = TextEditingController(text: currentClub.clubMeetupLocation); 
      memberholder = ''; 
      
      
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
        location = club?.clubMeetupLocation ?? ''; 
        currentMembers = club?.clubMembers ?? []; 
        memberholder = ''; 


      });
    }); 
    }

  }

  void EditClub() {
    _presenter.EditClubInFirebase(oldName, clubName, clubPicture, 
              clubMembers, maxClubMembers, weeklyMeetUpDate, weeklyMeetUpTime, _currentUserId.toString(), location); 
  }

  void CreateClub() {
    _presenter.createClubInFirebase(clubName, clubPicture, 
              clubMembers, maxClubMembers, weeklyMeetUpDate, weeklyMeetUpTime, _currentUserId.toString(), location); 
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
                controller: clubNameController, 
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
                controller: imageURLController, 
                onChanged:(pictureChange) =>  {
                  setState(() {
                    clubPicture = pictureChange; 
                  }),
                },
                decoration: InputDecoration(
                  hintText: "File URL", 
                ),
              ), 
              Row(
              children: [ 
                
                Text('Select Max Members: '), 
                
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
            
              ),

               
              
              ] ),
                if(checkIfEditing)
                Text(
                  'Kick Members?: ',),

                if(checkIfEditing)
                Expanded(
                  child: ListView( 
                    children: [
                    ...clubMembers.map(
                      (member) => ListTile(
                        title: Text(member), 
                        trailing: ElevatedButton(
                          onPressed: () => {
                            
                            setState(() {
                              clubMembers.remove(member); 
                            }),
                          },
                          child: Text('Kick Member?'), 
                          ),
                      )

                    ),
                  ],
                )
                ),


                TextField(
                controller: dateController,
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
                controller: timeController, 
                onChanged:(timeChange) =>  {
                  setState(() {
                    weeklyMeetUpTime = timeChange;
                  }),
                },
                decoration: InputDecoration(
                  hintText: "Time of weekly meetup?", 
                ),
              ), 
              TextField(
                controller: locationController, 
                onChanged:(locationChange) =>  {
                  setState(() {
                    location = locationChange;
                  }),
                },
                decoration: InputDecoration(
                  hintText: "Location of weekly meetup?", 
                ),
              ), 
              if(checkIfEditing)
              ElevatedButton(onPressed: () {
                EditClub(); 
                Navigator.pop(context); 
                }, 
              child: Text('Save Changes')), 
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