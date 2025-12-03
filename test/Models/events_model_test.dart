import 'package:flutter_test/flutter_test.dart';
import 'package:commit_crew_project/Models/event_model.dart';

void main () {
  group('EventModel', () {
    test('toMap returns correct map', () {
      final model = Event(
        creatorId: 'host123',
        imageUrl: 'https://images.unsplash.com/photo-1629760946220-5693ee4c46ac?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8Qm9hcmQlMjBHYW1lc3xlbnwwfHwwfHx8MA%3D%3D',
        title: 'Game Night',
        description: 'Join us for a fun game night!',
        date: '2024-07-15',
        time: '19:00',
        locationName: 'The Game Spot',
        location: '123 Fun St',
        instructional: true,
        skillLevel: '5',
        experienceLevel: '6',
        game: 'Catan',
        gameGenre: 'Strategy',
        playtime: '40',
        rsvps: ['user1', 'user2'],
        maxAttendees: 6,
      );

      final map = model.toMap();

      expect(map['creatorId'], 'host123');
      expect(map['imageUrl'], 'https://images.unsplash.com/photo-1629760946220-5693ee4c46ac?w=700&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8Qm9hcmQlMjBHYW1lc3xlbnwwfHwwfHx8MA%3D%3D');
      expect(map['title'], 'Game Night');
      expect(map['description'], 'Join us for a fun game night!');
      expect(map['date'], '2024-07-15');
      expect(map['time'], '19:00');
      expect(map['locationName'], 'The Game Spot');
      expect(map['location'], '123 Fun St');
      expect(map['instructional'], true);
      expect(map['skillLevel'], '5');
      expect(map['experienceLevel'], '6');
      expect(map['game'], 'Catan');
      expect(map['gameGenre'], 'Strategy');
      expect(map['playtime'], '40');
      expect(map['rsvps'], ['user1', 'user2']);
      expect(map['maxAttendees'], 6);
    });

    test('fromFirestore handles missing fields', () {
      final data = {'title': 'Study Group'};
      final model = Event.fromFirestore('002', data as Map<String, dynamic>);

      expect(model.title, 'Study Group');
      expect(model.description, '');
      expect(model.rsvps, isEmpty);
      expect(model.id, '002');
    });
  });
}