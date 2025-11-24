



import 'package:commit_crew_project/Models/clubs_page_model.dart';
import 'package:commit_crew_project/Views/create_club_page_view.dart';
import 'package:flutter/material.dart';

class ClubsPagePresenter {

late final ClubsPageModel _clubsPageModel = new ClubsPageModel(); 

Future<List<clubDataHolder>> LoadClubs () async{
  return await _clubsPageModel.loadClubs(); 
}


List<clubDataHolder> getClubs () {
  _clubsPageModel.findClubDataInFirebase(); 
  return _clubsPageModel.getClubList(); 

}

void joinClub(String? member, clubDataHolder data) {
  _clubsPageModel.addClubMember(member, data); 

}



}