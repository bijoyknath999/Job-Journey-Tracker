import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/repositories/reminder_repository.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class AddReminderScreen extends ConsumerStatefulWidget {
  const AddReminderScreen({super.key});

  @override
  ConsumerState<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends ConsumerState<AddReminderScreen> {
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

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _applyLinkCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final userId = ref.read(authStateProvider).user?.id ?? '';
      final notifId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await ReminderRepository().create(
        userId: userId,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        reminderDate: _date,
        reminderTime: _time != null
            ? '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}'
            : null,
        reminderType: _reminderType,
        priority: _priority,
        applyLink: _applyLinkCtrl.text.trim().isEmpty ? null : _applyLinkCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        notificationId: notifId,
      );

      // Schedule notification
      if (_date != null && _time != null) {
        final scheduledDate = DateTime(
          _date!.year,
          _date!.month,
          _date!.day,
          _time!.hour,
          _time!.minute,
        );
        await NotificationService.scheduleNotification(
          id: notifId,
          title: _titleCtrl.text.trim(),
          body: _descCtrl.text.trim().isEmpty
              ? 'Reminder: ${_titleCtrl.text.trim()}'
              : _descCtrl.text.trim(),
          scheduledDate: scheduledDate,
        );
      }

      if (mounted) {
        ref.read(dataRefreshProvider.notifier).state++;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder saved!')),
        );
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const BackButton(), title: const Text('Add Reminder')),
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
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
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
            AppButton(text: 'Save Reminder', onPressed: _save, isLoading: _isLoading),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
