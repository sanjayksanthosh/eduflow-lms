import 'package:flutter/material.dart';

import '../../core/feedback.dart';
import '../../core/format.dart';
import '../../core/lucide.dart';
import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/student_repository.dart';
import '../../viewmodels/student_home_view_model.dart';
import '../shared/course_showcase_card.dart';
import 'student_batch_detail_screen.dart';
import 'student_course_detail_screen.dart';
import 'student_course_preview_screen.dart';
import '../shared/academic_calendar_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({
    super.key,
    required this.user,
    required this.repo,
    this.onNavigate,
    this.onOpenNotifications,
    this.notificationVersion = 0,
  });

  final AuthUser user;
  final StudentRepository repo;
  final void Function(AppSection)? onNavigate;
  final VoidCallback? onOpenNotifications;
  final int notificationVersion;

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  late final StudentHomeViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = StudentHomeViewModel(widget.repo);
    _vm.loadInitial();
  }

  @override
  void didUpdateWidget(StudentHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.notificationVersion != widget.notificationVersion) {
      _vm.loadInitial();
    }
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  void _navigate(AppSection section) => widget.onNavigate?.call(section);

  void _reload() => _vm.loadInitial();

  Future<void> _refresh() => _vm.refresh();

  Future<void> _openCourse(Course course) async {
    if (course.isEnrolled) {
      await Navigator.of(context).push(
        AppPageRoute(
          child: StudentCourseDetailScreen(
            repo: widget.repo,
            courseId: course.id,
            isEnrolledHint: true,
          ),
        ),
      );
    } else {
      await Navigator.of(context).push(
        AppPageRoute(
          child: StudentCoursePreviewScreen(
            repo: widget.repo,
            courseId: course.id,
            initialCourse: course,
          ),
        ),
      );
    }
    if (mounted) _reload();
  }

  Future<void> _expressInterest(Course course) async {
    final message = await _vm.expressInterest(course);
    if (!mounted) return;
    if (_vm.hasError) {
      AppFeedback.error(context, _vm.error);
    } else {
      AppFeedback.success(
        context,
        message ?? 'Your interest has been sent to the admin.',
      );
    }
  }

  Future<void> _markAllRead() async {
    if (_vm.markingAllNotifications) return;
    await _vm.markAllRead();
    if (!mounted) return;
    if (_vm.hasError) {
      AppFeedback.error(context, _vm.error);
    } else {
      AppFeedback.success(context, 'Notifications marked as read.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final vm = _vm;
        if (vm.loading) {
          return const LoadingView(message: 'Preparing your day…');
        }
        if (vm.hasError) {
          return ErrorView(vm.error, onRetry: _vm.loadInitial);
        }
        final data = vm.dashboard;
        if (data == null) {
          return const LoadingView(message: 'Preparing your day…');
        }
        final assignments = data.assignments.take(3).toList();
        final marks = data.marks.take(2).toList();
        final sessions = [
          if (data.currentBatch != null) data.currentBatch!,
          if (data.nextBatch != null) data.nextBatch!,
        ];

        return RefreshIndicator(
          color: AppColors.accent,
          backgroundColor: AppColors.surface,
          onRefresh: _refresh,
          child: ScreenPadding(
            child: ListView(
              children: [
                Entrance(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${widget.user.firstName}',
                          style: AppTextStyles.display,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Keep learning, keep growing!',
                          style: AppTextStyles.caption.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                Entrance(
                  delay: 60,
                  child: SoftCard(
                    padding: const EdgeInsets.all(18),
                    borderColor: AppColors.line,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'YOUR BATCH',
                                    style: AppTextStyles.micro.copyWith(
                                      color: AppColors.accent,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    data.batchName ?? 'No batch yet',
                                    style: AppTextStyles.title,
                                  ),
                                  if (data.courseTitle != null) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      data.courseTitle!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconBadge(
                              iconWidget: const AppAnimatedIcon(
                                AppIcons.book,
                                size: 24,
                                color: AppColors.accent,
                                trigger: AnimationTrigger.manual,
                              ),
                              color: AppColors.accent,
                              tint: AppColors.surface,
                              size: 46,
                              iconSize: 24,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _InlineMetric(
                                '${data.stats.courseProgress}%',
                                'Progress',
                                color: AppColors.accent,
                              ),
                            ),
                            const _MetricDivider(),
                            Expanded(
                              child: _InlineMetric(
                                '${data.stats.attendancePercent}%',
                                'Attendance',
                                color: AppColors.chartBlue,
                              ),
                            ),
                            const _MetricDivider(),
                            Expanded(
                              child: _InlineMetric(
                                '${data.stats.averageMarks}',
                                'Avg marks',
                                color: AppColors.chartMint,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: _PinkPillButton(
                            label: 'View details',
                            icon: Icons.arrow_forward_rounded,
                            onTap: data.batchName == null
                                ? () => _navigate(AppSection.courses)
                                : () => Navigator.of(context).push(
                                      AppPageRoute(
                                        child: StudentBatchDetailScreen(repo: widget.repo),
                                      ),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  'Academic calendar',
                  subtitle: 'Important dates and announcements',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AcademicCalendarScreen(loader: () => widget.repo.calendar(), title: 'Academic Calendar'))),
                ),
                SoftCard(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AcademicCalendarScreen(loader: () => widget.repo.calendar(), title: 'Academic Calendar'))),
                  child: const ListTile(
                    leading: Icon(Icons.calendar_month_outlined, color: AppColors.accent),
                    title: Text('View academic calendar'),
                    subtitle: Text('Holidays and announcements shown by date'),
                    trailing: Icon(Icons.chevron_right_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  'Featured courses',
                  subtitle: 'Preview what is available and show interest',
                  onTap: () => _navigate(AppSection.courses),
                ),
                const SizedBox(height: 12),
                Entrance(
                  delay: 120,
                  child: SizedBox(
                    height: 332,
                    child: _FeaturedCoursesSection(
                      courses: vm.featuredCourses,
                      interested: vm.interestedCourses,
                      onTapCourse: _openCourse,
                      onExpressInterest: _expressInterest,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  'Upcoming sessions',
                  onTap: () => _navigate(AppSection.attendance),
                ),
                SoftCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: sessions.isEmpty
                      ? const EmptyView(
                          'No sessions scheduled',
                          message: 'Your next class will appear here.',
                          iconWidget: AppAnimatedIcon(
                            AppIcons.calendar,
                            size: 17,
                            color: AppColors.accent,
                            trigger: AnimationTrigger.manual,
                          ),
                          compact: true,
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < sessions.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              _SessionRow(
                                slot: sessions[i],
                                onTap: () => _navigate(AppSection.attendance),
                              ),
                            ],
                          ],
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  'Coming up',
                  onTap: () => _navigate(AppSection.tasks),
                ),
                SoftCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: assignments.isEmpty
                      ? const EmptyView(
                          'Nothing due soon',
                          iconWidget: AppAnimatedIcon(
                            AppIcons.tasks,
                            size: 17,
                            color: AppColors.accent,
                            trigger: AnimationTrigger.manual,
                          ),
                          compact: true,
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < assignments.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              ListTile(
                                onTap: () => _navigate(AppSection.tasks),
                                leading: const IconBadge(
                                  iconWidget: AppAnimatedIcon(
                                    AppIcons.tasks,
                                    size: 18,
                                    color: AppColors.chartBlue,
                                    trigger: AnimationTrigger.manual,
                                  ),
                                  color: AppColors.chartBlue,
                                  tint: AppColors.infoSoft,
                                  size: 38,
                                ),
                                title: Text(
                                  assignments[i].title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodyStrong.copyWith(
                                    fontSize: 13.5,
                                  ),
                                ),
                                subtitle: Text(
                                  'Due ${Fmt.date(assignments[i].dueDate)}',
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 11.5,
                                  ),
                                ),
                                trailing: StatusChip.status(
                                  assignments[i].mySubmission?.status,
                                ),
                                dense: true,
                              ),
                            ],
                          ],
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  'Latest marks',
                  onTap: data.marks.length > 2
                      ? () => _navigate(AppSection.tasks)
                      : null,
                ),
                SoftCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: marks.isEmpty
                      ? const EmptyView(
                          'No graded work yet',
                          icon: Icons.grade_outlined,
                          compact: true,
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < marks.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              ListTile(
                                leading: const IconBadge(
                                  icon: Icons.grade_outlined,
                                  color: AppColors.chartMint,
                                  tint: AppColors.positiveSoft,
                                  size: 38,
                                ),
                                title: Text(
                                  marks[i].assignmentTitle ?? 'Assignment',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodyStrong.copyWith(
                                    fontSize: 13.5,
                                  ),
                                ),
                                subtitle: Text(
                                  'Graded ${Fmt.date(marks[i].gradedAt)}',
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 11.5,
                                  ),
                                ),
                                trailing: Text(
                                  '${marks[i].marks ?? 0}/${marks[i].maxMarks ?? 100}',
                                  style: AppTextStyles.bodyStrong.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                                dense: true,
                              ),
                            ],
                          ],
                        ),
                ),

                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  'Notifications',
                  action: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (vm.markingAllNotifications)
                        const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        _TextPill(label: 'Mark all read', onTap: _markAllRead),
                      if (widget.onOpenNotifications != null)
                        _TextPill(
                          label: 'Open',
                          onTap: widget.onOpenNotifications!,
                        ),
                    ],
                  ),
                ),
                SoftCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: _NotificationsPreview(vm: vm),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FeaturedCoursesSection extends StatelessWidget {
  const _FeaturedCoursesSection({
    required this.courses,
    required this.interested,
    required this.onTapCourse,
    required this.onExpressInterest,
  });

  final List<Course> courses;
  final Set<String> interested;
  final Future<void> Function(Course)? onTapCourse;
  final Future<void> Function(Course)? onExpressInterest;

  @override
  Widget build(BuildContext context) {
    final ordered = [
      ...courses.where((course) => course.isEnrolled),
      ...courses.where((course) => !course.isEnrolled),
    ].take(6).toList();
    if (ordered.isEmpty) {
      return const EmptyView(
        'No courses available yet',
        message: 'New courses will appear here.',
        icon: Icons.menu_book_outlined,
        compact: true,
      );
    }

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.zero,
      itemCount: ordered.length,
      separatorBuilder: (context, index) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final course = ordered[index];
        return CourseShowcaseCard(
          course: course,
          width: 286,
          compact: true,
          interestSent: interested.contains(course.id),
          onTap: () => onTapCourse?.call(course),
          onInterest: course.isEnrolled ? null : () => onExpressInterest?.call(course),
        );
      },
    );
  }
}

class _InlineMetric extends StatelessWidget {
  const _InlineMetric(this.value, this.label, {required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: AppTextStyles.bodyStrong.copyWith(
            fontSize: 17,
            color: color,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 1),
        Text(label, style: AppTextStyles.caption.copyWith(fontSize: 10.5)),
      ],
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 30,
    color: AppColors.line,
    margin: const EdgeInsets.symmetric(horizontal: 8),
  );
}

class _PinkPillButton extends StatelessWidget {
  const _PinkPillButton({
    required this.label,
    required this.onTap,
    required this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 6),
            Icon(icon, size: 14, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _TextPill extends StatelessWidget {
  const _TextPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.accentSoft,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: AppFonts.display,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: AppColors.accent,
          ),
        ),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.slot, required this.onTap});

  final ClassSlot slot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final parsed = Fmt.parseDate(slot.date ?? slot.occursAt);
    final day = parsed == null ? (slot.day ?? '—') : '${parsed.day}';
    final month = parsed == null
        ? ''
        : Fmt.date(parsed, pattern: 'MMM').toUpperCase();

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      leading: Container(
        width: 50,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.accentSoft,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day,
              style: AppTextStyles.bodyStrong.copyWith(
                fontSize: 17,
                color: AppColors.accentDark,
                height: 1.05,
              ),
            ),
            if (month.isNotEmpty)
              Text(
                month,
                style: AppTextStyles.micro.copyWith(
                  fontSize: 9,
                  color: AppColors.accent,
                ),
              ),
          ],
        ),
      ),
      title: Text(
        slot.courseTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.bodyStrong.copyWith(fontSize: 13.5),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          '${slot.batchName} · ${slot.displayTime}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(fontSize: 11.5),
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: const Text(
          'View',
          style: TextStyle(
            fontFamily: AppFonts.display,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _NotificationsPreview extends StatelessWidget {
  const _NotificationsPreview({required this.vm});

  final StudentHomeViewModel vm;

  @override
  Widget build(BuildContext context) {
    if (vm.loading) {
      return const InlineLoader(message: 'Checking notifications…');
    }
    if (vm.hasError) {
      return ErrorView(vm.error, compact: true, onRetry: vm.loadInitial);
    }
    final notices = vm.notifications.take(3).toList();
    if (notices.isEmpty) {
      return const EmptyView(
        'You are all caught up',
        iconWidget: AppAnimatedIcon(
          AppIcons.bell,
          size: 17,
          color: AppColors.accent,
          trigger: AnimationTrigger.manual,
        ),
        compact: true,
      );
    }
    return Column(
      children: [
        for (var i = 0; i < notices.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          ListTile(
            dense: true,
            leading: IconBadge(
              iconWidget: AppAnimatedIcon(
                AppIcons.bell,
                size: 17,
                color: notices[i].isRead ? AppColors.muted : AppColors.accent,
                trigger: AnimationTrigger.manual,
              ),
              color: notices[i].isRead ? AppColors.muted : AppColors.accent,
              tint: notices[i].isRead
                  ? AppColors.neutralSoft
                  : AppColors.accentSoft,
              size: 36,
            ),
            title: Text(
              notices[i].title,
              style: AppTextStyles.bodyStrong.copyWith(
                fontSize: 13,
                fontWeight: notices[i].isRead
                    ? FontWeight.w600
                    : FontWeight.w800,
              ),
            ),
            subtitle: Text(
              notices[i].content,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(fontSize: 11.5),
            ),
            trailing: vm.markingNotificationIds.contains(notices[i].id)
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            onTap: notices[i].isRead || vm.markingNotificationIds.contains(notices[i].id)
                ? null
                : () => vm.markRead(notices[i]),
          ),
        ],
      ],
    );
  }
}
