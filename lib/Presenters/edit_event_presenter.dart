import '../Models/event_model.dart';
import 'events_page_presenter.dart';

class EditEventPresenter {
  final EventsPresenter eventsPresenter;
  final Event? existingEvent;

  EditEventPresenter({
    required this.eventsPresenter,
    this.existingEvent,
  });

  void saveEvent(Event event) {
    if (existingEvent == null) {
      eventsPresenter.addEvent(event);
    } else {
      eventsPresenter.updateEvent(event);
    }
  }
}
