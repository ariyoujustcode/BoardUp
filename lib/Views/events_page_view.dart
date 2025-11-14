import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../Models/event_model.dart';
import '../Presenters/events_page_presenter.dart';
import 'edit_event_view.dart';

class EventsPageView extends StatefulWidget {
  const EventsPageView({super.key, required this.title});
  final String title;

  @override
  State<EventsPageView> createState() => _EventsPageViewState();
}

class _EventsPageViewState extends State<EventsPageView> {
  final EventsPresenter _presenter = EventsPresenter();
  final _auth = FirebaseAuth.instance;
  late Future<List<Event>> _eventsFuture;

  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = _auth.currentUser?.uid;
    _loadEvents();
  }

  void _loadEvents() {
    setState(() {
      _eventsFuture = _presenter.loadEvents();
    });
  }

  void _navigateToEditPage({Event? event}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditEventView(
          presenter: _presenter,
          existingEvent: event,
        ),
      ),
    );
    _loadEvents();
  }

  Future<void> _deleteEvent(Event event) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Event'),
        content: Text('Are you sure you want to delete "${event.title}"?'),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm == true && event.id != null) {
      await _presenter.deleteEvent(event.id!);
      _loadEvents();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted "${event.title}"')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<List<Event>>(
        future: _eventsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final events = snapshot.data ?? [];
          if (events.isEmpty) {
            return const Center(child: Text('No events available.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              final isOwner = event.creatorId == _currentUserId;
              final isFull = event.rsvps.length >= event.maxAttendees;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                      child: Image.network(
                        event.imageUrl,
                        height: 250,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(
                          height: 250,
                          child: Center(child: Icon(Icons.broken_image)),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title + Owner Controls
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  event.title,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (isOwner)
                                Column(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      tooltip: 'Edit Event',
                                      onPressed: () => _navigateToEditPage(event: event),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      tooltip: 'Delete Event',
                                      onPressed: () => _deleteEvent(event),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          //Instructional badge
                          if (event.instructional)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                "Instructional Event",
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          const SizedBox(height: 10),
                          Text(event.description),
                          const SizedBox(height: 10),
                          Text('Game: ${event.game} • Genre: ${event.gameGenre}'),
                          const SizedBox(height: 6),
                          Text('Game Difficulty: ${event.skillLevel} • Host Experience: ${event.experienceLevel}'),
                          const SizedBox(height: 16),
                          //Date
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 20),
                              const SizedBox(width: 8),
                              Text('${event.date} • ${event.time}'),
                            ],
                          ),
                          const SizedBox(height: 10),
                          //Location name
                          Row(
                            children: [
                              const Icon(Icons.home_filled, size: 20),
                              const SizedBox(width: 8),
                              Text(event.locationName),
                            ],
                          ),
                          const SizedBox(height: 10),
                          //Coordinates
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 20),
                              const SizedBox(width: 8),
                              Text(event.location),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainer.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: colorScheme.outlineVariant,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.people,
                                  size: 22,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 10),
                                //RSVP Count
                                Expanded(
                                  child: Text(
                                    "${event.rsvps.length} / ${event.maxAttendees}",
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                //RSVP Button
                                ElevatedButton(
                                  onPressed: (isFull || isOwner)
                                      ? null
                                      : () async {
                                          await _presenter.toggleRSVP(
                                              event.id!,
                                              _currentUserId!,
                                              event.rsvps,
                                              event.creatorId);
                                          _loadEvents();
                                        },
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(80, 36),
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Text(
                                    isOwner ? "HOST" : (isFull ? "FULL" : "RSVP"),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: _currentUserId != null
          ? FloatingActionButton.extended(
              onPressed: () => _navigateToEditPage(),
              label: const Text('Create Event'),
              icon: const Icon(Icons.add),
            )
          : null,
    );
  }
}
