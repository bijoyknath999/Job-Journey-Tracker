import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/repositories/job_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class AddJobScreen extends ConsumerStatefulWidget {
  const AddJobScreen({super.key});

  @override
  ConsumerState<AddJobScreen> createState() => _AddJobScreenState();
}

class _AddJobScreenState extends ConsumerState<AddJobScreen> {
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

  JobCategory _category = JobCategory.others;
  ApplicationStatus _status = ApplicationStatus.draft;
  PaymentStatus _paymentStatus = PaymentStatus.notRequired;
  DateTime? _applicationDate;
  DateTime? _deadline;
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final userId = ref.read(authStateProvider).user?.id ?? '';
      await JobRepository().create(
        userId: userId,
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

      if (mounted) {
        ref.read(dataRefreshProvider.notifier).state++;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job application saved!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Job Application'),
        leading: const BackButton(),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Section(title: 'Job Details', children: [
              AppTextField(
                label: 'Job Title *',
                controller: _jobTitleCtrl,
                validator: (v) => Validators.required(v, 'Job Title'),
                prefixIcon: const Icon(Icons.work_outline_rounded),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Company Name *',
                controller: _companyCtrl,
                validator: (v) => Validators.required(v, 'Company Name'),
                prefixIcon: const Icon(Icons.business_rounded),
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
              AppTextField(
                label: 'Location',
                controller: _locationCtrl,
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Job Type',
                hint: 'Full-time, Part-time, Contract...',
                controller: _jobTypeCtrl,
                prefixIcon: const Icon(Icons.schedule_rounded),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Salary',
                controller: _salaryCtrl,
                keyboardType: TextInputType.number,
                validator: Validators.amount,
                prefixIcon: const Icon(Icons.attach_money_rounded),
              ),
            ]),
            const SizedBox(height: 16),
            _Section(title: 'Application Details', children: [
              AppTextField(
                label: 'Application Link',
                controller: _appLinkCtrl,
                keyboardType: TextInputType.url,
                validator: Validators.url,
                prefixIcon: const Icon(Icons.link_rounded),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Company Website',
                controller: _websiteCtrl,
                keyboardType: TextInputType.url,
                validator: Validators.url,
                prefixIcon: const Icon(Icons.language_rounded),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Portal Name',
                controller: _portalNameCtrl,
                prefixIcon: const Icon(Icons.web_rounded),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Tracking Number',
                controller: _trackingCtrl,
                prefixIcon: const Icon(Icons.confirmation_number_rounded),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Application ID',
                controller: _appIdCtrl,
                prefixIcon: const Icon(Icons.badge_rounded),
              ),
              const SizedBox(height: 12),
              _DatePicker(
                label: 'Application Date',
                date: _applicationDate,
                onPicked: (d) => setState(() => _applicationDate = d),
              ),
              const SizedBox(height: 12),
              _DatePicker(
                label: 'Deadline',
                date: _deadline,
                onPicked: (d) => setState(() => _deadline = d),
              ),
            ]),
            const SizedBox(height: 16),
            _Section(title: 'Status', children: [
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
                label: 'Application Fee',
                controller: _appFeeCtrl,
                keyboardType: TextInputType.number,
                validator: Validators.amount,
                prefixIcon: const Icon(Icons.receipt_rounded),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Payment Amount',
                controller: _paymentAmountCtrl,
                keyboardType: TextInputType.number,
                validator: Validators.amount,
                prefixIcon: const Icon(Icons.payment_rounded),
              ),
            ]),
            const SizedBox(height: 16),
            _Section(title: 'Notes', children: [
              AppTextField(
                label: 'Notes',
                hint: 'Any additional notes about this application...',
                controller: _notesCtrl,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
              ),
            ]),
            const SizedBox(height: 24),
            AppButton(
              text: 'Save Application',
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

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;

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
      decoration: InputDecoration(labelText: label),
      items: items
          .map((e) => DropdownMenuItem<T>(
                value: e,
                child: Text(itemLabel(e)),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }
}

class _DatePicker extends StatelessWidget {
  final String label;
  final DateTime? date;
  final ValueChanged<DateTime?> onPicked;

  const _DatePicker({
    required this.label,
    this.date,
    required this.onPicked,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        onPicked(picked);
      },
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(
          date != null
              ? '${date!.day}/${date!.month}/${date!.year}'
              : 'Select date',
          style: date != null
              ? null
              : TextStyle(color: Theme.of(context).hintColor),
        ),
      ),
    );
  }
}
