import 'package:commit_crew_project/Models/user_profile_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../Models/event_model.dart';
import '../events_repository.dart';

class EventsPresenter {
  final FirebaseEventsRepository _repository = FirebaseEventsRepository();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Event>> loadEvents() async {
    return await _repository.fetchEvents();
  }

  Future<void> addEvent(Event event) async {
    await _repository.addEvent(event);
  }

  Future<void> updateEvent(Event event) async {
    await _repository.updateEvent(event);
  }

  Future<void> deleteEvent(String id) async {
    await _repository.deleteEvent(id);
  }

  Future<void> deleteExpiredEvents() async {
    final now = DateTime.now();

    final snapshot = await _firestore.collection('events').get();

    for (var doc in snapshot.docs) {
      final data = doc.data();

      final dateString = data['date'] ?? "";
      final timeString = data['time'] ?? "";

      try {
        //Parse date + time exactly as stored in Firestore
        final eventDate = DateFormat("MMM d, yyyy h:mm a").parse("$dateString $timeString");

        //Delete if more than 24 hours past
        if (now.isAfter(eventDate.add(const Duration(days: 1)))) {
          await doc.reference.delete();
          print("Deleted expired event: ${doc.id}");
        }
      } catch (e) {
        print("Date parsing error for event ${doc.id}: $e");
      }
    }
  }

  Future<List<UserProfileModel>> getUsersByIds(List<String> userIds) async {
  if (userIds.isEmpty) return [];
  
  final query = await FirebaseFirestore.instance
      .collection('users')
      .where(FieldPath.documentId, whereIn: userIds)
      .get();

  return query.docs
      .map(
        (doc) => UserProfileModel.fromFirestore(doc.data(), doc.id),
      )
      .toList();
  }

  Future<UserProfileModel?> loadUserProfileById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();

      if (!doc.exists || doc.data() == null) return null;

      return UserProfileModel.fromFirestore(doc.data()!, userId);
    } catch (e) {
      print("Error loading user profile: $e");
      return null;
    }
  }

  Future<List<Event>> getEventsCreatedByUser(String userId) async {
  try {
    final snapshot = await FirebaseFirestore.instance
        .collection('events')
        .where('creatorId', isEqualTo: userId)
        .get();

    return snapshot.docs
        .map((doc) => Event.fromFirestore(doc.id, doc.data()))
        .toList();
  } catch (e) {
    print("Error fetching user's events: $e");
    return [];
    }
  }

  //RSVP toggle logic
  Future<void> toggleRSVP(String eventId, String userId, List<String> currentList, String creatorIdFromEventModel,
  ) async {
    final docRef = _firestore.collection('events').doc(eventId);

    //Fetch most recent data
    final eventSnap = await docRef.get();
    final data = eventSnap.data() ?? {};

    //Creator ID from Firestore
    final creatorId = data['creatorId'] ?? creatorIdFromEventModel;

    //Current RSVPs from Firestore
    List<dynamic> rsvpsDynamic = data['rsvps'] ?? [];
    List<String> rsvps = rsvpsDynamic.map((e) => e.toString()).toList();

    //Ensure creator is first RSVP
    rsvps.remove(creatorId);   //remove duplicates or misplaced entries
    rsvps.insert(0, creatorId);

    //Creator cannot be removed
    if (userId == creatorId) {
      await docRef.update({'rsvps': rsvps});
      print("Creator cannot remove their RSVP. Creator pinned as first.");
      return;
    }

    //Standard RSVP Logic
    if (rsvps.contains(userId)) {
      rsvps.remove(userId);
    } else {
      rsvps.add(userId);
    }

    //Commit final list
    await docRef.update({'rsvps': rsvps});
  }
}
