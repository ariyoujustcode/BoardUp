import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import '../Models/event_model.dart';
import '../Presenters/events_page_presenter.dart';
import '../Views/map_view.dart';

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
  late TextEditingController _subtitleController;
  late TextEditingController _descriptionController;
  late TextEditingController _dateTimeController;
  late TextEditingController _locationNameController;
  late TextEditingController _locationController;

  DateTime? _selectedDateTime;

  @override
  void initState() {
  super.initState();

  _imageController = TextEditingController();
  _titleController = TextEditingController();
  _subtitleController = TextEditingController();
  _descriptionController = TextEditingController();
  _dateTimeController = TextEditingController();
  _locationNameController = TextEditingController();
  _locationController = TextEditingController();

  if (widget.existingEvent != null) {
    final event = widget.existingEvent!;

    try { //Read dates from Firebase (previous and current format)
      DateTime datePart;
      if (event.date.contains('-')) {
        datePart = DateFormat('yyyy-MM-dd').parse(event.date);
      } else {
        datePart = DateFormat('MMM d, yyyy').parse(event.date);
      }

      final parsedTime = _parseTimeOfDay(event.time); //Try to read time from Firebase
      _selectedDateTime = DateTime(
        datePart.year,
        datePart.month,
        datePart.day,
        parsedTime.hour,
        parsedTime.minute,
      );
    } catch (_) {
      _selectedDateTime = DateTime.now(); //Set to current time if it fails
    }

    //Fill UI fields with existing data
    _imageController.text = event.imageUrl;
    _titleController.text = event.title;
    _subtitleController.text = event.subtitle;
    _descriptionController.text = event.description;
    _locationController.text = event.location;
    _locationNameController.text = event.locationName;
    _dateTimeController.text =
        "${DateFormat('MMM d, yyyy').format(_selectedDateTime!)} • ${DateFormat('h:mm a').format(_selectedDateTime!)}";
    }
  }

  TimeOfDay _parseTimeOfDay(String timeString) {
    String cleaned = timeString.trim().toUpperCase();

    //Normalize common variations
    cleaned = cleaned
        .replaceAll('.', '')     //remove periods in "p.m." etc
        .replaceAll('AM', ' AM') //ensure spacing
        .replaceAll('PM', ' PM')
        .replaceAll(RegExp(r'\s+'), ' '); //collapse multiple spaces

    //Ensure valid format for parser
    final formats = [
      DateFormat('h:mm a'),   //3:00 PM
      DateFormat('hh:mm a'),  //03:00 PM
      DateFormat('h:mma'),    //3:00PM
      DateFormat('H:mm'),     //15:00 (24-hour)
    ];

    for (final format in formats) {
      try {
        final dt = format.parse(cleaned);
        return TimeOfDay.fromDateTime(dt);
      } catch (_) {}
    }

    return const TimeOfDay(hour: 12, minute: 0);
  }

  @override
  void dispose() {
    _imageController.dispose();
    _titleController.dispose();
    _subtitleController.dispose();
    _descriptionController.dispose();
    _dateTimeController.dispose();
    _locationNameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  //Attempts to parse a [TimeOfDay] from string, returning null if invalid.
  TimeOfDay? _tryParseTimeOfDay(String timeString) {
    try {
      final format = DateFormat.jm();
      final dt = format.parse(timeString);
      return TimeOfDay.fromDateTime(dt);
    } catch (_) {
      return null;
    }
  }

  //Combined Date + Time picker
  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final initialDate = _selectedDateTime ?? now;

    //Pick Date
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );

    if (pickedDate == null) return;

    //Pick Time
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );

    if (pickedTime == null) return;

    //Combine both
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
    if (_formKey.currentState!.validate()) {
      //Preserve previous event time if unchanged
      final eventDateTime = _selectedDateTime ??
          (widget.existingEvent != null
              ? _combineExistingDateTime(widget.existingEvent!)
              : DateTime.now());

      final event = Event(
        id: widget.existingEvent?.id,
        creatorId: widget.existingEvent?.creatorId ?? '',
        imageUrl: _imageController.text,
        title: _titleController.text,
        subtitle: _subtitleController.text,
        description: _descriptionController.text,
        date: DateFormat('MMM d, yyyy').format(eventDateTime),
        time: DateFormat('h:mm a').format(eventDateTime),
        locationName: _locationNameController.text,
        location: _locationController.text,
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

    return Scaffold(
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
                controller: _subtitleController,
                decoration: const InputDecoration(labelText: 'Subtitle'),
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 2,
              ),
              //Combined Date + Time Picker Field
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
              TextFormField(
                controller: _locationNameController,
                decoration: const InputDecoration(
                  labelText: 'Location Name',
                  suffixIcon: Icon(Icons.location_city),
                ),
              ),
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
