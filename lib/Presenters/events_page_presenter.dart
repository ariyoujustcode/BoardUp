import '../Models/event_model.dart';
import '../events_repository.dart';

class EventsPresenter {
  final FirebaseEventsRepository _repository = FirebaseEventsRepository();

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
}
