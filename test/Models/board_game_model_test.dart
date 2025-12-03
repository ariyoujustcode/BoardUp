import 'package:flutter_test/flutter_test.dart'; 
import 'package:commit_crew_project/Models/board_game_model.dart';

void main () {
  group('BoardGameModel', () {
    test('toMap returns correct map', () {
      final model = BoardGame(
        id: 'bg123',
        name: 'Catan',
        description: 'A popular strategy board game.',
        genre: 'Strategy',
        imageUrl: 'https://example.com/catan.jpg',
        age: '10+',
        playerCount: '3-4',
        playtime: '60',
        complexity: '5',
        rating: '6.5',
      );

      final map = model.toMap();

      expect(map['name'], 'Catan');
      expect(map['description'], 'A popular strategy board game.');
      expect(map['genre'], 'Strategy');
      expect(map['imageUrl'], 'https://example.com/catan.jpg');
      expect(map['age'], '10+');
      expect(map['playerCount'], '3-4');
      expect(map['playtime'], '60');
      expect(map['complexity'], '5');
      expect(map['rating'], '6.5');
    });

    test('fromFirestore handles missing fields', () {
      final data = {'name': 'Monopoly'};
      final model = BoardGame.fromFirestore(data, '001');

      expect(model.id, '001');
      expect(model.name, 'Monopoly');
      expect(model.genre, '');
      expect(model.description, '');
      expect(model.age, '');
      expect(model.playerCount, '');
      expect(model.playtime, '');
      expect(model.complexity, '');
      expect(model.rating, '');
      expect(model.imageUrl, '');
    });
  });
}