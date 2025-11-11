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
                onChanged: (valueChanged) async {
                  _presenter.ClearData(); 
                  final events = await _presenter.searchFirebaseForEvents(valueChanged);
                  final games = await _presenter.searchFirebaseForGames(valueChanged);
                  final users = await _presenter.searchFirebaseForUsers(valueChanged);

                  setState((){

                    eventSearched = events;
                    gamesSearched = games; 
                    userSearched = users;  
                  });
                }
                
                ), 

              Text( 
                'Search by: ',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

              CheckboxListTile(value: _presenter.returnGamesCheck(), onChanged: (GamesChanged) {
                setState((){
                  _presenter.changeCheckGames(); 
                }
                );
              }, title: Text( 'Games'), ),

              CheckboxListTile(value: _presenter.returnUserCheck(), onChanged: (UsersChanged) {
                setState((){
                _presenter.changeCheckUser(); 
              });
              }, title: Text('users'), ),

              CheckboxListTile(value: _presenter.returnEventNameCheck(), onChanged: (EventTitlesChanged) {
                setState((){
                _presenter.changeCheckEventsByTitle();

                });
              }, title: Text('Event Titles'), ),

              CheckboxListTile(value: _presenter.returnEventDateCheck(), onChanged: (EventDatesChanged) {
                setState((){
                _presenter.changeCheckEventsByDate(); 

                });
              }, title: Text('Event dates'), ),
              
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