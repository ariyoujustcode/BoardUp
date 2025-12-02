import 'package:commit_crew_project/Models/clubs_page_model.dart';
import 'package:commit_crew_project/Presenters/clubs_page_presenter.dart';
import 'package:commit_crew_project/Views/create_club_page_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ClubsPageView extends StatefulWidget {
  final String title;

  const ClubsPageView({super.key, required this.title});

  @override
  State<ClubsPageView> createState() => _club_page_view();
}

class _club_page_view extends State<ClubsPageView> {
  late final ClubsPagePresenter _presenter = new ClubsPagePresenter();
  String? _currentUserId;
  final _auth = FirebaseAuth.instance;
  late List<clubDataHolder> clubData = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final data = await _presenter.LoadClubs();
      setState(() {
        clubData = data;
        _currentUserId = _auth.currentUser?.uid;
      });
    });
  }

  void refreshPage() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final data = await _presenter.LoadClubs();
      setState(() {
        clubData = data;
        _currentUserId = _auth.currentUser?.uid;
      });
    });
  }

  void NavigateToEditPage(clubDataHolder currClub) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateClubPageView(currClub: currClub),
      ),
    );
    final currData = await _presenter.LoadClubs();

    setState(() {
      clubData = currData;
    });
  }

  void NavigateToCreatePage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CreateClubPageView()),
    );

    final data = await _presenter.LoadClubs();

    setState(() {
      clubData = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build

    return Scaffold(
      appBar: AppBar(title: Text('Clubs Page')),

      body: Padding(
        padding: const EdgeInsets.all(20.0),

        child: Center(
          child: Column(
            children: [
              ElevatedButton(onPressed: refreshPage, child: Text('Refresh Page')),
              Expanded(
                child: ListView(
                  children: [
                    ...clubData.map(
                      (club) => Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(12),
                              ),
                              child: Image.network(
                                club.clubPicture,
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Text(
                                club.clubName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Text(
                                'Members: ${club.clubMembers.length} / ${club.maxClubMembers}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),

                            Text(
                              '     Meet Dates: ${club.weeklyMeetUpDate}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),

                            Text(
                              '     Meet Times: ${club.weeklyMeetUpTime}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              '     Meet Up Location: ${club.clubMeetupLocation}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),

                            //add an if statement that will check if the current user is in the club or not
                            //so that we know if the button should be join or leave club
                            Row(
                              children: [
                                if(_presenter.getIsOwner(_currentUserId, club))
                                ElevatedButton(
                                  onPressed: () => {
                                    _presenter.deleteClub(club), 
                                    setState(() {
                                      refreshPage(); 
                                    }), 
                                  }, 
                                  child: Text('Delete Club'), 
                                  ),
                                if (_presenter.getIsOwner(_currentUserId, club))
                                  ElevatedButton(
                                    onPressed: () {
                                      NavigateToEditPage(club);
                                    },
                                    child: Text('Edit Club'),
                                  ),

                                if (!_presenter.getIsAlreadyMember(
                                      _currentUserId,
                                      club,
                                    ) &&
                                    club.clubMembers.length <
                                        club.maxClubMembers && _currentUserId != null)
                                  ElevatedButton(
                                    onPressed: () => {
                                       
                                      setState(() {
                                        _presenter.joinClub(_currentUserId, club);
                                        refreshPage(); 
                                      }
                                      ),
                                      }, 

                                    child: Text('Join Club'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      floatingActionButton: _currentUserId != null
          ? FloatingActionButton.extended(
              onPressed: () {
                NavigateToCreatePage();
              },
              label: const Text('create club'),
              icon: const Icon(Icons.add),
            )
          : null,
    );
  }
}
