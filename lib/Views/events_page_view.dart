import 'package:commit_crew_project/Views/readonly_profile_page_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../Models/event_model.dart';
import '../Presenters/events_page_presenter.dart';
import 'edit_event_view.dart';

//TODO: Allow creator of event to remove attendees
class EventsPageView extends StatefulWidget { 
  const EventsPageView({
    super.key,
    required this.title,
    this.focusEventId,
  });

  final String title;
  final String? focusEventId;

  @override
  State<EventsPageView> createState() => _EventsPageViewState();
}

class _EventsPageViewState extends State<EventsPageView> {
  final EventsPresenter _presenter = EventsPresenter();
  final _auth = FirebaseAuth.instance;

  late Future<List<Event>> _eventsFuture;
  String? _currentUserId;

  final ScrollController _scrollController = ScrollController();
  int? _focusIndex; //Which event should be highlighted

  @override
  void initState() {
    super.initState();
    _setupAuthListener();
    _loadEvents(); //ensure the Future is set before first build
    _initialize();
  }

  void _setupAuthListener() {
    _auth.authStateChanges().listen((user) {
      if (mounted) {
        setState(() {
          _currentUserId = user?.uid;
          _loadEvents();
        });
      }
    });
  }

  void _initialize() async {
    await _presenter.deleteExpiredEvents(); 
    _loadEvents(); 
  }
  
  void _loadEvents() {
    _eventsFuture = _presenter.loadEvents();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  //Find event index and scroll to it
  void _scrollToFocusedEvent(List<Event> events) {
    if (widget.focusEventId == null) return;

    final index = events.indexWhere((e) => e.id == widget.focusEventId);
    if (index == -1) return;

    _focusIndex = index;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        index * 565, //Approximate height per card
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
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
    if (!mounted) return;
    setState(() {
      _loadEvents();
    });
  }

  void _showAttendees(Event event) async {
    final attendees = await _presenter.getUsersByIds(event.rsvps);

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, modalSetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Attendees (${attendees.length}/${event.maxAttendees})",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    if (attendees.isEmpty)
                      const Text("No attendees yet.")
                    else
                      ...attendees.map((user) {
                        final isCreator = user.userId == event.creatorId;
                        final isEventCreator = _currentUserId == event.creatorId;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: user.profileImagePath.isNotEmpty
                                ? NetworkImage(user.profileImagePath)
                                : null,
                            child: user.profileImagePath.isEmpty
                                ? const Icon(Icons.person)
                                : null,
                          ),
                          title: Row(
                            children: [
                              Text(user.username),
                              if (isCreator)
                                Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    "HOST",
                                    style: TextStyle(
                                      color: Colors.orange,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          trailing: (isEventCreator && !isCreator)
                              ? IconButton(
                                  icon: const Icon(Icons.remove_circle,
                                      color: Colors.redAccent),
                                  tooltip: 'Remove attendee',
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text('Remove attendee'),
                                        content: Text('Remove ${user.username} from this event?'),
                                        actions: [
                                          TextButton(
                                              onPressed: () => Navigator.pop(ctx, false),
                                              child: const Text('Cancel')),
                                          TextButton(
                                              onPressed: () => Navigator.pop(ctx, true),
                                              child: const Text('Remove', style: TextStyle(color: Colors.red))),
                                        ],
                                      ),
                                    );
                                    if (confirm != true) return;
                                    // Call presenter to remove the attendee (toggle will remove if present)
                                    await _presenter.toggleRSVP(
                                      event.id!,
                                      user.userId,
                                      event.rsvps,
                                      event.creatorId,
                                    );
                                    // Update local modal list and refresh main list
                                    modalSetState(() {
                                      attendees.removeWhere((u) => u.userId == user.userId);
                                    });
                                    if (mounted) {
                                      setState(() {
                                        _loadEvents();
                                      });
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('${user.username} removed')),
                                      );
                                    }
                                  },
                                )
                              : null,
                          onTap: () async {
                            final profile = await _presenter.loadUserProfileById(user.userId);
                            if (profile == null) return;
                            if (!mounted) return;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReadOnlyProfilePageView(user: profile),
                              ),
                            );
                          },
                        );
                      }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) { 
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              setState(() {
                _loadEvents();
              });
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Event>>(
        future: _eventsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('No events available.'));
          }

          final events = snapshot.data!;

          //scroll to event after list loads
          _scrollToFocusedEvent(events);

          return ListView.builder(
            controller: _scrollController, 
            padding: const EdgeInsets.all(12),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              final isOwner = event.creatorId == _currentUserId;
              final isFull = event.rsvps.length >= event.maxAttendees;
              final hasRSVPd = event.rsvps.contains(_currentUserId);

              final highlight = index == _focusIndex; 

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: highlight
                      ? Border.all(color: Colors.amber, width: 3)
                      : null,
                ),
                child: _buildEventCard(
                  context,
                  theme,
                  colorScheme,
                  event,
                  isOwner,
                  isFull,
                  hasRSVPd,
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: _currentUserId != null
          ? FloatingActionButton (
              onPressed: () => _navigateToEditPage(),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildEventCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    Event event,
    bool isOwner,
    bool isFull,
    bool hasRSVPd,
  ) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //Image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Image.network(
              event.imageUrl,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox(
                height: 220,
                child: Center(child: Icon(Icons.broken_image)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //Title + edit/delete
                Row(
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
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () => _navigateToEditPage(event: event),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red, size: 20),
                            onPressed: () => _deleteEvent(event),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                //Description row w/ instructional badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (event.instructional)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          "Instructional",
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        event.description,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                //Game Info
                Row(
                  children: [
                    Icon(Icons.casino, size: 18, color: colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "${event.game} • ${event.gameGenre} • Playtime: ${event.playtime} Minutes • Difficulty: ${event.skillLevel} • Host Experience: ${event.experienceLevel}",
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                //Date Time
                Row(
                  children: [
                    Icon(Icons.calendar_month,
                        size: 18, color: colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "${event.date} • ${event.time}",
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                //Location
                Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 18, color: colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "${event.locationName} • ${event.location}",
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                //Attendee Row
                InkWell(
                  onTap: () => _showAttendees(event),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: colorScheme.surface.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colorScheme.outlineVariant,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.people,
                            size: 20, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "${event.rsvps.length} / ${event.maxAttendees}",
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        //RSVP button
                        ElevatedButton(
                          onPressed: (isOwner || _currentUserId == null)
                              ? null
                              : (!hasRSVPd && isFull)
                                  ? null
                                  : () async {
                                      await _presenter.toggleRSVP(
                                        event.id!,
                                        _currentUserId!,
                                        event.rsvps,
                                        event.creatorId,
                                      );
                                      if (!mounted) return;
                                      setState(() {
                                        _loadEvents();
                                      });
                                    },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(75, 34),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            isOwner
                                ? "HOST"
                                : !hasRSVPd && isFull
                                    ? "FULL"
                                    : hasRSVPd
                                        ? "CANCEL"
                                        : "RSVP",
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
