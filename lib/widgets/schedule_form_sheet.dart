import 'package:flutter/material.dart';

import '../models/schedule_item.dart';
import '../utils/date_time_utils.dart';
import '../utils/validators.dart';

/// Data returned when submitting the Add/Edit Class Schedule form.
class ScheduleFormResult {
  const ScheduleFormResult({
    required this.courseName,
    required this.day,
    required this.time,
    required this.room,
  });

  final String courseName;
  final String day;
  final String time;
  final String room;
}

/// Shows an accessible, keyboard-safe modal bottom sheet for adding or editing
/// an offline Hive class schedule entry.
Future<ScheduleFormResult?> showScheduleFormSheet(
  BuildContext context, {
  ScheduleItem? existing,
  String? initialDay,
}) {
  return showModalBottomSheet<ScheduleFormResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => _ScheduleFormSheet(
      existing: existing,
      initialDay: initialDay,
    ),
  );
}

class _ScheduleFormSheet extends StatefulWidget {
  const _ScheduleFormSheet({
    this.existing,
    this.initialDay,
  });

  final ScheduleItem? existing;
  final String? initialDay;

  @override
  State<_ScheduleFormSheet> createState() => _ScheduleFormSheetState();
}

class _ScheduleFormSheetState extends State<_ScheduleFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _courseController;
  late final TextEditingController _timeController;
  late final TextEditingController _roomController;
  late String _selectedDay;

  @override
  void initState() {
    super.initState();
    _courseController = TextEditingController(
      text: widget.existing?.courseName ?? '',
    );
    _timeController = TextEditingController(
      text: widget.existing?.time ?? '',
    );
    _roomController = TextEditingController(
      text: widget.existing?.room ?? '',
    );
    final candidateDay =
        widget.existing?.day ?? widget.initialDay ?? DateTimeUtils.weekdayNameForDate(DateTime.now());
    _selectedDay = DateTimeUtils.weekdays.contains(candidateDay)
        ? candidateDay
        : DateTimeUtils.weekdays.first;
  }

  @override
  void dispose() {
    _courseController.dispose();
    _timeController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null && mounted) {
      _timeController.text = picked.format(context);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.of(context).pop(
      ScheduleFormResult(
        courseName: _courseController.text.trim(),
        day: _selectedDay,
        time: _timeController.text.trim(),
        room: _roomController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Edit Class' : 'Add New Class',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Saved locally in Hive — works 100% offline in airplane mode.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _courseController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Course Name',
                  hintText: 'e.g. Mobile Computing (CS401)',
                  prefixIcon: Icon(Icons.menu_book_rounded),
                ),
                validator: (val) => Validators.validateRequiredField(
                  val,
                  fieldLabel: 'Course name',
                  minLength: 2,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedDay,
                decoration: const InputDecoration(
                  labelText: 'Day of Week',
                  prefixIcon: Icon(Icons.calendar_today_rounded),
                ),
                items: DateTimeUtils.weekdays
                    .map(
                      (day) => DropdownMenuItem<String>(
                        value: day,
                        child: Text(day),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedDay = value);
                  }
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _timeController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Class Time',
                  hintText: 'e.g. 09:30 AM or 09:30 AM - 11:00 AM',
                  prefixIcon: const Icon(Icons.schedule_rounded),
                  suffixIcon: IconButton(
                    tooltip: 'Pick start time',
                    icon: const Icon(Icons.access_time_filled_rounded),
                    onPressed: _pickTime,
                  ),
                ),
                validator: (val) => Validators.validateRequiredField(
                  val,
                  fieldLabel: 'Class time',
                  minLength: 3,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _roomController,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.characters,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Room / Hall',
                  hintText: 'e.g. Hall 302B or Lab 4',
                  prefixIcon: Icon(Icons.meeting_room_rounded),
                ),
                validator: (val) => Validators.validateRequiredField(
                  val,
                  fieldLabel: 'Room',
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _submit,
                      icon: Icon(isEditing ? Icons.save_rounded : Icons.add_rounded),
                      label: Text(isEditing ? 'Save Changes' : 'Add to Schedule'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
