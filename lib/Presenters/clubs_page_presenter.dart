



import 'package:commit_crew_project/Models/clubs_page_model.dart';

class ClubsPagePresenter {

late final ClubsPageModel _clubsPageModel = new ClubsPageModel(); 


void navigateToCreateClub ( ) {

}

List<clubDataHolder> getClubs () {
  _clubsPageModel.findClubDataInFirebase(); 
  return _clubsPageModel.getClubList(); 

}



}