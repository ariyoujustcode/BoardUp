


import 'package:commit_crew_project/Presenters/clubs_page_presenter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


class ClubsPageView extends StatefulWidget {
  final String title;

  const ClubsPageView({
    super.key,
    required this.title,
  });

  @override
  State<ClubsPageView> createState() => _club_page_view();
}




class _club_page_view extends State<ClubsPageView>{

  late final ClubsPagePresenter _presenter = new ClubsPagePresenter();
  String? _currentUserId; 
  final _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _currentUserId = _auth.currentUser?.uid;

  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build

    return Scaffold(
      appBar: AppBar(
        title: Text('Clubs Page'), 
      ),
      
      body: Padding (
      
      
        padding: const EdgeInsets.all(20.0),

        child: Center(
          child: Column(

            children: [
              Expanded(child: ListView(
                children: [
                  Card(,)
                ],
              ),)
            ],

          ), 
        ),
      
      ), 

      floatingActionButton: _currentUserId != null
          ? FloatingActionButton.extended(
        onPressed: onPressed, 
        label: const Text('create club'),
        icon: const Icon(Icons.add),  
      ): null

      ); 
  }

  
   

}