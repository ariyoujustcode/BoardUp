import '../Models/event_model.dart';

class EventsPresenter {
  // Mock event data for now
  List<Event> getEvents() {
    return [
      Event(
        imageUrl: 'https://example.com/event1.jpg',
        title: 'League of Legends Tournament',
        subtitle: '5v5 Regional Playoffs',
        description:
            'Join us for the annual regional playoffs featuring top collegiate teams.',
        date: 'November 5, 2025',
        time: '3:00 PM',
        location: 'UMD Esports Arena',
      ),
      Event(
        imageUrl: 'https://example.com/event2.jpg',
        title: 'Rocket League Showdown',
        subtitle: 'Intercollegiate Finals',
        description:
            'Watch the top Rocket League teams compete for the championship title.',
        date: 'November 12, 2025',
        time: '5:00 PM',
        location: 'Online - Twitch Stream',
      ),
    ];
  }
}
