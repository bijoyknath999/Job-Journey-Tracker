import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/repositories/interview_repository.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class AddInterviewScreen extends ConsumerStatefulWidget {
  const AddInterviewScreen({super.key});

  @override
  ConsumerState<AddInterviewScreen> createState() => _AddInterviewScreenState();
}

class _AddInterviewScreenState extends ConsumerState<AddInterviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _meetingLinkCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  InterviewStatus _status = InterviewStatus.scheduled;
  bool _isLoading = false;

  @override
  void dispose() {
    _companyCtrl.dispose();
    _locationCtrl.dispose();
    _meetingLinkCtrl.dispose();
    _contactCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final userId = ref.read(authStateProvider).user?.id ?? '';
      await InterviewRepository().create(
        userId: userId,
        company: _companyCtrl.text.trim(),
        interviewDate: _date,
        interviewTime: _time != null
            ? '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}'
            : null,
        location: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
        meetingLink: _meetingLinkCtrl.text.trim().isEmpty ? null : _meetingLinkCtrl.text.trim(),
        contactPerson: _contactCtrl.text.trim().isEmpty ? null : _contactCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        status: _status,
      );
      if (mounted) {
        ref.read(dataRefreshProvider.notifier).state++;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Interview saved!')),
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
      appBar: AppBar(leading: const BackButton(), title: const Text('Add Interview')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              label: 'Company *',
              controller: _companyCtrl,
              validator: (v) => Validators.required(v, 'Company'),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now().subtract(const Duration(days: 30)),
                  lastDate: DateTime(2100),
                );
                if (d != null) setState(() => _date = d);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Interview Date',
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
                  labelText: 'Interview Time',
                  suffixIcon: Icon(Icons.access_time_rounded),
                ),
                child: Text(_time != null ? _time!.format(context) : 'Select time'),
              ),
            ),
            const SizedBox(height: 12),
            AppTextField(label: 'Location', controller: _locationCtrl),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Meeting Link',
              controller: _meetingLinkCtrl,
              keyboardType: TextInputType.url,
              validator: Validators.url,
            ),
            const SizedBox(height: 12),
            AppTextField(label: 'Contact Person', controller: _contactCtrl),
            const SizedBox(height: 12),
            DropdownButtonFormField<InterviewStatus>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: InterviewStatus.values
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                  .toList(),
              onChanged: (v) => setState(() => _status = v!),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Notes',
              controller: _notesCtrl,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: 24),
            AppButton(text: 'Save Interview', onPressed: _save, isLoading: _isLoading),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
