class Review {
  final int rating;
  final String comment;

  Review({required this.rating, required this.comment});

  Map<String, dynamic> toMap() => {
        'rating': rating,
        'comment': comment,
      };
}

class Game {
  final String name;
  final String description;
  final List<Review> reviews;

  Game({required this.name, required this.description, required this.reviews});
}