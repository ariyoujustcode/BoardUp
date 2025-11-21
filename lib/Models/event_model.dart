class Event {
  String? id;
  String creatorId;
  String imageUrl;
  String title;
  String description;
  String date;
  String time;
  String locationName;
  String location;
  bool instructional;
  String skillLevel;
  String experienceLevel;
  String game;
  String gameGenre;
  String playtime;
  List<String> rsvps;
  int maxAttendees;

  Event({
    this.id,
    required this.creatorId,
    required this.imageUrl,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.locationName,
    required this.location,
    required this.instructional,
    required this.skillLevel,
    required this.experienceLevel,
    required this.game,
    required this.gameGenre,
    required this.playtime,
    required this.rsvps,
    required this.maxAttendees,
  });

  Event copyWith({
    String? id,
    String? creatorId,
    String? imageUrl,
    String? title,
    String? description,
    String? date,
    String? time,
    String? locationName,
    String? location,
    bool? instructional,
    String? skillLevel,
    String? experienceLevel,
    String? game,
    String? gameGenre,
    String? playtime,
    List<String>? rsvps,
    int? maxAttendees,
  }) {
    return Event(
      id: id ?? this.id,
      creatorId: creatorId ?? this.creatorId,
      imageUrl: imageUrl ?? this.imageUrl,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      locationName: locationName ?? this.locationName,
      location: location ?? this.location,
      instructional: instructional ?? this.instructional,
      skillLevel: skillLevel ?? this.skillLevel,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      game: game ?? this.game,
      gameGenre: gameGenre ?? this.gameGenre,
      playtime: playtime ?? this.playtime,
      rsvps: rsvps ?? this.rsvps,
      maxAttendees: maxAttendees ?? this.maxAttendees,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'creatorId': creatorId,
      'imageUrl': imageUrl,
      'title': title,
      'description': description,
      'date': date,
      'time': time,
      'locationName': locationName,
      'location': location,
      'instructional': instructional,
      'skillLevel': skillLevel,
      'experienceLevel': experienceLevel,
      'game': game,
      'gameGenre': gameGenre,
      'playtime': playtime,
      'rsvps': rsvps,
      'maxAttendees': maxAttendees,
    };
  }

  factory Event.fromFirestore(String id, Map<String, dynamic> data) {
    final rawInstructional = data['instructional'];

    bool instructionalValue;
    if (rawInstructional is bool) {
      instructionalValue = rawInstructional;
    } else if (rawInstructional is String) {
      instructionalValue = rawInstructional.toLowerCase() == 'true';
    } else {
      instructionalValue = false;
    }

    return Event(
      id: id,
      creatorId: data['creatorId'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      date: data['date'] ?? '',
      time: data['time'] ?? '',
      locationName: data['locationName'] ?? '',
      location: data['location'] ?? '',
      instructional: instructionalValue,
      skillLevel: data['skillLevel'] ?? '',
      experienceLevel: data['experienceLevel'] ?? '',
      game: data['game'] ?? '',
      gameGenre: data['gameGenre'] ?? '',
      playtime: data['playtime'] ?? '',
      rsvps: List<String>.from(data['rsvps'] ?? []),
      maxAttendees: data['maxAttendees'] ?? 0,
    );
  }
}
