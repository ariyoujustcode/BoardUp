


class CreateClubPageModel {
  

  CreateClubPageModel(); 

  bool findIfNumberIsInt(String number) {
    try{
      int.parse(number); 
      return true; 
    }
    catch(e){
      print('Number Entered is not a bool'); 
      return false; 
    }
  }


}