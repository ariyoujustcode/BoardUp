




import 'package:provider/provider.dart';

class clubDataHolder{
  late String clubName = '';
  late String clubPicture = ''; 
  late List<String> clubMembers = [];
  late int maxClubMembers = 0;
  late String weeklyMeetUpDate = '';
  late String weeklyMeetUpTime = ''; 
  late String owner = ''; 
  

}





class ClubsPageModel {

  //constructor
  ClubsPageModel(); 

  Future<void> findClubDataInFirebase() async{
    


  }

  Future<void> createFirebaseEvent() async{

  }


}