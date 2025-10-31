class Event {
  String? id;
  String imageUrl;
  String title;
  String subtitle;
  String description;
  String date;
  String time;
  String location;

  Event({
    this.id,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.date,
    required this.time,
    required this.location,
  });

  // Firestore serialization helpers
  Map<String, dynamic> toMap() {
    return {
      'imageUrl': imageUrl,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'date': date,
      'time': time,
      'location': location,
    };
  }

  factory Event.fromFirestore(String id, Map<String, dynamic> data) {
    return Event(
      id: id,
      imageUrl: data['imageUrl'] ?? '',
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      description: data['description'] ?? '',
      date: data['date'] ?? '',
      time: data['time'] ?? '',
      location: data['location'] ?? '',
    );
  }
}
