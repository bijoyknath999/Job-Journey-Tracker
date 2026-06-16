import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/repositories/job_repository.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../providers/jobs_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class EditJobScreen extends ConsumerStatefulWidget {
  final String jobId;

  const EditJobScreen({super.key, required this.jobId});

  @override
  ConsumerState<EditJobScreen> createState() => _EditJobScreenState();
}

class _EditJobScreenState extends ConsumerState<EditJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _jobTitleCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _appLinkCtrl = TextEditingController();
  final _portalNameCtrl = TextEditingController();
  final _trackingCtrl = TextEditingController();
  final _appIdCtrl = TextEditingController();
  final _salaryCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _jobTypeCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _paymentAmountCtrl = TextEditingController();
  final _appFeeCtrl = TextEditingController();

  late JobCategory _category;
  late ApplicationStatus _status;
  late PaymentStatus _paymentStatus;
  DateTime? _applicationDate;
  DateTime? _deadline;
  bool _initialized = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _jobTitleCtrl.dispose();
    _companyCtrl.dispose();
    _websiteCtrl.dispose();
    _appLinkCtrl.dispose();
    _portalNameCtrl.dispose();
    _trackingCtrl.dispose();
    _appIdCtrl.dispose();
    _salaryCtrl.dispose();
    _locationCtrl.dispose();
    _jobTypeCtrl.dispose();
    _notesCtrl.dispose();
    _paymentAmountCtrl.dispose();
    _appFeeCtrl.dispose();
    super.dispose();
  }

  void _initFromJob() {
    if (_initialized) return;
    final job = ref.read(jobDetailProvider(widget.jobId));
    if (job == null) return;

    _jobTitleCtrl.text = job.jobTitle;
    _companyCtrl.text = job.companyName;
    _websiteCtrl.text = job.companyWebsite ?? '';
    _appLinkCtrl.text = job.applicationLink ?? '';
    _portalNameCtrl.text = job.portalName ?? '';
    _trackingCtrl.text = job.trackingNumber ?? '';
    _appIdCtrl.text = job.applicationId ?? '';
    _salaryCtrl.text = job.salary?.toString() ?? '';
    _locationCtrl.text = job.location ?? '';
    _jobTypeCtrl.text = job.jobType ?? '';
    _notesCtrl.text = job.notes ?? '';
    _paymentAmountCtrl.text = job.paymentAmount?.toString() ?? '';
    _appFeeCtrl.text = job.applicationFee?.toString() ?? '';
    _category = job.category;
    _status = job.applicationStatus;
    _paymentStatus = job.paymentStatus;
    _applicationDate = job.applicationDate;
    _deadline = job.deadline;
    _initialized = true;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final job = ref.read(jobDetailProvider(widget.jobId))!;
      final updated = job.copyWith(
        jobTitle: _jobTitleCtrl.text.trim(),
        companyName: _companyCtrl.text.trim(),
        category: _category,
        companyWebsite: _websiteCtrl.text.trim().isEmpty ? null : _websiteCtrl.text.trim(),
        applicationLink: _appLinkCtrl.text.trim().isEmpty ? null : _appLinkCtrl.text.trim(),
        portalName: _portalNameCtrl.text.trim().isEmpty ? null : _portalNameCtrl.text.trim(),
        trackingNumber: _trackingCtrl.text.trim().isEmpty ? null : _trackingCtrl.text.trim(),
        applicationId: _appIdCtrl.text.trim().isEmpty ? null : _appIdCtrl.text.trim(),
        salary: _salaryCtrl.text.trim().isEmpty ? null : double.tryParse(_salaryCtrl.text.trim()),
        location: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
        jobType: _jobTypeCtrl.text.trim().isEmpty ? null : _jobTypeCtrl.text.trim(),
        applicationDate: _applicationDate,
        deadline: _deadline,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        paymentAmount: _paymentAmountCtrl.text.trim().isEmpty ? null : double.tryParse(_paymentAmountCtrl.text.trim()),
        applicationFee: _appFeeCtrl.text.trim().isEmpty ? null : double.tryParse(_appFeeCtrl.text.trim()),
        applicationStatus: _status,
        paymentStatus: _paymentStatus,
      );

      await JobRepository().update(updated);

      if (mounted) {
        ref.read(dataRefreshProvider.notifier).state++;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job updated!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    _initFromJob();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Edit Job Application'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              label: 'Job Title *',
              controller: _jobTitleCtrl,
              validator: (v) => Validators.required(v, 'Job Title'),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Company Name *',
              controller: _companyCtrl,
              validator: (v) => Validators.required(v, 'Company Name'),
            ),
            const SizedBox(height: 12),
            _DropdownField<JobCategory>(
              label: 'Category',
              value: _category,
              items: JobCategory.values,
              itemLabel: (e) => e.label,
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 12),
            AppTextField(label: 'Location', controller: _locationCtrl),
            const SizedBox(height: 12),
            AppTextField(label: 'Job Type', controller: _jobTypeCtrl),
            const SizedBox(height: 12),
            _DropdownField<ApplicationStatus>(
              label: 'Application Status',
              value: _status,
              items: ApplicationStatus.values,
              itemLabel: (e) => e.label,
              onChanged: (v) => setState(() => _status = v!),
            ),
            const SizedBox(height: 12),
            _DropdownField<PaymentStatus>(
              label: 'Payment Status',
              value: _paymentStatus,
              items: PaymentStatus.values,
              itemLabel: (e) => e.label,
              onChanged: (v) => setState(() => _paymentStatus = v!),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Notes',
              controller: _notesCtrl,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Update Application',
              onPressed: _save,
              isLoading: _isLoading,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final void Function(T?) onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      items: items
          .map((e) => DropdownMenuItem<T>(value: e, child: Text(itemLabel(e))))
          .toList(),
      onChanged: onChanged,
    );
  }
}
