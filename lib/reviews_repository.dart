import 'package:cloud_firestore/cloud_firestore.dart';
import 'Models/reviews_page_model.dart';
import 'dart:io';
import 'package:flutter/foundation.dart'; //debugPrint
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';


abstract class ReviewPageRepository {
   Future<List<Game>> getGameReviews();
  
}

class FirebaseCollections {
  static final games = FirebaseFirestore.instance.collection('games');
}

class FirebaseReviewsRepository {
  final _collection = FirebaseCollections.games;

  /// Fetch reviews for all games
  Future<List<Game>> fetchGamesWithReviews() async {
    final snapshot = await _collection.get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      final reviewsData = List<Map<String, dynamic>>.from(data['reviews'] ?? []);
      final reviews = reviewsData
          .map((r) => Review(rating: r['rating'], comment: r['comment']))
          .toList();

      return Game(
        name: data['name'] ?? '',
        description: data['description'] ?? '',
        reviews: reviews,
      );
    }).toList();
  }
}
//Future<List<Game>> fetchGamesWithReviews() async {

  //TODO
  //Get games collection from my games page/firebase
  //
  //
  // get name
  // description
  // reviews
       
//}

Future<void> addReview(String gameName, Review review) async {
  //TODO
  //move review logic to add to firebase
}