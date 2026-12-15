import 'package:flutter/material.dart';

import '../../core/feedback.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/admin_repository.dart';
import '../../viewmodels/admin_students_view_model.dart';

class AdminStudentsScreen extends StatefulWidget {
  const AdminStudentsScreen({super.key, required this.repo});

  final AdminRepository repo;

  @override
  State<AdminStudentsScreen> createState() => _AdminStudentsScreenState();
}

class _AdminStudentsScreenState extends State<AdminStudentsScreen> {
  final _search = TextEditingController();
  late final AdminStudentsViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = AdminStudentsViewModel(widget.repo);
    _vm.load();
  }

  @override
  void dispose() {
    _search.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _reload({int page = 1}) async {
    _vm.setSearch(_search.text);
    await _vm.load(page: page);
  }

  Future<void> _openDetail(StudentRow row) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _StudentDetailDialog(
        repo: widget.repo,
        studentId: row.id,
        batches: _vm.batches,
        onChanged: _reload,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final vm = _vm;
        return ScreenPadding(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHero(
                eyebrow: 'People',
                title: 'Students',
                subtitle: 'Search, onboard and manage every learner.',
                action: FilledButton.icon(
                  onPressed: () => _showAddStudent(),
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                  label: const Text('Add'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _search,
                      onSubmitted: (_) => _reload(),
                      decoration: const InputDecoration(
                        hintText: 'Search name, email or admission no.',
                        prefixIcon: Icon(Icons.search_rounded),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: IconButton.filled(
                      onPressed: _reload,
                      icon: const Icon(Icons.tune_rounded, size: 20),
                      tooltip: 'Search',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: vm.loading
                    ? const LoadingView()
                    : vm.hasError
                    ? ErrorView(vm.error, onRetry: _vm.load)
                    : vm.students.isEmpty
                    ? EmptyView(
                        'No students found',
                        message: 'Add a student to start their onboarding.',
                        icon: Icons.person_off_outlined,
                        action: FilledButton.icon(
                          onPressed: _showAddStudent,
                          icon: const Icon(Icons.add),
                          label: const Text('Add student'),
                        ),
                      )
                    : RefreshIndicator(
                        color: AppColors.accent,
                        backgroundColor: AppColors.surface,
                        onRefresh: () async => _reload(),
                        child: ListView.separated(
                          padding: const EdgeInsets.only(bottom: 8),
                          itemCount: vm.students.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final student = vm.students[index];
                            final name = student.name.isEmpty
                                ? student.email
                                : student.name;
                            return SoftCard(
                              padding: const EdgeInsets.all(14),
                              onTap: () => _openDetail(student),
                              child: Row(
                                children: [
                                  Avatar(name, radius: 23),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.bodyStrong
                                              .copyWith(fontSize: 14),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          [
                                            if (student
                                                .admissionNumber
                                                .isNotEmpty)
                                              student.admissionNumber,
                                            student.email,
                                          ].join(' · '),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.caption.copyWith(
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusChip.status(student.status),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: AppColors.muted,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddStudent() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _AddStudentDialog(repo: widget.repo, batches: _vm.batches),
    );
    if (saved == true && mounted) _reload();
  }
}

class _AddStudentDialog extends StatefulWidget {
  const _AddStudentDialog({required this.repo, required this.batches});

  final AdminRepository repo;
  final List<BatchRow> batches;

  @override
  State<_AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<_AddStudentDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _admissionNumber = TextEditingController();
  final _phone = TextEditingController();
  final _parentName = TextEditingController();
  final _parentPhone = TextEditingController();
  late final StudentFormViewModel _vm;
  String? _gender;
  String? _batchId;
  String? _dateOfBirth;

  @override
  void initState() {
    super.initState();
    _vm = StudentFormViewModel(widget.repo);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final payload = <String, dynamic>{
      'fullName': _name.text.trim(),
      'email': _email.text.trim(),
      if (_password.text.isNotEmpty) 'password': _password.text,
      if (_admissionNumber.text.trim().isNotEmpty)
        'admissionNumber': _admissionNumber.text.trim(),
      'phone': _phone.text.trim(),
      'parentName': _parentName.text.trim(),
      'parentPhone': _parentPhone.text.trim(),
      if (_gender != null) 'gender': _gender,
      if (_batchId != null) 'batchId': _batchId,
      if (_dateOfBirth != null) 'dateOfBirth': _dateOfBirth,
    }..removeWhere((key, value) => value is String && value.isEmpty);
    // The API requires a password or a phone number.
    if (_password.text.isEmpty && _phone.text.trim().isEmpty) {
      payload['phone'] = _email.text.trim();
    }
    final ok = await _vm.create(payload);
    if (!mounted) return;
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _admissionNumber.dispose();
    _phone.dispose();
    _parentName.dispose();
    _parentPhone.dispose();
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final saving = _vm.saving;
        return PopScope(
          canPop: !saving,
          child: Dialog(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Add a new student',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: saving
                              ? null
                              : () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Text(
                      'The student can sign in immediately with the email and password you set here.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Form(
                        key: _form,
                        child: Column(
                          children: [
                            _field(
                              _name,
                              'Full name',
                              Icons.person_outline,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Required'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _admissionNumber,
                              'Student ID',
                              Icons.badge_outlined,
                            ),
                            const SizedBox(height: 4),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Admission number on reports. Leave blank to generate one automatically.',
                                style: AppTextStyles.caption,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _email,
                              'Email',
                              Icons.mail_outline,
                              validator: (v) {
                                if (v == null || !v.contains('@')) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _password,
                              'Password (optional)',
                              Icons.lock_outline,
                            ),
                            const SizedBox(height: 4),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Leave blank to use the phone number as the initial password.',
                                style: AppTextStyles.caption,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _phone,
                              'Phone number',
                              Icons.phone_outlined,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _gender,
                              decoration: const InputDecoration(
                                labelText: 'Gender',
                                prefixIcon: Icon(Icons.wc_outlined),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'MALE',
                                  child: Text('Male'),
                                ),
                                DropdownMenuItem(
                                  value: 'FEMALE',
                                  child: Text('Female'),
                                ),
                                DropdownMenuItem(
                                  value: 'OTHER',
                                  child: Text('Other'),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _gender = value),
                            ),
                            const SizedBox(height: 12),
                            _dateField(),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _batchId,
                              decoration: const InputDecoration(
                                labelText: 'Batch (optional)',
                                prefixIcon: Icon(Icons.groups_outlined),
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('No batch yet'),
                                ),
                                ...widget.batches.map(
                                  (batch) => DropdownMenuItem(
                                    value: batch.id,
                                    child: Text('${batch.name}, ${batch.code}'),
                                  ),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _batchId = value),
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _parentName,
                              "Parent's name",
                              Icons.family_restroom_outlined,
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _parentPhone,
                              "Parent's phone",
                              Icons.contact_phone_outlined,
                            ),
                            if (_vm.error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _vm.error!,
                                style: const TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: saving
                                  ? null
                                  : () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: saving ? null : _save,
                              child: saving
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: AppColors.accentInk,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Save student'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    );
  }

  Widget _dateField() {
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime(now.year - 17),
          firstDate: DateTime(1990),
          lastDate: now,
        );
        if (picked != null && mounted) {
          setState(
            () => _dateOfBirth = picked.toIso8601String().split('T').first,
          );
        }
      },
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Date of birth',
          prefixIcon: Icon(Icons.cake_outlined),
        ),
        child: Text(
          _dateOfBirth ?? 'Select date',
          style: TextStyle(
            color: _dateOfBirth == null ? AppColors.muted : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class _EditStudentDialog extends StatefulWidget {
  const _EditStudentDialog({required this.repo, required this.student});

  final AdminRepository repo;
  final StudentDetail student;

  @override
  State<_EditStudentDialog> createState() => _EditStudentDialogState();
}

class _EditStudentDialogState extends State<_EditStudentDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.student.name);
  late final _admissionNumber = TextEditingController(
    text: widget.student.admissionNumber,
  );
  late final _phone = TextEditingController(text: widget.student.phone ?? '');
  late final _address = TextEditingController(
    text: widget.student.address ?? '',
  );
  late final _parentName = TextEditingController(
    text: widget.student.parentName ?? '',
  );
  late final _parentPhone = TextEditingController(
    text: widget.student.parentPhone ?? '',
  );
  late final _emergencyContact = TextEditingController(
    text: widget.student.emergencyContact ?? '',
  );
  late final StudentFormViewModel _vm;
  String? _gender;
  String? _dateOfBirth;

  @override
  void initState() {
    super.initState();
    _vm = StudentFormViewModel(widget.repo);
    _gender = widget.student.gender;
    _dateOfBirth = widget.student.dateOfBirth?.split('T').first;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final payload = <String, dynamic>{
      'fullName': _name.text.trim(),
      if (_admissionNumber.text.trim().isNotEmpty)
        'admissionNumber': _admissionNumber.text.trim(),
      'phone': _phone.text.trim(),
      'address': _address.text.trim(),
      'parentName': _parentName.text.trim(),
      'parentPhone': _parentPhone.text.trim(),
      'emergencyContact': _emergencyContact.text.trim(),
      if (_gender != null) 'gender': _gender,
      if (_dateOfBirth != null) 'dateOfBirth': _dateOfBirth,
    }..removeWhere((key, value) => value is String && value.isEmpty);
    final ok = await _vm.update(widget.student.id, payload);
    if (!mounted) return;
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _name.dispose();
    _admissionNumber.dispose();
    _phone.dispose();
    _address.dispose();
    _parentName.dispose();
    _parentPhone.dispose();
    _emergencyContact.dispose();
    _vm.dispose();
    super.dispose();
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final saving = _vm.saving;
        return PopScope(
          canPop: !saving,
          child: Dialog(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Edit student',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: saving
                              ? null
                              : () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      child: Form(
                        key: _form,
                        child: Column(
                          children: [
                            _field(
                              _name,
                              'Full name',
                              Icons.person_outline,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Required'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _admissionNumber,
                              'Student ID',
                              Icons.badge_outlined,
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _phone,
                              'Phone number',
                              Icons.phone_outlined,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _gender,
                              decoration: const InputDecoration(
                                labelText: 'Gender',
                                prefixIcon: Icon(Icons.wc_outlined),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'MALE',
                                  child: Text('Male'),
                                ),
                                DropdownMenuItem(
                                  value: 'FEMALE',
                                  child: Text('Female'),
                                ),
                                DropdownMenuItem(
                                  value: 'OTHER',
                                  child: Text('Other'),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _gender = value),
                            ),
                            const SizedBox(height: 12),
                            InkWell(
                              onTap: () async {
                                final now = DateTime.now();
                                final initial = DateTime.tryParse(
                                  _dateOfBirth ?? '',
                                );
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: initial ?? DateTime(now.year - 17),
                                  firstDate: DateTime(1990),
                                  lastDate: now,
                                );
                                if (picked != null && mounted) {
                                  setState(
                                    () => _dateOfBirth = picked
                                        .toIso8601String()
                                        .split('T')
                                        .first,
                                  );
                                }
                              },
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Date of birth',
                                  prefixIcon: Icon(Icons.cake_outlined),
                                ),
                                child: Text(
                                  _dateOfBirth ?? 'Select date',
                                  style: TextStyle(
                                    color: _dateOfBirth == null
                                        ? AppColors.muted
                                        : AppColors.ink,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _address,
                              'Address',
                              Icons.location_on_outlined,
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _parentName,
                              "Parent's name",
                              Icons.family_restroom_outlined,
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _parentPhone,
                              "Parent's phone",
                              Icons.contact_phone_outlined,
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _emergencyContact,
                              'Emergency contact',
                              Icons.health_and_safety_outlined,
                            ),
                            if (_vm.error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _vm.error!,
                                style: const TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: saving
                                  ? null
                                  : () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: saving ? null : _save,
                              child: saving
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: AppColors.accentInk,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Save changes'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StudentDetailDialog extends StatefulWidget {
  const _StudentDetailDialog({
    required this.repo,
    required this.studentId,
    required this.batches,
    required this.onChanged,
  });

  final AdminRepository repo;
  final String studentId;
  final List<BatchRow> batches;
  final VoidCallback onChanged;

  @override
  State<_StudentDetailDialog> createState() => _StudentDetailDialogState();
}

class _StudentDetailDialogState extends State<_StudentDetailDialog> {
  late final AdminStudentDetailViewModel _vm;
  String? _selectedBatchId;

  @override
  void initState() {
    super.initState();
    _vm = AdminStudentDetailViewModel(
      repo: widget.repo,
      studentId: widget.studentId,
    );
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<bool> _confirm(String title, String message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _act(
    Future<bool> Function() action, {
    bool closeNestedDialog = false,
  }) async {
    if (!mounted) return;
    final ok = await action();
    if (!mounted) return;
    if (!ok) {
      AppFeedback.error(context, _vm.error);
      return;
    }
    Navigator.pop(context);
    if (closeNestedDialog) Navigator.pop(context);
    widget.onChanged();
  }

  Future<void> _showEdit(StudentDetail student) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditStudentDialog(repo: widget.repo, student: student),
    );
    if (saved == true && mounted) {
      widget.onChanged();
      _vm.load();
    }
  }

  Future<void> _changeStatus(StudentDetail student, String status) async {
    const labels = {
      'ACTIVE': 'Active',
      'ON_HOLD': 'On hold',
      'DISCONTINUED': 'Discontinued',
    };
    final confirmed = await _confirm(
      'Mark ${labels[status] ?? status}?',
      status == 'ACTIVE'
          ? '${student.name} will be able to sign in again.'
          : '${student.name} will not be able to sign in until their status is changed again.',
    );
    if (!mounted || !confirmed) return;
    await _act(() => _vm.setStatus(status));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final vm = _vm;
        final busy = vm.busy;
        return Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
            child: vm.loading
                ? const LoadingView()
                : vm.hasError && vm.student == null
                ? ErrorView(vm.error, onRetry: _vm.load)
                : Builder(
                    builder: (context) {
                      final student = vm.student!;
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
                            child: Row(
                              children: [
                                Avatar(student.name),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        student.name,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${student.admissionNumber}, ${student.email}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Close',
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(Icons.close),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      StatusChip.status(student.status),
                                      Chip(
                                        label: Text(
                                          student.batchName ?? 'No batch',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _Metric(
                                          '${student.stats.courseProgress}%',
                                          'course progress',
                                        ),
                                      ),
                                      Expanded(
                                        child: _Metric(
                                          '${student.stats.attendancePercent}%',
                                          'attendance',
                                        ),
                                      ),
                                      Expanded(
                                        child: _Metric(
                                          '${student.stats.averageMarks}',
                                          'average marks',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Details',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  InfoRow('Course', student.courseTitle),
                                  InfoRow('Phone', student.phone),
                                  InfoRow('Gender', student.gender),
                                  InfoRow('Parent', student.parentName),
                                  InfoRow('Parent phone', student.parentPhone),
                                  InfoRow('Emergency', student.emergencyContact),
                                  InfoRow(
                                    'Submitted',
                                    '${student.stats.assignmentsSubmitted} assignments',
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Recent attendance',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  ...student.attendance
                                      .take(6)
                                      .map(
                                        (record) => ListTile(
                                          dense: true,
                                          title: Text(Fmt.date(record.date)),
                                          trailing: StatusChip.status(
                                            record.status,
                                          ),
                                        ),
                                      ),
                                  if (student.attendance.isEmpty)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Text(
                                        'No attendance records yet.',
                                        style: TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: AppColors.line),
                              ),
                            ),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => _showEdit(student),
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  label: const Text('Edit'),
                                ),
                                DropdownButton<String>(
                                  hint: const Text('Change status'),
                                  value:
                                      const [
                                        'ACTIVE',
                                        'ON_HOLD',
                                        'DISCONTINUED',
                                      ].contains(student.status)
                                      ? student.status
                                      : null,
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'ACTIVE',
                                      child: Text('Active'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'ON_HOLD',
                                      child: Text('On hold'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'DISCONTINUED',
                                      child: Text('Discontinued'),
                                    ),
                                  ],
                                  onChanged: busy
                                      ? null
                                      : (value) {
                                          if (value == null ||
                                              value == student.status) {
                                            return;
                                          }
                                          _changeStatus(student, value);
                                        },
                                ),
                                DropdownButton<String>(
                                  hint: const Text('Assign batch'),
                                  value: _selectedBatchId,
                                  items: widget.batches
                                      .map(
                                        (batch) => DropdownMenuItem(
                                          value: batch.id,
                                          child: Text(
                                            batch.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: busy
                                      ? null
                                      : (value) async {
                                          if (value == null) return;
                                          final confirmed = await _confirm(
                                            'Assign batch?',
                                            'Move ${student.name} to this batch?',
                                          );
                                          if (!mounted || !confirmed) return;
                                          setState(
                                            () => _selectedBatchId = value,
                                          );
                                          await _act(
                                            () => _vm.assignBatch(value),
                                          );
                                        },
                                ),
                                OutlinedButton(
                                  onPressed: busy
                                      ? null
                                      : () => _showResetPassword(student),
                                  child: const Text('Reset password'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        );
      },
    );
  }

  void _showResetPassword(StudentDetail student) {
    final controller = TextEditingController();
    final form = GlobalKey<FormState>();
    var resetting = false;
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (builderContext, setDialogState) => AlertDialog(
          title: Text("Reset ${student.firstNameOrEmail}'s password"),
          content: Form(
            key: form,
            child: TextFormField(
              controller: controller,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New password',
                helperText: 'Minimum 8 characters',
              ),
              validator: (value) => (value == null || value.length < 8)
                  ? 'Use at least 8 characters'
                  : null,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: (_vm.busy || resetting)
                  ? null
                  : () {
                      if (!form.currentState!.validate()) return;
                      setDialogState(() => resetting = true);
                      _act(
                        () => _vm.resetPassword(controller.text),
                        closeNestedDialog: true,
                      ).then((_) {
                        if (builderContext.mounted) {
                          setDialogState(() => resetting = false);
                        }
                      });
                    },
              child: Text(resetting ? 'Resetting…' : 'Reset'),
            ),
          ],
        ),
      ),
    ).then((_) => controller.dispose());
  }
}

extension on StudentDetail {
  String get firstNameOrEmail => name.split(' ').first;
}

class _Metric extends StatelessWidget {
  const _Metric(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.sm),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.ink),
        ),
      ],
    ),
  );
}
