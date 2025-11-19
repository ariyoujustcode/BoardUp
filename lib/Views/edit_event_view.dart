import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import '../Models/event_model.dart';
import '../Presenters/events_page_presenter.dart';
import '../Views/map_view.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditEventView extends StatefulWidget { 
  final EventsPresenter presenter;
  final Event? existingEvent;  

  const EditEventView({
    super.key,
    required this.presenter,
    this.existingEvent,
  });

  @override
  State<EditEventView> createState() => _EditEventViewState();
}

class _EditEventViewState extends State<EditEventView> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _imageController;
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _dateTimeController;
  late TextEditingController _locationNameController;
  late TextEditingController _locationController;
  late TextEditingController _skillLevelController;
  late TextEditingController _experienceLevelController;
  late TextEditingController _maxAttendeesController;

  DateTime? _selectedDateTime;
  String? _selectedGame;
  String? _selectedGenre;
  bool _instructional = false;
  List<String> _rsvps = [];

  //Replace from Firebase or API if added
  final List<String> _games = [
    "7 Wonders", "Axis and Allies 1942", "Carcassonne", "Catan",
    "Dominion", "King of Tokyo", "Monopoly", "Splendor",
    "Ticket to Ride", "Twilight Imperium",
  ];

  final List<String> _genres = [
    "Abstract", "Adventure", "Area Control", "Card Game", "Cooperative",
    "Deck-Building", "Dice Game", "Economic", "Engine-Building", "Family",
    "Legacy", "Party", "Puzzle", "Social Deduction", "Strategy", "Thematic",
    "Tile Placement", "Trivia", "War", "Worker Placement",
  ];

  @override
  void initState() {
    super.initState();

    _imageController = TextEditingController();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _dateTimeController = TextEditingController();
    _locationNameController = TextEditingController();
    _locationController = TextEditingController();
    _skillLevelController = TextEditingController();
    _experienceLevelController = TextEditingController();
    _maxAttendeesController = TextEditingController();

    if (widget.existingEvent != null) {
      final event = widget.existingEvent!;

      _selectedGame = event.game;
      _selectedGenre = event.gameGenre;
      _instructional = event.instructional;
      _rsvps = List<String>.from(event.rsvps);

      try {
        DateTime datePart;
        if (event.date.contains('-')) {
          datePart = DateFormat('yyyy-MM-dd').parse(event.date);
        } else {
          datePart = DateFormat('MMM d, yyyy').parse(event.date);
        }

        final parsedTime = _parseTimeOfDay(event.time);
        _selectedDateTime = DateTime(
          datePart.year,
          datePart.month,
          datePart.day,
          parsedTime.hour,
          parsedTime.minute,
        );
      } catch (_) {
        _selectedDateTime = DateTime.now();
      }

      _imageController.text = event.imageUrl;
      _titleController.text = event.title;
      _descriptionController.text = event.description;
      _locationController.text = event.location;
      _locationNameController.text = event.locationName;
      _skillLevelController.text = event.skillLevel;
      _experienceLevelController.text = event.experienceLevel;
      _maxAttendeesController.text = widget.existingEvent!.maxAttendees.toString();

      _dateTimeController.text =
          "${DateFormat('MMM d, yyyy').format(_selectedDateTime!)} • ${DateFormat('h:mm a').format(_selectedDateTime!)}";
    }
  }

  @override
  void dispose() {
    _imageController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _dateTimeController.dispose();
    _locationNameController.dispose();
    _locationController.dispose();
    _skillLevelController.dispose();
    _experienceLevelController.dispose();
    _maxAttendeesController.dispose();
    super.dispose();
  }

  TimeOfDay _parseTimeOfDay(String timeString) {
    String cleaned = timeString.trim().toUpperCase();
      cleaned = cleaned
        .replaceAll('.', '')
        .replaceAll('AM', ' AM')
        .replaceAll('PM', ' PM')
        .replaceAll(RegExp(r'\s+'), ' ');

    final formats = [
      DateFormat('h:mm a'),
      DateFormat('hh:mm a'),
      DateFormat('h:mma'),
      DateFormat('H:mm'),
    ];

    for (final format in formats) {
      try {
        final dt = format.parse(cleaned);
        return TimeOfDay.fromDateTime(dt);
      } catch (_) {}
    }

    return const TimeOfDay(hour: 12, minute: 0);
  }

  TimeOfDay? _tryParseTimeOfDay(String timeString) {
    try {
      final format = DateFormat.jm();
      final dt = format.parse(timeString);
      return TimeOfDay.fromDateTime(dt);
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final initialDate = _selectedDateTime ?? now;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );

    if (pickedDate == null) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );

    if (pickedTime == null) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    setState(() {
      _selectedDateTime = combined;
      _dateTimeController.text =
          "${DateFormat('MMM d, yyyy').format(combined)} • ${DateFormat('h:mm a').format(combined)}";
    });
  }

  Future<void> _saveEvent() async {

    final userId = FirebaseAuth.instance.currentUser!.uid;

    if (_formKey.currentState!.validate()) {
      final eventDateTime = _selectedDateTime ??
          (widget.existingEvent != null
              ? _combineExistingDateTime(widget.existingEvent!)
              : DateTime.now());

      final event = Event(
        id: widget.existingEvent?.id,
        creatorId: widget.existingEvent?.creatorId ?? '',
        imageUrl: _imageController.text,
        title: _titleController.text,
        description: _descriptionController.text,
        date: DateFormat('MMM d, yyyy').format(eventDateTime),
        time: DateFormat('h:mm a').format(eventDateTime),
        locationName: _locationNameController.text,
        location: _locationController.text,
        instructional: _instructional,
        skillLevel: _skillLevelController.text,
        experienceLevel: _experienceLevelController.text,
        game: _selectedGame ?? "",
        gameGenre: _selectedGenre ?? "",
        rsvps: widget.existingEvent?.rsvps ?? [userId],
        maxAttendees: int.parse(_maxAttendeesController.text),
      );

      if (widget.existingEvent == null) {
        await widget.presenter.addEvent(event);
      } else {
        await widget.presenter.updateEvent(event);
      }

      if (mounted) Navigator.pop(context);
    }
  }

  DateTime _combineExistingDateTime(Event event) {
    try {
      DateTime datePart;
      if (event.date.contains('-')) {
        datePart = DateFormat('yyyy-MM-dd').parse(event.date);
      } else {
        datePart = DateFormat('MMM d, yyyy').parse(event.date);
      }

      final timePart = _tryParseTimeOfDay(event.time) ??
          TimeOfDay(hour: 12, minute: 0);

      return DateTime(
        datePart.year,
        datePart.month,
        datePart.day,
        timePart.hour,
        timePart.minute,
      );
    } catch (_) {
      return DateTime.now();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingEvent != null;

    return Scaffold( //TODO: Clean up UI
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Event' : 'Create Event'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _imageController,
                decoration: const InputDecoration(labelText: 'Image URL'),
              ),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => value!.isEmpty ? 'Enter a title' : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 2,
              ),
              DropdownButtonFormField<String>( //TODO:Grab games from API and auto select Genre based on game
                value: _selectedGame,
                decoration: const InputDecoration(labelText: 'Select Game'),
                items: _games.map((g) => DropdownMenuItem(value: g, child: Text(g),)).toList(),
                onChanged: (value) => setState(() => _selectedGame = value),
                validator: (value) =>
                    value == null ? "Please select a game" : null,
              ),
              DropdownButtonFormField<String>(
                value: _selectedGenre,
                decoration: const InputDecoration(labelText: 'Select Game Genre'),
                items: _genres.map((g) => DropdownMenuItem(value: g, child: Text(g),)).toList(),
                onChanged: (value) => setState(() => _selectedGenre = value),
                validator: (value) =>
                    value == null ? "Please select a genre" : null,
              ),
              SwitchListTile(
                title: const Text("Is The Event Instructional?"),
                value: _instructional,
                onChanged: (value) {
                  setState(() {
                    _instructional = value;
                  });
                },
              ),
              TextFormField(
                controller: _skillLevelController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration:
                    const InputDecoration(labelText: 'Game Difficulty: (1-10)'),
              ),
              TextFormField(
                controller: _experienceLevelController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Your Experience Level: (1-10)'),
              ),
              //RSVP Counter (read-only)
              if (widget.existingEvent != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: Text(
                    "Current RSVPs: ${_rsvps.length}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              //Max Attendees
              TextFormField(
                controller: _maxAttendeesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Maximum Attendees',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Enter a max attendee limit";
                  final max = int.tryParse(value);
                  if (max == null) return "Enter a valid number";
                  //ensure max is >= existing RSVP count
                  if (max < _rsvps.length) {
                    return "Cannot set max attendees below current RSVPs (${_rsvps.length})";
                  }
                  return null;
                },
              ),
              //Date Time Picker
              TextFormField(
                controller: _dateTimeController,
                decoration: const InputDecoration(
                  labelText: 'Date & Time',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: _pickDateTime,
                validator: (value) =>
                    value!.isEmpty ? 'Select date & time' : null,
              ),
              //Location Name
              TextFormField(
                controller: _locationNameController,
                decoration: const InputDecoration(
                  labelText: 'Location Name',
                  suffixIcon: Icon(Icons.location_city),
                ),
              ),
              //Map Picker
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Location Coordinates',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.map),
                    onPressed: () async {
                      LatLng? initialLoc;
                      final parts = _locationController.text.split(',');
                      if (parts.length == 2) {
                        try {
                          initialLoc = LatLng(
                            double.parse(parts[0].trim()),
                            double.parse(parts[1].trim()),
                          );
                        } catch (_) {}
                      }
                      final selectedLocation = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              MapView(initialLocation: initialLoc),
                        ),
                      );
                      if (selectedLocation != null) {
                        setState(() {
                          _locationController.text =
                              '${selectedLocation.latitude.toStringAsFixed(5)}, ${selectedLocation.longitude.toStringAsFixed(5)}';
                        });
                      }
                    },
                  ),
                ),
                validator: (value) => value!.isEmpty ? 'Select a location' : null,
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: Text(isEditing ? 'Save Changes' : 'Create Event'),
              onPressed: _saveEvent,
            ),
          ),
        ),
      ),
    );
  }
}
