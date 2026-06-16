import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/models/reminder_model.dart';
import '../../../../core/repositories/reminder_repository.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class EditReminderScreen extends ConsumerStatefulWidget {
  final String reminderId;

  const EditReminderScreen({super.key, required this.reminderId});

  @override
  ConsumerState<EditReminderScreen> createState() => _EditReminderScreenState();
}

class _EditReminderScreenState extends ConsumerState<EditReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _applyLinkCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  ReminderType _reminderType = ReminderType.oneTime;
  ReminderPriority _priority = ReminderPriority.medium;
  DateTime? _date;
  TimeOfDay? _time;
  bool _isLoading = false;
  bool _initialized = false;
  ReminderModel? _reminder;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _applyLinkCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _initFields(ReminderModel reminder) {
    _titleCtrl.text = reminder.title;
    _descCtrl.text = reminder.description ?? '';
    _applyLinkCtrl.text = reminder.applyLink ?? '';
    _notesCtrl.text = reminder.notes ?? '';
    _reminderType = reminder.reminderType;
    _priority = reminder.priority;
    _date = reminder.reminderDate;
    if (reminder.reminderTime != null) {
      final parts = reminder.reminderTime!.split(':');
      if (parts.length == 2) {
        _time = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 0,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      }
    }
    _initialized = true;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final reminder = _reminder;
    if (reminder == null) return;

    setState(() => _isLoading = true);
    try {
      if (reminder.notificationId != null) {
        await NotificationService.cancelNotification(reminder.notificationId!);
      }

      reminder.title = _titleCtrl.text.trim();
      reminder.description = _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim();
      reminder.reminderDate = _date;
      reminder.reminderTime = _time != null
          ? '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}'
          : null;
      reminder.reminderType = _reminderType;
      reminder.priority = _priority;
      reminder.applyLink = _applyLinkCtrl.text.trim().isEmpty ? null : _applyLinkCtrl.text.trim();
      reminder.notes = _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim();

      // Assign notification ID before saving so it persists
      if (_date != null && _time != null) {
        reminder.notificationId ??= DateTime.now().millisecondsSinceEpoch ~/ 1000;
      } else {
        reminder.notificationId = null;
      }

      await ReminderRepository().update(reminder);

      if (_date != null && _time != null) {
        final scheduledDate = DateTime(
          _date!.year,
          _date!.month,
          _date!.day,
          _time!.hour,
          _time!.minute,
        );
        await NotificationService.scheduleNotification(
          id: reminder.notificationId!,
          title: reminder.title,
          body: reminder.description ?? 'Reminder: ${reminder.title}',
          scheduledDate: scheduledDate,
        );
      }

      if (mounted) {
        ref.read(dataRefreshProvider.notifier).state++;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder updated!')),
        );
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _delete() async {
    final reminder = _reminder;
    if (reminder == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Reminder?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (reminder.notificationId != null) {
      await NotificationService.cancelNotification(reminder.notificationId!);
    }
    await ReminderRepository().delete(reminder.id);

    if (mounted) {
      ref.read(dataRefreshProvider.notifier).state++;
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reminder = ReminderRepository().getById(widget.reminderId);

    if (reminder == null) {
      return Scaffold(
        appBar: AppBar(leading: const BackButton()),
        body: const Center(child: Text('Reminder not found')),
      );
    }

    _reminder = reminder;
    if (!_initialized) {
      _initFields(reminder);
    }

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Edit Reminder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            color: AppColors.error,
            onPressed: _delete,
            tooltip: 'Delete',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              label: 'Title *',
              controller: _titleCtrl,
              validator: (v) => Validators.required(v, 'Title'),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Description',
              controller: _descCtrl,
              maxLines: 2,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (d != null) setState(() => _date = d);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Reminder Date',
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(_date != null
                    ? '${_date!.day}/${_date!.month}/${_date!.year}'
                    : 'Select date'),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: _time ?? TimeOfDay.now(),
                );
                if (t != null) setState(() => _time = t);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Reminder Time',
                  suffixIcon: Icon(Icons.access_time_rounded),
                ),
                child: Text(_time != null ? _time!.format(context) : 'Select time'),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ReminderType>(
              value: _reminderType,
              decoration: const InputDecoration(labelText: 'Repeat'),
              items: ReminderType.values
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                  .toList(),
              onChanged: (v) => setState(() => _reminderType = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ReminderPriority>(
              value: _priority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: ReminderPriority.values
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                  .toList(),
              onChanged: (v) => setState(() => _priority = v!),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Apply Link',
              controller: _applyLinkCtrl,
              keyboardType: TextInputType.url,
              validator: Validators.url,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Notes',
              controller: _notesCtrl,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: 24),
            AppButton(text: 'Save Changes', onPressed: _save, isLoading: _isLoading),
            const SizedBox(height: 12),
            AppButton(
              text: 'Delete Reminder',
              onPressed: _delete,
              isLoading: false,
              backgroundColor: AppColors.error,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
