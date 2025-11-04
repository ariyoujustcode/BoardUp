import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class UserSettingsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId {
    final user = _auth.currentUser;
    if (user == null) throw Exception("No user logged in");
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _settingsCollection =>
      _firestore.collection('users').doc(_userId).collection('settings');

  //Load all user settings into a map: { settingName: enabled }
  Future<Map<String, bool>> fetchUserSettings() async {
    try {
      final snapshot = await _settingsCollection.get();
      if (snapshot.docs.isEmpty) return {};
      return {
        for (var doc in snapshot.docs)
          doc.id: (doc.data()['enabled'] ?? false) as bool
      };
    } catch (e) {
      debugPrint("Error fetching user settings: $e");
      return {};
    }
  }

  //Save a single setting (e.g. Dark Mode toggle)
  Future<void> setUserSetting(String name, bool enabled) async {
    try {
      await _settingsCollection.doc(name).set({'enabled': enabled});
    } catch (e) {
      debugPrint("Error saving setting '$name': $e");
    }
  }
}
