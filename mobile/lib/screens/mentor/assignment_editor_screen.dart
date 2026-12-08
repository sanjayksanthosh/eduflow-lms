import 'package:flutter/material.dart';

import '../../core/feedback.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../repos/mentor_repository.dart';
import '../../viewmodels/mentor_assignment_editor_view_model.dart';

/// Mentor assignment composer. The payload matches
/// `POST /api/mentor/assignments` exactly.
class AssignmentEditorScreen extends StatefulWidget {
  const AssignmentEditorScreen({super.key, required this.repo});

  final MentorRepository repo;

  @override
  State<AssignmentEditorScreen> createState() => _AssignmentEditorScreenState();
}

class _AssignmentEditorScreenState extends State<AssignmentEditorScreen> {
  final _form = GlobalKey<FormState>();
  late final MentorAssignmentEditorViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = MentorAssignmentEditorViewModel(widget.repo);
    _vm.loadBatches();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final initial =
        _vm.dueDate ?? DateTime.now().add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    _vm.setDueDate(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  Future<void> _save() async {
    if (_vm.saving) return;
    if (!_form.currentState!.validate()) return;
    final saved = await _vm.save();
    if (!mounted) return;
    if (saved) {
      AppFeedback.success(context, 'Assignment published to the batch.');
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New assignment')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final vm = _vm;
          if (vm.loading) {
            return const LoadingView(message: 'Loading batches…');
          }
          if (vm.hasError) {
            return ErrorView(vm.error, onRetry: _vm.loadBatches);
          }
          final batches = vm.batches;
          if (batches.isEmpty) {
            return const EmptyView(
              'No batches available',
              message: 'Ask an admin to assign a batch before publishing work.',
              icon: Icons.groups_outlined,
            );
          }
          final selectedBatchId =
              (vm.batchId != null && batches.any((b) => b.id == vm.batchId))
              ? vm.batchId!
              : batches.first.id;
          return ScreenPadding(
            child: Form(
              key: _form,
              child: ListView(
                children: [
                  PageHero(
                    eyebrow: 'Mentor workspace',
                    title: 'Create assignment',
                    subtitle:
                        'Students in the selected batch get a notification.',
                  ),
                  DropdownButtonFormField<String>(
                    key: ValueKey('batch-$selectedBatchId'),
                    isExpanded: true,
                    initialValue: selectedBatchId,
                    decoration: const InputDecoration(
                      labelText: 'Batch',
                      isDense: true,
                    ),
                    items: [
                      for (final batch in batches)
                        DropdownMenuItem<String>(
                          value: batch.id,
                          child: Text(
                            '${batch.name} · ${batch.studentCount}',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                    ],
                    onChanged: _vm.selectBatch,
                    validator: (value) => value == null || value.isEmpty
                        ? 'Choose a batch'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: vm.title,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Title is required'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: vm.description,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'What should students submit?',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: vm.instructions,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Instructions',
                      hintText: 'Submission format, links, or reminders',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: 140,
                    child: TextFormField(
                      controller: vm.maxMarks,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Max marks',
                        isDense: true,
                      ),
                      validator: (value) {
                        final marks = int.tryParse(value?.trim() ?? '');
                        if (marks == null || marks < 1) {
                          return 'Enter 1+';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _pickDueDate,
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        'Due ${vm.dueDate == null ? 'not set' : Fmt.dateTime(vm.dueDate!)}',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Allow late submission'),
                    subtitle: const Text(
                      'Students can submit after the due date.',
                    ),
                    value: vm.lateAllowed,
                    onChanged: _vm.setLateAllowed,
                  ),
                  if (vm.formError != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      vm.formError!,
                      style: const TextStyle(
                        color: AppColors.negative,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Publish assignment',
                    busy: vm.saving,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
