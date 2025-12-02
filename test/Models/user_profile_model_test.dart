import 'package:flutter_test/flutter_test.dart';
import 'package:commit_crew_project/Models/user_profile_model.dart';

void main() { 
  group('UserProfileModel', () {
    test('toMap returns correct map', () {
      final model = UserProfileModel(
        userId: '123',
        email: 'guest@example.com',
        username: 'Alice',
        description: 'Hi there!',
        profileImagePath: '/img.png',
        favoriteGames: ['Chess', 'Catan'],
        favoriteGameGenres: ['Strategy', 'Casual'],
      );

      final map = model.toMap();

      expect(map['username'], 'Alice');
      expect(map['favoriteGames'], ['Chess', 'Catan']);
      expect(map['favoriteGameGenres'], ['Strategy', 'Casual']);
    });

    test('fromFirestore handles missing fields', () {
      final data = {'username': 'Bob'};
      final model = UserProfileModel.fromFirestore(data, '456');

      expect(model.username, 'Bob');
      expect(model.description, '');
      expect(model.favoriteGames, isEmpty);
      expect(model.userId, '456');
    });
  });
}
