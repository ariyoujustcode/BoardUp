import 'dart:io';
import 'package:flutter/foundation.dart'; //debugPrint
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'Models/user_profile_model.dart';
import 'Models/board_game_model.dart';

abstract class ProfilePageRepository {
  Future<UserProfileModel?> getUserProfile();
  Future<void> setUserProfile(UserProfileModel profile);
  Future<String> uploadProfileImage(File image);
  String get userId;
}

class FirebaseProfilePageRepository implements ProfilePageRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  String get userId {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception("No user logged in");
    }
    return user.uid;
  }

  @override
  Future<UserProfileModel?> getUserProfile() async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return UserProfileModel.fromFirestore(doc.data()!, userId);
    } catch (e) {
      debugPrint("Error fetching user profile: $e");
      return null;
    }
  }

  Future<UserProfileModel?> getUserProfileById(String userId) async {
  final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .get();

  if (!doc.exists) return null;

  return UserProfileModel.fromFirestore(doc.data()!, doc.id);
}

  @override
  Future<void> setUserProfile(UserProfileModel profile) async {
    try {
      await _firestore.collection('users').doc(userId).set(profile.toMap());
    } catch (e) {
      debugPrint("Error saving user profile: $e");
      rethrow;
    }
  }

  @override
  Future<String> uploadProfileImage(File image) async {
    try {
      final ref = _storage.ref().child('profile_images/$userId.jpg');
      await ref.putFile(image);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint("Error uploading image: $e");
      rethrow;
    }
  }

  Future<List<BoardGame>> getAllBoardGames() async {
    final snapshot = await FirebaseFirestore.instance.collection('games').get();
    return snapshot.docs
        .map((doc) => BoardGame.fromFirestore(doc.data(), doc.id))
        .toList();
  }

}
