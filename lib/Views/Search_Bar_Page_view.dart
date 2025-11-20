import 'package:commit_crew_project/Views/profile_page_view.dart';
import 'package:flutter/material.dart';
import '../Presenters/search_bar_page_presenter.dart';
import '../Models/search_bar_page_model.dart';
import '../Views/profile_page_view.dart';
import '/profile_page_repository.dart';

class SearchBarPageView extends StatefulWidget {


  const SearchBarPageView({super.key, required this.title});
  final String title;


  @override
  State<SearchBarPageView> createState() => _SearchBarPageState();



 
}

class _SearchBarPageState extends State<SearchBarPageView> {
  

  late String searchInput = ''; 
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
                  searchInput = valueChanged;
                  final events = await _presenter.searchFirebaseForEvents(searchInput);
                  final games = await _presenter.searchFirebaseForGames(searchInput);
                  final users = await _presenter.searchFirebaseForUsers(searchInput);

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

              CheckboxListTile(value: _presenter.returnGamesCheck(), onChanged: (GamesChanged) async{
                _presenter.ClearData(); 
                _presenter.changeCheckGames();
                final events = await _presenter.searchFirebaseForEvents(searchInput);
                final games = await _presenter.searchFirebaseForGames(searchInput);
                final users = await _presenter.searchFirebaseForUsers(searchInput);                
                setState((){
                  eventSearched = events;
                  gamesSearched = games; 
                  userSearched = users;  
              });
              }, title: Text( 'Games'), ),

              CheckboxListTile(value: _presenter.returnUserCheck(), onChanged: (UsersChanged) async{
                _presenter.ClearData(); 

                _presenter.changeCheckUser();
                final events = await _presenter.searchFirebaseForEvents(searchInput);
                final games = await _presenter.searchFirebaseForGames(searchInput);
                final users = await _presenter.searchFirebaseForUsers(searchInput);                
                setState((){
                  eventSearched = events;
                  gamesSearched = games; 
                  userSearched = users;  
              });
              }, title: Text('users'), ),

              CheckboxListTile(value: _presenter.returnEventNameCheck(), onChanged: (EventTitlesChanged) async{
                _presenter.ClearData(); 

                _presenter.changeCheckEventsByTitle();
                final events = await _presenter.searchFirebaseForEvents(searchInput);
                final games = await _presenter.searchFirebaseForGames(searchInput);
                final users = await _presenter.searchFirebaseForUsers(searchInput);                
                setState((){
                  eventSearched = events;
                  gamesSearched = games; 
                  userSearched = users;  
              });
              }, title: Text('Event Titles'), ),

              CheckboxListTile(value: _presenter.returnEventDateCheck(), onChanged: (EventDatesChanged) async {
                _presenter.ClearData(); 

                _presenter.changeCheckEventsByDate();
                final events = await _presenter.searchFirebaseForEvents(searchInput);
                final games = await _presenter.searchFirebaseForGames(searchInput);
                final users = await _presenter.searchFirebaseForUsers(searchInput);                
                setState((){
                  eventSearched = events;
                  gamesSearched = games; 
                  userSearched = users;  
              });
              }, title: Text('Event dates'), ),
              
              Expanded(child: ListView(
                children: [
                  if(eventSearched != []) ...eventSearched.map((event) => ListTile( 
                    title: Text (event.title),
                    subtitle: Text("${event.date} \n ${event.description}"), 
                    )
                  ),
                  if(gamesSearched != []) ...gamesSearched.map((games) => ListTile( 
                    title: Text (games.name),
                    subtitle: Text(games.description), 
                    )
                  ),
                  if(userSearched != []) ...userSearched.map((user) => ListTile(
                    leading: CircleAvatar(
                        backgroundImage: NetworkImage(user.profileImagePath),
                      ),
                      title: Text(user.name),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProfilePageView(userId: user.userId),
                          ),
                        );
                      },
                    )
                  ),

                ]
              )), 
              

              
              
          ],),)
          

        


        )

        
    );
    
  }
}