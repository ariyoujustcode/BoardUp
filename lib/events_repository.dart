import 'package:cloud_firestore/cloud_firestore.dart';
import '../Models/event_model.dart';

class FirebaseEventsRepository {
  final _eventsRef = FirebaseFirestore.instance.collection('events');

  // Fetch all events
  Future<List<Event>> fetchEvents() async {
    final snapshot = await _eventsRef.get();
    return snapshot.docs
        .map((doc) => Event.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  // Add new event (Firebase will generate ID automatically)
  Future<void> addEvent(Event event) async {
    await _eventsRef.add(event.toMap());
  }

  // Update an existing event
  Future<void> updateEvent(Event event) async {
    if (event.id != null) {
      await _eventsRef.doc(event.id).update(event.toMap());
    }
  }

  // Delete event
  Future<void> deleteEvent(String id) async {
    await _eventsRef.doc(id).delete();
  }
}
