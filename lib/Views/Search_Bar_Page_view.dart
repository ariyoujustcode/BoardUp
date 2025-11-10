import 'package:flutter/material.dart';
import '../Presenters/search_bar_page_presenter.dart';
import '../Models/search_bar_page_model.dart';

class SearchBarPageView extends StatefulWidget {


  const SearchBarPageView({super.key, required String title});

  @override
  State<SearchBarPageView> createState() => _SearchBarPageState();



 
}

class _SearchBarPageState extends State<SearchBarPageView> {
  

  late bool titleCheck; 
  late String searchInput; 
  late final Future<List<GamesDataHolder>> gamesSearched;
  late final Future<List<userDataHolder>> userSearched;
  late final Future<List<EventsDataHolder>> eventSearched;

  late final SearchPagePresenter _presenter; 
  @override
  Widget build (BuildContext context) {
    return Scaffold( 
      appBar: AppBar(
        title: 
         
      
      ),

      body: Padding(


        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: Column(
            children: [
              TextField(
                onChanged: (valueChanged) {
                  setState((){
                    eventSearched = _presenter.searchFirebaseForEvents(valueChanged);
                    gamesSearched = _presenter.searchFirebaseForGames(valueChanged); 
                    userSearched = _presenter.searchFirebaseForUsers(valueChanged);  
                  });
                }
                
                ), 

              Text( 
                'Search by: ',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

              Checkbox(value: titleCheck, onChanged: , semanticLabel: 'Games', ),

              Checkbox(value: titleCheck, onChanged: , semanticLabel: 'Users', ),

              Checkbox(value: titleCheck, onChanged: , semanticLabel: 'Event Titles', ),

              Checkbox(value: titleCheck, onChanged: , semanticLabel: 'Event dates', ),

              
              
          ],),)
          

        


        )

        
    );
    
  }
}