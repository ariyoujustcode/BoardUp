import 'package:flutter/material.dart';
import '../Models/event_model.dart';
import '../Presenters/events_page_presenter.dart';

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
  late TextEditingController _dateController;
  late TextEditingController _timeController;
  late TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    _imageController = TextEditingController(text: widget.existingEvent?.imageUrl ?? '');
    _titleController = TextEditingController(text: widget.existingEvent?.title ?? '');
    _subtitleController = TextEditingController(text: widget.existingEvent?.subtitle ?? '');
    _descriptionController = TextEditingController(text: widget.existingEvent?.description ?? '');
    _dateController = TextEditingController(text: widget.existingEvent?.date ?? '');
    _timeController = TextEditingController(text: widget.existingEvent?.time ?? '');
    _locationController = TextEditingController(text: widget.existingEvent?.location ?? '');
  }

  Future<void> _saveEvent() async {
    if (_formKey.currentState!.validate()) {
      final event = Event(
        id: widget.existingEvent?.id,
        creatorId: widget.existingEvent?.creatorId ?? '',
        imageUrl: _imageController.text,
        title: _titleController.text,
        subtitle: _subtitleController.text,
        description: _descriptionController.text,
        date: _dateController.text,
        time: _timeController.text,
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
                maxLines: 3,
              ),
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(labelText: 'Date'),
              ),
              TextFormField(
                controller: _timeController,
                decoration: const InputDecoration(labelText: 'Time'),
              ),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              const SizedBox(height: 80), // Spacer to avoid overlap with bottom button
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
