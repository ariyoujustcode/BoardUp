import 'package:commit_crew_project/board_games_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import '../Models/event_model.dart';
import '../Presenters/events_page_presenter.dart';
import '../Views/map_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Models/board_game_model.dart';

class EditEventView extends StatefulWidget {
  final EventsPresenter presenter;
  final Event? existingEvent;

  const EditEventView({super.key, required this.presenter, this.existingEvent});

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
  late TextEditingController _genreController;
  late TextEditingController _playtimeController;

  DateTime? _selectedDateTime;
  bool _instructional = false;
  List<String> _rsvps = [];

  final FirebaseBoardGamesRepository _gamesRepo =
      FirebaseBoardGamesRepository();
  List<BoardGame> _availableGames = [];
  BoardGame? _selectedGame;
  bool _loadingGames = true;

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
    _genreController = TextEditingController();
    _playtimeController = TextEditingController();

    _loadGamesFromFirestore();

    if (widget.existingEvent != null) _loadExistingEventData();
  }

  Future<void> _loadGamesFromFirestore() async {
    final games = await _gamesRepo.fetchBoardGames();

    setState(() {
      _availableGames = games.cast<BoardGame>();
      _loadingGames = false;

      //Auto-select game when editing
      if (widget.existingEvent != null) {
        _selectedGame = _availableGames.firstWhere(
          (g) => g.name == widget.existingEvent!.game,
          orElse: () => _availableGames.first,
        );

        _genreController.text = _selectedGame!.genre;
        final difficulty = _convertComplexityToDifficulty(
          _selectedGame!.complexity,
        );
        _skillLevelController.text = difficulty.toString();
        _playtimeController.text = _selectedGame!.playtime;
      }
    });
  }

  int _convertComplexityToDifficulty(String complexity) {
    //Example input: "4.34 / 5"
    final value = double.tryParse(complexity.split('/').first.trim()) ?? 0.0;

    //Convert 0–5 scale → 1–10 scale
    final difficulty = (value * 2).clamp(1, 10);

    return difficulty.round();
  }

  void _loadExistingEventData() {
    final event = widget.existingEvent!;

    _instructional = event.instructional;
    _rsvps = List<String>.from(event.rsvps);

    try {
      DateTime datePart = event.date.contains('-')
          ? DateFormat('yyyy-MM-dd').parse(event.date)
          : DateFormat('MMM d, yyyy').parse(event.date);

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
    _playtimeController.text = event.playtime;
    _maxAttendeesController.text = event.maxAttendees.toString();

    _dateTimeController.text =
        "${DateFormat('MMM d, yyyy').format(_selectedDateTime!)} • ${DateFormat('h:mm a').format(_selectedDateTime!)}";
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
    _genreController.dispose();
    _playtimeController.dispose();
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
      final dt = DateFormat.jm().parse(timeString);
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
      final eventDateTime =
          _selectedDateTime ??
          (widget.existingEvent != null
              ? _combineExistingDateTime(widget.existingEvent!)
              : DateTime.now());

      final event = Event(
        id: widget.existingEvent?.id,
        creatorId: widget.existingEvent?.creatorId ?? userId,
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
        game: _selectedGame?.name ?? "",
        gameGenre: _genreController.text,
        playtime: _playtimeController.text,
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
      DateTime datePart = event.date.contains('-')
          ? DateFormat('yyyy-MM-dd').parse(event.date)
          : DateFormat('MMM d, yyyy').parse(event.date);

      final timePart =
          _tryParseTimeOfDay(event.time) ??
          const TimeOfDay(hour: 12, minute: 0);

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

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Event' : 'Create Event')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Basic Info
              _sectionHeader("Basic Information"),
              _sectionCard(
                children: [
                  _textField(_imageController, "Image URL"),
                  SizedBox(height: 14),
                  _textField(
                    _titleController,
                    "Title",
                    validator: (v) => v!.isEmpty ? "Enter a title" : null,
                  ),
                  SizedBox(height: 14),
                  _textField(
                    _descriptionController,
                    "Description",
                    maxLines: 3,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              //Game Selection
              _sectionHeader("Board Game"),
              _sectionCard(
                children: [
                  _loadingGames
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            return ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: constraints.maxWidth,
                              ),
                              child: DropdownButtonFormField<BoardGame>(
                                value: _selectedGame,
                                decoration: const InputDecoration(
                                  labelText: "Select Game",
                                  border: OutlineInputBorder(),
                                ),
                                items: _availableGames
                                    .map(
                                      (g) => DropdownMenuItem(
                                        value: g,
                                        child: Text(
                                          g.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (game) {
                                  setState(() {
                                    _selectedGame = game;
                                    _genreController.text = game?.genre ?? '';
                                    _playtimeController.text =
                                        game?.playtime ?? '';

                                    if (game != null) {
                                      final difficulty =
                                          _convertComplexityToDifficulty(
                                            game.complexity,
                                          );
                                      _skillLevelController.text = difficulty
                                          .toString();
                                    }
                                  });
                                },
                                validator: (v) =>
                                    v == null ? "Please select a game" : null,
                              ),
                            );
                          },
                        ),
                  const SizedBox(height: 14),
                  _readOnlyField(_genreController, "Game Genre"),
                  const SizedBox(height: 14),
                  _readOnlyField(_playtimeController, "Playtime"),
                  const SizedBox(height: 14),
                  _readOnlyField(
                    _skillLevelController,
                    "Game Difficulty (1–10)",
                  ),
                  const SizedBox(height: 14),
                  _numberField(
                    _experienceLevelController,
                    "Your Experience (1–10)",
                  ),
                ],
              ),
              const SizedBox(height: 20),
              //Event Settings
              _sectionHeader("Event Settings"),
              _sectionCard(
                children: [
                  SwitchListTile(
                    title: const Text("Is This Event Instructional?"),
                    value: _instructional,
                    onChanged: (value) =>
                        setState(() => _instructional = value),
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (isEditing)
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
                  _numberField(
                    _maxAttendeesController,
                    "Maximum Attendees",
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Enter a max attendee limit";
                      }
                      final max = int.tryParse(value);
                      if (max == null) return "Enter a valid number";
                      if (max < _rsvps.length) {
                        return "Cannot be below current RSVPs (${_rsvps.length})";
                      }
                      return null;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              //Date & Time
              _sectionHeader("Date & Time"),
              _sectionCard(
                children: [
                  TextFormField(
                    controller: _dateTimeController,
                    decoration: const InputDecoration(
                      labelText: "Date & Time",
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    readOnly: true,
                    onTap: _pickDateTime,
                    validator: (v) => v!.isEmpty ? "Select date & time" : null,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              //Location
              _sectionHeader("Location"),
              _sectionCard(
                children: [
                  _textField(_locationNameController, "Location Name"),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _locationController,
                    decoration: InputDecoration(
                      labelText: "Coordinates",
                      border: const OutlineInputBorder(),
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
                    validator: (v) => v!.isEmpty ? "Select a location" : null,
                  ),
                ],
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

  //Widget Helpers
  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _sectionCard({required List<Widget> children}) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: children.expand((widget) => [widget]).toList()),
      ),
    );
  }

  Widget _textField(
    TextEditingController c,
    String label, {
    int maxLines = 1,
    FormFieldValidator<String>? validator,
  }) {
    return TextFormField(
      controller: c,
      validator: validator,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _readOnlyField(TextEditingController c, String label) {
    return TextFormField(
      controller: c,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _numberField(
    TextEditingController c,
    String label, {
    FormFieldValidator<String>? validator,
  }) {
    return TextFormField(
      controller: c,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(2), //Only allow 2 digits
      ],
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
