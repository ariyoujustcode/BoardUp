import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Models/event_model.dart';

class FirebaseEventsRepository {
  final _eventsRef = FirebaseFirestore.instance.collection('events');
  final _auth = FirebaseAuth.instance;

  Future<List<Event>> fetchEvents() async {
    final snapshot = await _eventsRef.get();
    return snapshot.docs.map((doc) => Event.fromFirestore(doc.id, doc.data())).toList();
  }

  Future<void> addEvent(Event event) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    final eventWithCreator = event.copyWith(creatorId: user.uid);
    await _eventsRef.add(eventWithCreator.toMap());
  }

  Future<void> updateEvent(Event event) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    final docRef = _eventsRef.doc(event.id);
    final snapshot = await docRef.get();

    if (!snapshot.exists) throw Exception("Event not found");
    if (snapshot['creatorId'] != user.uid) {
      throw Exception("You are not authorized to edit this event");
    }

    await docRef.update(event.toMap());
  }

  Future<void> deleteEvent(String id) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    final docRef = _eventsRef.doc(id);
    final snapshot = await docRef.get();

    if (!snapshot.exists) throw Exception("Event not found");
    if (snapshot['creatorId'] != user.uid) {
      throw Exception("You are not authorized to delete this event");
    }

    await docRef.delete();
  }
}
