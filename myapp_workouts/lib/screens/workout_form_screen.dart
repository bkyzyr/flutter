import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/workout.dart';
import '../models/workout_type.dart';
import '../routes.dart';
import '../utils/format.dart';

typedef _Values = (
  String,
  String,
  String,
  String,
  WorkoutType?,
  DateTime?,
  TimeOfDay?,
  bool,
);

class WorkoutFormScreen extends StatefulWidget {
  const WorkoutFormScreen({super.key, required this.args});

  final FormArgs args;

  @override
  State<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends State<WorkoutFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _venue;
  late final TextEditingController _limit;
  late final TextEditingController _notes;
  late final TextEditingController _dateText;
  late final TextEditingController _timeText;

  late final FocusNode _titleFocus;
  late final FocusNode _venueFocus;
  late final FocusNode _limitFocus;
  late final FocusNode _notesFocus;

  late WorkoutType? _type;
  late DateTime? _date;
  late TimeOfDay? _time;
  late bool _isOnline;
  late final _Values _opened;
  bool _saving = false;

  bool get _isEditing => widget.args.workout != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.args.workout;
    final initial = existing ?? Workout.empty();

    _title = TextEditingController(text: initial.title);
    _venue = TextEditingController(text: initial.venue);
    _limit = TextEditingController(text: initial.maxParticipants.toString());
    _notes = TextEditingController(text: initial.notes ?? '');
    _type = existing?.type;
    _date = existing?.scheduledAt;
    _time = existing == null
        ? null
        : TimeOfDay(
            hour: existing.scheduledAt.hour,
            minute: existing.scheduledAt.minute,
          );
    _isOnline = initial.isOnline;
    _dateText = TextEditingController(
      text: existing == null ? '' : formatDay(existing.scheduledAt),
    );
    _timeText = TextEditingController(
      text: existing == null ? '' : formatTime(existing.scheduledAt),
    );

    _titleFocus = FocusNode();
    _venueFocus = FocusNode();
    _limitFocus = FocusNode();
    _notesFocus = FocusNode();

    _opened = _snapshot();

    _title.addListener(_refresh);
    _venue.addListener(_refresh);
    _limit.addListener(_refresh);
    _notes.addListener(_refresh);
  }

  @override
  void dispose() {
    _title.dispose();
    _venue.dispose();
    _limit.dispose();
    _notes.dispose();
    _dateText.dispose();
    _timeText.dispose();
    _titleFocus.dispose();
    _venueFocus.dispose();
    _limitFocus.dispose();
    _notesFocus.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {});
  }

  _Values _snapshot() {
    return (
      _title.text,
      _venue.text,
      _limit.text,
      _notes.text,
      _type,
      _date,
      _time,
      _isOnline,
    );
  }

  bool get _dirty => _snapshot() != _opened;

  String? _validateTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 3) {
      return 'At least 3 characters';
    }
    if (text.length > 60) {
      return 'At most 60 characters';
    }
    return null;
  }

  String? _validateVenue(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return _isOnline ? 'Enter a link' : 'Enter a venue';
    }
    if (_isOnline && !text.contains('://')) {
      return 'The link must contain ://';
    }
    return null;
  }

  String? _validateLimit(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null) {
      return 'Enter a whole number';
    }
    if (number < 1 || number > 500) {
      return 'Between 1 and 500';
    }
    final taken = widget.args.workout?.count ?? 0;
    if (_isEditing && number < taken) {
      return 'Not below the current count ($taken)';
    }
    return null;
  }

  String? _futureError() {
    final date = _date;
    final time = _time;
    if (_isEditing || date == null || time == null) {
      return null;
    }
    final at = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    return at.isAfter(DateTime.now()) ? null : 'Must be in the future';
  }

  String? _validateDate(String? value) {
    if (_date == null) {
      return 'Pick a date';
    }
    return _futureError();
  }

  String? _validateTime(String? value) {
    if (_time == null) {
      return 'Pick a time';
    }
    return _futureError();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = _isEditing
        ? DateTime(now.year - 1, now.month, now.day)
        : DateTime(now.year, now.month, now.day);
    final current = _date;
    final initial = current == null || current.isBefore(first)
        ? first
        : current;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _date = picked;
    });
    _dateText.text = formatDay(picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _time = picked;
    });
    _timeText.text = formatClock(picked.hour, picked.minute);
  }

  Future<bool?> _confirmDiscard() {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your changes will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final type = _type;
    final date = _date;
    final time = _time;
    final limit = int.tryParse(_limit.text.trim());
    if (type == null || date == null || time == null || limit == null) {
      return;
    }

    final base = widget.args.workout ?? Workout.empty();
    final notesText = _notes.text.trim();
    final item = base.copyWith(
      id: base.id.isEmpty
          ? DateTime.now().microsecondsSinceEpoch.toString()
          : base.id,
      title: _title.text.trim(),
      type: type,
      scheduledAt: DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
      maxParticipants: limit,
      isOnline: _isOnline,
      venue: _venue.text.trim(),
      notes: notesText,
      clearNotes: notesText.isEmpty,
    );

    setState(() {
      _saving = true;
    });
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) {
      return;
    }
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }
        final discard = await _confirmDiscard();
        if (discard == true && mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit workout' : 'New workout'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _title,
                  focusNode: _titleFocus,
                  maxLength: 60,
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.sentences,
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  onFieldSubmitted: (_) => _venueFocus.requestFocus(),
                  validator: _validateTitle,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<WorkoutType>(
                  initialValue: _type,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final type in WorkoutType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Row(
                          children: [
                            Icon(type.icon),
                            const SizedBox(width: 8),
                            Text(type.label),
                          ],
                        ),
                      ),
                  ],
                  validator: (value) =>
                      value == null ? 'Choose a category' : null,
                  onChanged: (value) {
                    setState(() {
                      _type = value;
                    });
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Online session'),
                  subtitle: const Text('The venue becomes a link'),
                  value: _isOnline,
                  onChanged: (value) {
                    setState(() {
                      _isOnline = value;
                    });
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _venue,
                  focusNode: _venueFocus,
                  textInputAction: TextInputAction.next,
                  keyboardType: _isOnline
                      ? TextInputType.url
                      : TextInputType.text,
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  onFieldSubmitted: (_) => _limitFocus.requestFocus(),
                  validator: _validateVenue,
                  decoration: InputDecoration(
                    labelText: _isOnline ? 'Link' : 'Venue',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _limit,
                  focusNode: _limitFocus,
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  onFieldSubmitted: (_) => _notesFocus.requestFocus(),
                  validator: _validateLimit,
                  decoration: const InputDecoration(
                    labelText: 'Max participants',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dateText,
                        readOnly: true,
                        onTap: _pickDate,
                        validator: _validateDate,
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          suffixIcon: Icon(Icons.calendar_today),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _timeText,
                        readOnly: true,
                        onTap: _pickTime,
                        validator: _validateTime,
                        decoration: const InputDecoration(
                          labelText: 'Time',
                          suffixIcon: Icon(Icons.access_time),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notes,
                  focusNode: _notesFocus,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
