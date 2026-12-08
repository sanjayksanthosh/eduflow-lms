import 'package:flutter/material.dart';

import '../../core/feedback.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/mentor_repository.dart';
import '../../viewmodels/mentor_student_detail_view_model.dart';

/// Mentor-side learner detail. Heavy profile, attendance and lesson data is
/// fetched only when the mentor opens that tab.
class MentorStudentDetailScreen extends StatefulWidget {
  const MentorStudentDetailScreen({
    super.key,
    required this.repo,
    required this.student,
    this.initialTab = 0,
  });

  final MentorRepository repo;
  final MentorStudent student;
  final int initialTab;

  @override
  State<MentorStudentDetailScreen> createState() =>
      _MentorStudentDetailScreenState();
}

class _MentorStudentDetailScreenState extends State<MentorStudentDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late final MentorStudentDetailViewModel _vm;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 3),
    );
    _vm = MentorStudentDetailViewModel(
      repo: widget.repo,
      student: widget.student,
    );
    _vm.loadFor(_tabs.index);
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) _vm.loadFor(_tabs.index);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _toggleLesson(MentorLesson lesson) async {
    final ok = await _vm.toggleLesson(lesson);
    if (!mounted) return;
    if (ok) {
      AppFeedback.success(context, 'Lesson completion updated.');
    } else {
      AppFeedback.error(context, 'Could not update lesson completion.');
    }
  }

  Future<void> _setAllLessonsCompleted(bool completed) async {
    if (_vm.student.batchId == null) return;
    final result = await _vm.setAllLessonsCompleted(completed);
    if (!mounted) return;
    if (result.noTargets) {
      AppFeedback.info(
        context,
        completed
            ? 'All lessons are already marked done.'
            : 'No completed lessons to clear.',
      );
    } else if (result.success) {
      AppFeedback.success(
        context,
        completed
            ? 'All lessons marked as done.'
            : 'Progress cleared for all lessons.',
      );
    } else {
      AppFeedback.error(
        context,
        'Updated ${result.total - result.failed} lesson(s), '
        '${result.failed} failed.',
      );
    }
  }

  Future<void> _markUpToLesson(int index, bool completed) async {
    if (_vm.student.batchId == null) return;
    final result = await _vm.markUpToLesson(index, completed);
    if (!mounted) return;
    if (result.noTargets) {
      AppFeedback.info(context, 'Those lessons are already up to date.');
    } else if (result.success) {
      AppFeedback.success(
        context,
        completed
            ? 'Marked lessons up to here as done.'
            : 'Cleared progress up to here.',
      );
    } else {
      AppFeedback.error(
        context,
        'Updated ${result.total - result.failed} lesson(s), '
        '${result.failed} failed.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final student = _vm.student;
        final stats = student.stats;
        return Scaffold(
          appBar: AppBar(title: Text(student.name)),
          body: Column(
            children: [
              ScreenPadding(
                child: PageHero(
                  eyebrow: student.admissionNumber,
                  title: student.name,
                  subtitle:
                      '${student.batchName ?? 'No batch'} · '
                      '${student.email}',
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _Metric('${stats.courseProgress}%', 'progress'),
                    _Metric('${stats.attendancePercent}%', 'attendance'),
                    _Metric('${stats.averageMarks}', 'avg marks'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TabBar(
                controller: _tabs,
                labelColor: AppColors.accent,
                unselectedLabelColor: AppColors.muted,
                indicatorColor: AppColors.accent,
                isScrollable: true,
                tabs: const [
                  Tab(text: 'Overview'),
                  Tab(text: 'Profile'),
                  Tab(text: 'Attendance'),
                  Tab(text: 'Lessons'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    _Overview(student: student),
                    if (_vm.profileLoading)
                      const InlineLoader(message: 'Opening profile…')
                    else if (_vm.profileError != null)
                      ErrorView(_vm.profileError, onRetry: _vm.loadProfile)
                    else if (_vm.profile == null)
                      const InlineLoader(message: 'Opening profile…')
                    else
                      Builder(
                        builder: (context) {
                          final detail = _vm.profile!;
                          return ScreenPadding(
                          child: ListView(
                            children: [
                              InfoRow('Course', detail.courseTitle),
                              InfoRow('Phone', detail.phone),
                              InfoRow('Parent', detail.parentName),
                              InfoRow('Parent phone', detail.parentPhone),
                              InfoRow('Emergency', detail.emergencyContact),
                              InfoRow(
                                'Submissions',
                                '${detail.stats.assignmentsSubmitted} submitted',
                              ),
                              const SizedBox(height: AppSpacing.md),
                              SectionHeader(
                                'Recent submissions',
                                subtitle: '${detail.submissions.length} total',
                              ),
                              if (detail.submissions.isEmpty)
                                const EmptyView(
                                  'No submissions yet',
                                  icon: Icons.inbox_outlined,
                                  compact: true,
                                )
                              else
                                Card(
                                  child: Column(
                                    children: [
                                      for (final submission
                                          in detail.submissions.take(5)) ...[
                                        ListTile(
                                          dense: true,
                                          title: Text(
                                            submission.assignmentTitle ??
                                                'Assignment',
                                            style: AppTextStyles.body.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          subtitle: Text(
                                            Fmt.date(submission.submittedAt),
                                          ),
                                          trailing: Text(
                                            submission.marks == null
                                                ? 'Not graded'
                                                : '${submission.marks}/${submission.maxMarks ?? 100}',
                                            style: AppTextStyles.caption,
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
                    if (_vm.attendanceLoading)
                      const InlineLoader(message: 'Opening attendance…')
                    else if (_vm.attendanceError != null)
                      ErrorView(
                        _vm.attendanceError,
                        onRetry: _vm.loadAttendance,
                      )
                    else if (_vm.attendance == null)
                      const InlineLoader(message: 'Opening attendance…')
                    else
                      Builder(
                        builder: (context) {
                          final history = _vm.attendance!;
                          return ScreenPadding(
                          child: ListView(
                            children: [
                              PageHero(
                                title: '${history.percent}%',
                                subtitle:
                                    '${history.total} classes recorded',
                              ),
                              Card(
                                child: history.records.isEmpty
                                    ? const EmptyView(
                                        'No attendance records',
                                        icon: Icons.calendar_month_outlined,
                                        compact: true,
                                      )
                                    : Column(
                                        children: [
                                          for (final record
                                              in history.records.take(8)) ...[
                                            ListTile(
                                              dense: true,
                                              title: Text(
                                                Fmt.date(record.date),
                                              ),
                                              subtitle: record.remarks == null
                                                  ? null
                                                  : Text(record.remarks!),
                                              trailing: StatusChip.status(
                                                record.status,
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
                    _LessonsTab(
                      lessons: _vm.lessons,
                      loading: _vm.lessonsLoading,
                      error: _vm.lessonsError,
                      batchId: student.batchId,
                      busyIds: _vm.busyLessonIds,
                      onToggle: _toggleLesson,
                      onRetry: _vm.reloadLessons,
                      onMarkAll: (completed) =>
                          _setAllLessonsCompleted(completed),
                      onMarkUpTo: (index, completed) =>
                          _markUpToLesson(index, completed),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.student});

  final MentorStudent student;

  @override
  Widget build(BuildContext context) {
    final stats = student.stats;
    return ScreenPadding(
      child: ListView(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader('At a glance'),
                  InfoRow('Admission number', student.admissionNumber),
                  InfoRow('Batch', student.batchName),
                  InfoRow('Attendance records', '${stats.attendanceRecords}'),
                  InfoRow(
                    'Assignments submitted',
                    '${stats.assignmentsSubmitted}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Open Profile or Lessons above only when you need the full detail.',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

class _LessonsTab extends StatelessWidget {
  const _LessonsTab({
    required this.lessons,
    required this.loading,
    required this.error,
    required this.batchId,
    required this.busyIds,
    required this.onToggle,
    required this.onRetry,
    required this.onMarkAll,
    required this.onMarkUpTo,
  });

  final MentorStudentLessons? lessons;
  final bool loading;
  final String? error;
  final String? batchId;
  final Set<String> busyIds;
  final void Function(MentorLesson lesson) onToggle;
  final VoidCallback onRetry;
  final void Function(bool completed) onMarkAll;
  final void Function(int index, bool completed) onMarkUpTo;

  @override
  Widget build(BuildContext context) {
    if (batchId == null) {
      return const EmptyView(
        'No batch assigned',
        message: 'Assign this student to a batch to manage lessons.',
        icon: Icons.groups_outlined,
      );
    }
    if (loading) {
      return const InlineLoader(message: 'Opening lessons…');
    }
    if (error != null) {
      return ErrorView(error, onRetry: onRetry);
    }
    final lessons = this.lessons?.lessons ?? const <MentorLesson>[];
    if (lessons.isEmpty) {
          return const EmptyView(
            'No lessons published',
            message: 'Lessons in this batch course will appear here.',
            icon: Icons.playlist_play_outlined,
          );
        }
        final anyBusy = busyIds.isNotEmpty;
        final allDone =
            lessons.isNotEmpty && lessons.every((lesson) => lesson.completed);
        return ScreenPadding(
          child: ListView(
            children: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: anyBusy || allDone
                          ? null
                          : () => onMarkAll(true),
                      icon: const Icon(Icons.done_all_rounded, size: 18),
                      label: const Text('Mark all done'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: anyBusy || lessons.every((l) => !l.completed)
                          ? null
                          : () => onMarkAll(false),
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('Clear all'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Quickly set this student\'s lesson progress for this course.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < lessons.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                Card(
                  child: CheckboxListTile(
                    value: lessonCompleted(lessons[i]),
                    onChanged: busyIds.contains(lessons[i].id)
                        ? null
                        : (_) => onToggle(lessons[i]),
                    title: Text(
                      lessons[i].title,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: lessons[i].completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      lessons[i].markedByMentor
                          ? '${lessons[i].moduleTitle} · marked by you'
                          : lessons[i].moduleTitle,
                    ),
                    secondary: busyIds.contains(lessons[i].id)
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : PopupMenuButton<String>(
                            tooltip: 'Quick actions',
                            onSelected: (v) {
                              if (v == 'up_to_done') onMarkUpTo(i, true);
                              if (v == 'up_to_clear') onMarkUpTo(i, false);
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'up_to_done',
                                child: Text('Mark up to here (done)'),
                              ),
                              PopupMenuItem(
                                value: 'up_to_clear',
                                child: Text('Clear up to here'),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ],
          ),
        );
  }

  bool lessonCompleted(MentorLesson lesson) => lesson.completed;
}

class _Metric extends StatelessWidget {
  const _Metric(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTextStyles.section),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    ),
  );
}
