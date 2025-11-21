



import 'package:commit_crew_project/Models/create_club_page_model.dart';

class CreateClubPagePresenter {

CreateClubPageModel _model = new CreateClubPageModel(); 


  bool checkIfInt(String number) {
    return _model.findIfNumberIsInt(number);
  }

}