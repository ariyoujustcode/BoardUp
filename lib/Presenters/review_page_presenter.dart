import 'package:commit_crew_project/reviews_repository.dart';

import '../Models/reviews_page_model.dart';
import '../reviews_repository.dart';
import 'package:flutter/material.dart';

abstract class ReviewsView {
  void refresh();
  void showError(String message);
}

class ReviewsPresenter {
  final ReviewsView view;
  final FirebaseReviewsRepository repository;

  ReviewsPresenter(this.view) : repository = FirebaseReviewsRepository();

  List<Game> _games = [];
  List<Game> get games => _games;

  Future<void> loadGames() async {
    //TODO
    //Get gaames from firebase
  }

  Future<void> addReview(int gameIndex, int rating, String comment) async {
    if (rating < 1 || rating > 10 || comment.trim().isEmpty) {
      view.showError('Invalid rating or comment.');
      return;
    }
  }
}