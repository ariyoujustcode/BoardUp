


import 'package:cloud_firestore/cloud_firestore.dart';

class CreateClubPageModel {

  CreateClubPageModel(); 
  

Future<void> editClubInFirebase(String oldName, String currName, String currPicture, 
  List<String> currClubMembers, int currMax, String currDate, String currTime, String owner, String location) async{

  final db = FirebaseFirestore.instance; 
if(oldName != currName) {
  final oldDoc = await db.collection('clubs').doc(oldName).get(); 
  await db.collection('clubs').doc('$currName').set({
      'clubName' : currName, 
      'clubPicture' : currPicture, 
      'clubMembers' : currClubMembers, 
      'maxMembers' : currMax, 
      'meetingDate' : currDate, 
      'meetingTime' : currTime, 
      'owner' : owner, 
      'location': location, 
    }); 

  db.collection('clubs').doc(oldName).delete(); 
  
  }

  else {
    await db.collection('clubs').doc('$currName').update({
      'clubName' : currName, 
      'clubPicture' : currPicture, 
      'clubMembers' : currClubMembers, 
      'maxMembers' : currMax, 
      'meetingDate' : currDate, 
      'meetingTime' : currTime, 
      'owner' : owner,
      'location' : location,  
    }); 
  }
}
  


  Future<void> createClubInFirebase(String currName, String currPicture, 
List<String> currClubMembers, int currMax, String currDate, String currTime, String owner, String location) async{

  currClubMembers.add(owner); 
    FirebaseFirestore.instance.collection('clubs').doc('$currName').set({
      'clubName' : currName, 
      'clubPicture' : currPicture, 
      'clubMembers' : currClubMembers, 
      'maxMembers' : currMax, 
      'meetingDate' : currDate, 
      'meetingTime' : currTime, 
      'owner' : owner, 
      'location' : location, 
    }); 

  
  }


}