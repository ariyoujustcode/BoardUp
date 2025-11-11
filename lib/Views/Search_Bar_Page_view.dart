import 'package:flutter/material.dart';
import '../Presenters/search_bar_page_presenter.dart';
import '../Models/search_bar_page_model.dart';

class SearchBarPageView extends StatefulWidget {


  const SearchBarPageView({super.key, required this.title});
  final String title;


  @override
  State<SearchBarPageView> createState() => _SearchBarPageState();



 
}

class _SearchBarPageState extends State<SearchBarPageView> {
  

  late String searchInput; 
  late List<GamesDataHolder> gamesSearched;
  late List<userDataHolder> userSearched;
  late List<EventsDataHolder> eventSearched;

  final SearchPagePresenter _presenter = SearchPagePresenter(); 

  @override
  void initState() {
    super.initState();
    _presenter.initLists(); 
    gamesSearched = _presenter.searchFirebaseForGames(''); 
    eventSearched = _presenter.searchFirebaseForEvents(''); 
    userSearched = _presenter.searchFirebaseForUsers('');
  }



  @override
  Widget build (BuildContext context) {
    return Scaffold( 
      appBar: AppBar(
        title:  Text(widget.title)
         
      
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

              Checkbox(value: _presenter.returnGamesCheck(), onChanged: (GamesChanged) {
                _presenter.changeCheckGames(); 
              }, semanticLabel: 'Games', ),

              Checkbox(value: _presenter.returnUserCheck(), onChanged: (UsersChanged) {
                _presenter.changeCheckUser(); 
              }, semanticLabel: 'Users', ),

              Checkbox(value: _presenter.returnEventNameCheck(), onChanged: (EventTitlesChanged) {
                _presenter.changeCheckEventsByTitle();
              }, semanticLabel: 'Event Titles', ),

              Checkbox(value: _presenter.returnEventDateCheck(), onChanged: (EventDatesChanged) {
                _presenter.changeCheckEventsByDate(); 
              }, semanticLabel: 'Event dates', ),
              
              Expanded(child: ListView(
                children: [
                  if(gamesSearched != []) ...eventSearched.map((event) => ListTile( 
                    title: Text (event.title),
                    subtitle: Text(event.description), 
                    )
                  ),
                  if(gamesSearched != []) ...gamesSearched.map((games) => ListTile( 
                    title: Text (games.name),
                    subtitle: Text(games.description), 
                    )
                  ),
                  if(gamesSearched != []) ...userSearched.map((user) => ListTile( 
                    title: Text (user.name),
                    )
                  ),

                ]
              )), 
              

              
              
          ],),)
          

        


        )

        
    );
    
  }
}