




import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

class clubDataHolder{
  late String clubName;
  late String clubPicture; 
  late List<String> clubMembers;
  late int maxClubMembers;
  late String weeklyMeetUpDate;
  late String weeklyMeetUpTime; 
  late String owner; 
  late String clubMeetupLocation; 

  clubDataHolder({required this.clubName, required this.clubPicture, required this.clubMembers, 
  required this.maxClubMembers, required this.weeklyMeetUpDate, required this.weeklyMeetUpTime, required this.owner, required this.clubMeetupLocation});
  

}





class ClubsPageModel {

  late List<clubDataHolder> clubData = []; 
  //constructor
  ClubsPageModel(); 
  

  Future<List<clubDataHolder>> loadClubs() async{
    try {
      final collectionRefEvents = FirebaseFirestore.instance.collection(
        'clubs',
      );

      final querySnapshotEvents = await collectionRefEvents.get();

      print('query snapshot refrence: ${querySnapshotEvents.docs.length}');
      clubData = querySnapshotEvents.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return clubDataHolder(
          clubName: data['clubName']?.toString() ?? '',
          clubPicture: data['clubPicture']?.toString() ?? '',
          clubMembers: List<String>.from(data['clubMembers'] ?? []),
          maxClubMembers: (data['maxMembers'] as num?)?.toInt() ?? 0,
          weeklyMeetUpDate: data['meetingDate']?.toString() ?? '',
          weeklyMeetUpTime: data['meetingTime']?.toString() ?? '',
          owner: data['owner']?.toString() ?? '',
          clubMeetupLocation: data['location']?.toString() ?? '', 
        );
      }).toList();
    } catch (e) {
      print('Error getting Games List: $e');
    }
    return clubData; 
  }

  Future<void> findClubDataInFirebase() async{
    try {
      final collectionRefEvents = FirebaseFirestore.instance.collection(
        'clubs',
      );

      final querySnapshotEvents = await collectionRefEvents.get();

      print('query snapshot refrence: ${querySnapshotEvents.docs.length}');
      clubData = querySnapshotEvents.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return clubDataHolder(
          clubName: data['clubName']?.toString() ?? '',
          clubPicture: data['clubPicture']?.toString() ?? '',
          clubMembers: List<String>.from(data['clubMembers'] ?? []),
          maxClubMembers: (data['maxMembers'] as num?)?.toInt() ?? 0,
          weeklyMeetUpDate: data['meetingDate']?.toString() ?? '',
          weeklyMeetUpTime: data['meetingTime']?.toString() ?? '',
          owner: data['owner']?.toString() ?? '',
          clubMeetupLocation: data['location']?.toString() ?? '', 
        );
      }).toList();
    } catch (e) {
      print('Error getting Games List: $e');
    }
  }

  Future<void> deleteClub (clubDataHolder currClub) async{
    final db = FirebaseFirestore.instance;

    db.collection('clubs').doc(currClub.clubName).delete(); 

  }
      //getters
  List<clubDataHolder> getClubList () {
    return clubData; 
  }

  


  void addClubMember(String? newMember, clubDataHolder currentClub) {
    if(newMember != '' || newMember != "") {
      String memberHolder = newMember ?? ''; 
      currentClub.clubMembers.add(memberHolder); 
      FirebaseFirestore.instance
      .collection('clubs')
      .doc(currentClub.clubName)
      .update({
        'clubMembers': currentClub.clubMembers, 
      }); 

    }
    else {
      print('currently not logged in'); 
    }
    
    
  }


bool isAlreadyMember(String? member, clubDataHolder data) {
  bool isMember = false; 
  if(member == null) {
    
  }
  else{
      if(data.clubMembers.contains(member)) {
        isMember = true; 
      }
    
  }
  return isMember;
}

bool isOwner (String? currOwner, clubDataHolder currClub) {
  bool isCurrOwner = false; 
  if(currOwner == null){

  }
  else{
    if (currOwner == currClub.owner) {
      isCurrOwner = true; 
  
    }
  }
  return isCurrOwner; 
}

  }

