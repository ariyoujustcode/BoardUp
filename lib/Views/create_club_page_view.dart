import 'dart:core';

import 'package:commit_crew_project/Presenters/create_club_page_presenter.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';




class CreateClubPageView extends StatefulWidget {
  final String title;

  const CreateClubPageView({
    super.key,
    required this.title,
  });

  @override
  State<CreateClubPageView> createState() => _create_club_page_view();
}


class _create_club_page_view extends State<CreateClubPageView> {
  
  late String clubName = ''; 
  late String clubPicture = ''; 
  late List<String> clubMembers = []; 
  late int maxClubMembers = 0; 
  late String weeklyMeetUpDate = ''; 
  late String weeklyMeetUpTime = ''; 
  late String owner = ''; 

  final List<int> numbers = List.generate(100, (index) => index + 1); 

  late final CreateClubPagePresenter _presenter; 
  String? _currentUserId; 
  final _auth = FirebaseAuth.instance;

  
  @override
  void initState() {
    _presenter = new CreateClubPagePresenter(); 
    _currentUserId = _auth.currentUser?.uid;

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
                  
                  clubName = nameChange, 
                },
                decoration: InputDecoration(
                  hintText: "Name of Club?", 
                ),
              ), 
              TextField(
                onChanged:(pictureChange) =>  {
                  
                  clubPicture = pictureChange, 
                },
                decoration: InputDecoration(
                  hintText: "image URL", 
                ),
              ), DropdownButton(
                value: maxClubMembers,
                hint: Text('select Max Members'), 
                items: numbers.map((num) {
                  return DropdownMenuItem(
                    value: num,
                    child: Text(num.toString()), );
                }).toList(),
                onChanged: (numPlayers) {

                },

              ), TextField(
                onChanged:(dateChange) =>  {
                  
                    weeklyMeetUpDate = dateChange,
                  
                  
                   
                },
                decoration: InputDecoration(
                  hintText: "Date of weekly meetup?", 
                ),
              ), 
              
              TextField(
                onChanged:(timeChange) =>  {
                  
                    weeklyMeetUpTime = timeChange,
                  
                  
                   
                },
                decoration: InputDecoration(
                  hintText: "Time of weekly meetup?", 
                ),
              ), 

              ElevatedButton(onPressed: CreateClub, 
              child: Text('create Event')), 

            ],
          )
        )
        ), 
        );
    
    
  }


  
}