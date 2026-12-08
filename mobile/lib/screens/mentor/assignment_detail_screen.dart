import 'package:flutter/material.dart';

import '../../core/feedback.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/mentor_repository.dart';
import '../../viewmodels/mentor_assignment_detail_view_model.dart';

/// Full-page assignment review with grading. Kept as a pushed route so back
/// behaves like an app instead of closing a floating dialog.
class AssignmentDetailScreen extends StatefulWidget {
  const AssignmentDetailScreen({
    super.key,
    required this.repo,
    required this.assignment,
  });

  final MentorRepository repo;
  final Assignment assignment;

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  late final MentorAssignmentDetailViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = MentorAssignmentDetailViewModel(
      repo: widget.repo,
      assignment: widget.assignment,
    );
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _grade(Submission submission, int maxMarks) async {
    final marks = TextEditingController(
      text: submission.marks?.toString() ?? '',
    );
    final feedback = TextEditingController(text: submission.feedback ?? '');
    var busy = false;
    bool? saved;
    try {
      saved = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text('Grade ${submission.studentName ?? 'student'}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: marks,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Marks (out of $maxMarks)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: feedback,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Feedback'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: busy
                    ? null
                    : () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        setDialogState(() => busy = true);
                        final ok = await _vm.grade(
                          submission: submission,
                          maxMarks: maxMarks,
                          marksText: marks.text,
                          feedbackText: feedback.text,
                        );
                        if (!ok) {
                          if (dialogContext.mounted) {
                            AppFeedback.error(
                              dialogContext,
                              _vm.error ?? 'Could not save the grade.',
                            );
                          }
                          if (dialogContext.mounted) {
                            setDialogState(() => busy = false);
                          }
                          return;
                        }
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      },
                child: busy
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save grade'),
              ),
            ],
          ),
        ),
      );
    } finally {
      marks.dispose();
      feedback.dispose();
    }
    if (saved != true || !mounted) return;
    await _vm.reload();
    if (mounted) AppFeedback.success(context, 'Grade saved.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assignment'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _vm.load,
            icon: const Icon(Icons.refresh_outlined),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final vm = _vm;
          if (vm.loading) {
            return const LoadingView(message: 'Opening assignment…');
          }
          if (vm.hasError) {
            return ErrorView(vm.error, onRetry: _vm.load);
          }
          final assignment = vm.currentAssignment;
          if (assignment == null) {
            return const LoadingView(message: 'Opening assignment…');
          }
          final submissions = assignment.submissions ?? const <Submission>[];
          return ScreenPadding(
            child: ListView(
              children: [
                PageHero(
                  eyebrow: assignment.batchName ?? 'Batch',
                  title: assignment.title,
                  subtitle:
                      'Due ${Fmt.date(assignment.dueDate)} · '
                      '${assignment.maxMarks} marks',
                  action: StatusChip.status(assignment.status),
                ),
                if (assignment.description != null &&
                    assignment.description!.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        assignment.description!,
                        style: AppTextStyles.body,
                      ),
                    ),
                  ),
                if (assignment.instructions != null &&
                    assignment.instructions!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader('Instructions'),
                          Text(
                            assignment.instructions!,
                            style: AppTextStyles.body,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  'Submissions',
                  subtitle: '${submissions.length} student submissions',
                ),
                Card(
                  child: submissions.isEmpty
                      ? const EmptyView(
                          'No submissions yet',
                          message:
                              'Students will appear here after they submit.',
                          icon: Icons.inbox_outlined,
                          compact: true,
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < submissions.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              ListTile(
                                leading: Avatar(
                                  submissions[i].studentName ?? 'Student',
                                  radius: 18,
                                ),
                                title: Text(
                                  submissions[i].studentName ?? 'Student',
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  '${Fmt.date(submissions[i].submittedAt)} · '
                                  '${submissions[i].status.toLowerCase()}'
                                  '${submissions[i].fileName != null ? ' · ${submissions[i].fileName}' : ''}',
                                ),
                                trailing: FilledButton.tonal(
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(0, 34),
                                  ),
                                  onPressed: () => _grade(
                                    submissions[i],
                                    assignment.maxMarks,
                                  ),
                                  child: Text(
                                    submissions[i].marks == null
                                        ? 'Grade'
                                        : '${submissions[i].marks} marks',
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
