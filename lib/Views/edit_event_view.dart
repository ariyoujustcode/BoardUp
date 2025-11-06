import 'package:flutter/material.dart';
import '../Models/event_model.dart';
import '../Presenters/events_page_presenter.dart';
import '../Views/map_view.dart';
import 'package:intl/intl.dart'; //Date Formatting
import 'package:latlong2/latlong.dart'; //Location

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
    _imageController = TextEditingController(text: widget.existingEvent?.imageUrl ?? '');
    _titleController = TextEditingController(text: widget.existingEvent?.title ?? '');
    _subtitleController = TextEditingController(text: widget.existingEvent?.subtitle ?? '');
    _descriptionController = TextEditingController(text: widget.existingEvent?.description ?? '');
    _dateTimeController = TextEditingController(
      text: widget.existingEvent != null && widget.existingEvent!.date.isNotEmpty
          ? "${widget.existingEvent!.date} • ${widget.existingEvent!.time}"
          : '',
    );
    _locationNameController = TextEditingController(text: widget.existingEvent?.locationName ?? '');
    _locationController = TextEditingController(text: widget.existingEvent?.location ?? '');
  }

  //Combined Date + Time picker
  Future<void> _pickDateTime() async {
    final now = DateTime.now();

    //Parse existing date if editing
    DateTime initialDate = _selectedDateTime ??
        (widget.existingEvent != null && widget.existingEvent!.date.isNotEmpty
            ? DateFormat('yyyy-MM-dd').parse(widget.existingEvent!.date)
            : now);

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
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime ?? now),
    );

    if (pickedTime == null) return;

    //Combine into DateTime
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
      final eventDate = _selectedDateTime ?? DateTime.now();

      final event = Event(
        id: widget.existingEvent?.id,
        creatorId: widget.existingEvent?.creatorId ?? '',
        imageUrl: _imageController.text,
        title: _titleController.text,
        subtitle: _subtitleController.text,
        description: _descriptionController.text,
        date: DateFormat('yyyy-MM-dd').format(eventDate),
        time: DateFormat('h:mm a').format(eventDate),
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
              //TODO: Don't update date + time unless opening the date & time UI
              TextFormField(
                controller: _dateTimeController,
                decoration: const InputDecoration(
                  labelText: 'Date & Time',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: _pickDateTime,
                validator: (value) => value!.isEmpty ? 'Select date & time' : null,
              ),
              //Location Name Field
              TextFormField(
                controller: _locationNameController,
                decoration: InputDecoration(
                  labelText: 'Location Name',
                  suffixIcon: Icon(Icons.location_city),
                ),
              ),
              //Location Coordinates Field + Map Picker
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
                      //Open the map picker
                      final selectedLocation = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MapView(initialLocation: initialLoc),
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
              const SizedBox(height: 80), //Spacer to avoid overlap with bottom button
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
