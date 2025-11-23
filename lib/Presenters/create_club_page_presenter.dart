



import 'package:commit_crew_project/Models/create_club_page_model.dart';

class CreateClubPagePresenter {

CreateClubPageModel _model = new CreateClubPageModel(); 



  void createClubInFirebase(String name, String picture, 
List<String> clubMembers, int max, String date, String time, String owner) async{
    _model.createClubInFirebase(name, picture, clubMembers, max, date, time, owner);
  }

}