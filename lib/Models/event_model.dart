class Event {
  String? id;
  String creatorId; 
  String imageUrl;
  String title;
  String subtitle;
  String description;
  String date;
  String time;
  String locationName;
  String location;

  Event({
    this.id,
    required this.creatorId,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.date,
    required this.time,
    required this.locationName,
    required this.location,
  });

  Map<String, dynamic> toMap() {
    return {
      'creatorId': creatorId,
      'imageUrl': imageUrl,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'date': date,
      'time': time,
      'locationName': locationName,
      'location': location,
    };
  }

  factory Event.fromFirestore(String id, Map<String, dynamic> data) {
    return Event(
      id: id,
      creatorId: data['creatorId'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      description: data['description'] ?? '',
      date: data['date'] ?? '',
      time: data['time'] ?? '',
      locationName: data['locationName'] ?? '',
      location: data['location'] ?? '',
    );
  }

  Event copyWith({
    String? id,
    String? creatorId,
    String? imageUrl,
    String? title,
    String? subtitle,
    String? description,
    String? date,
    String? time,
    String? locationName,
    String? location,
  }) {
    return Event(
      id: id ?? this.id,
      creatorId: creatorId ?? this.creatorId,
      imageUrl: imageUrl ?? this.imageUrl,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      locationName: locationName ?? this.locationName,
      location: location ?? this.location,
    );
  }
}
