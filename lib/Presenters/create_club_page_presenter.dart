



import 'package:commit_crew_project/Models/create_club_page_model.dart';

class CreateClubPagePresenter {

CreateClubPageModel _model = new CreateClubPageModel(); 



  void createClubInFirebase(String name, String picture, 
List<String> clubMembers, int max, String date, String time, String owner, String location) async{
    _model.createClubInFirebase(name, picture, clubMembers, max, date, time, owner, location);
  }

  void EditClubInFirebase(String oldName, String newName, String picture, 
  List<String> clubMembers, intMax, String date, String time, String owner, String location) async {
    _model.editClubInFirebase(oldName, newName, picture, clubMembers, intMax, date, time, owner, location); 
  }

}