class Comment {
  final String text;

  Comment({required this.text});

  factory Comment.fromJson(dynamic data) {
    return Comment(text: data as String);
  }

  String toJson() => text;
}

class Review {
  final int rating;
  final String comment;
  final List<Comment> comments;

  Review({
    required this.rating,
    required this.comment,
    required this.comments,
  });

  factory Review.fromJson(Map<String, dynamic> data) {
    final commentsData = data['comments'] as List<dynamic>? ?? [];
    return Review(
      rating: data['rating'] ?? 0,
      comment: data['comment'] ?? '',
      comments: commentsData.map((c) => Comment.fromJson(c)).toList(),
    );
  }

   Map<String, dynamic> toMap() => {
        'rating': rating,
        'comment': comment,
        'comments': comments.map((c) => c.toJson()).toList(),
      };
}

class Game {
  final String name;
  final String description;
  final List<Review> reviews;

  Game({
    required this.name,
    required this.description,
    required this.reviews,
  });

  factory Game.fromJson(String name, Map<String, dynamic> data) {
    final reviewsData = data['Reviews'] as List<dynamic>? ?? [];
    return Game(
      name: name,
      description: data['Description'] ?? '',
      reviews:
          reviewsData.map((r) => Review.fromJson(r as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'Description': description,
        'Reviews': reviews.map((r) => r.toMap()).toList(),
      };
}