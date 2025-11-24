import 'package:commit_crew_project/Views/profile_page_view.dart';
import 'package:flutter/material.dart';
import '../Presenters/search_bar_page_presenter.dart';
import '../Models/search_bar_page_model.dart';
import '../Views/profile_page_view.dart';
import '../Views/events_page_view.dart';
import '/profile_page_repository.dart';
import '../Views/reviews_page_view.dart';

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
                  if (eventSearched.isNotEmpty)
                    ...eventSearched.map(
                      (event) => InkWell(
                        onTap: () {
                          // Navigate to an Event Details Page, pass event data
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EventsPageView(title: 'Events Page'), // Replace with your actual Event page
                            ),
                          );
                        },
                        child: Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                child: Image.network(
                                  event.getimageURL(),
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event.getTitle(),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      "${event.getDate()} • ${event.getTime()} • ${event.getLocation()}",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      event.getDescription(),
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (gamesSearched.isNotEmpty)
  ...gamesSearched.map(
    (game) => InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReviewsPageView(
        title: "Reviews",
        openGameName: game.name,
      ),
          ),
        );
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          title: Text(game.getName(),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(game.getDescription()),
        ),
      ),
    ),
  ),
                  if (userSearched != [])
                  ...userSearched.map(
                      (user) => InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProfilePageView(title: 'Profile Page', userId: user.userId),
                            ),
                          );
                        },
                        child: Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                child: Image.asset(
                                  user.getProfileImagePath(),
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Text(
                                  user.getName(),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),   
                  ],
                 ),
               )
             ]
            )
          )
        )
      );
    }
  }