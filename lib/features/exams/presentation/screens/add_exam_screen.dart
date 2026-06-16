import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/repositories/exam_repository.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class AddExamScreen extends ConsumerStatefulWidget {
  const AddExamScreen({super.key});

  @override
  ConsumerState<AddExamScreen> createState() => _AddExamScreenState();
}

class _AddExamScreenState extends ConsumerState<AddExamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _examNameCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  ExamType _examType = ExamType.written;
  DateTime? _examDate;
  TimeOfDay? _examTime;
  bool _isLoading = false;

  @override
  void dispose() {
    _examNameCtrl.dispose();
    _companyCtrl.dispose();
    _locationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final userId = ref.read(authStateProvider).user?.id ?? '';
      await ExamRepository().create(
        userId: userId,
        examName: _examNameCtrl.text.trim(),
        company: _companyCtrl.text.trim(),
        examType: _examType,
        examDate: _examDate,
        examTime: _examTime != null
            ? '${_examTime!.hour.toString().padLeft(2, '0')}:${_examTime!.minute.toString().padLeft(2, '0')}'
            : null,
        location: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      if (mounted) {
        ref.read(dataRefreshProvider.notifier).state++;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exam saved!')),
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
      appBar: AppBar(leading: const BackButton(), title: const Text('Add Exam')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              label: 'Exam Name *',
              controller: _examNameCtrl,
              validator: (v) => Validators.required(v, 'Exam Name'),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Company / Organization *',
              controller: _companyCtrl,
              validator: (v) => Validators.required(v, 'Company'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ExamType>(
              value: _examType,
              decoration: const InputDecoration(labelText: 'Exam Type'),
              items: ExamType.values
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                  .toList(),
              onChanged: (v) => setState(() => _examType = v!),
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
                if (d != null) setState(() => _examDate = d);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Exam Date',
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(_examDate != null
                    ? '${_examDate!.day}/${_examDate!.month}/${_examDate!.year}'
                    : 'Select date'),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: _examTime ?? TimeOfDay.now(),
                );
                if (t != null) setState(() => _examTime = t);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Exam Time',
                  suffixIcon: Icon(Icons.access_time_rounded),
                ),
                child: Text(_examTime != null
                    ? _examTime!.format(context)
                    : 'Select time'),
              ),
            ),
            const SizedBox(height: 12),
            AppTextField(label: 'Location', controller: _locationCtrl),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Notes',
              controller: _notesCtrl,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: 24),
            AppButton(text: 'Save Exam', onPressed: _save, isLoading: _isLoading),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
