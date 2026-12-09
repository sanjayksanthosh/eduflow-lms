import 'package:flutter/material.dart';

import '../../core/feedback.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/student_repository.dart';
import '../../viewmodels/student_courses_view_model.dart';
import '../shared/course_showcase_card.dart';
import 'student_course_detail_screen.dart';
import 'student_course_preview_screen.dart';

/// The course catalogue. Every available course is listed here, not just the
/// ones the student is already enrolled in.
class StudentCoursesScreen extends StatefulWidget {
  const StudentCoursesScreen({super.key, required this.repo});

  final StudentRepository repo;

  @override
  State<StudentCoursesScreen> createState() => _StudentCoursesScreenState();
}

class _StudentCoursesScreenState extends State<StudentCoursesScreen> {
  late final StudentCoursesViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = StudentCoursesViewModel(widget.repo);
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  void _openAllCourses(List<Course> courses) {
    if (courses.isEmpty) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (ctx, controller) => Column(
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(4))),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(children: [Text('All courses', style: AppTextStyles.section), const Spacer(), Text('${courses.length} courses', style: AppTextStyles.caption)]),
            ),
            Expanded(
              child: ListView.separated(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: courses.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (ctx, i) {
                  final course = courses[i];
                  return CourseShowcaseCard(
                    course: course,
                    interestSent: _vm.interestedCourses.contains(course.id),
                    onTap: () { Navigator.pop(ctx); _openCourse(course); },
                    onInterest: () => _expressInterest(course),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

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
    if (mounted) _vm.reload();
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final vm = _vm;
        if (vm.loading) {
          return const LoadingView(message: 'Loading course catalogue…');
        }
        if (vm.hasError) {
          return ErrorView(vm.error, onRetry: _vm.load);
        }

        final courses = vm.courses;
        final enrolled = courses.where((course) => course.isEnrolled).toList();
        final average = enrolled.isEmpty
            ? 0
            : (enrolled.fold<int>(0, (sum, item) => sum + item.percent) /
                      enrolled.length)
                  .round();

        return ScreenPadding(
          child: RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.surface,
            onRefresh: () async => _vm.reload(),
            child: ListView(
              children: [
                Entrance(
                  child: PageHero(
                    eyebrow: 'Course catalogue',
                    title: 'Explore courses',
                    subtitle:
                        'Browse everything available, then tell the admin '
                        'which course interests you.',
                    action: PillTag(
                      '${courses.length} available',
                      icon: Icons.menu_book_outlined,
                    ),
                  ),
                ),
                if (enrolled.isNotEmpty) ...[
                  Entrance(
                    delay: 60,
                    child: SoftCard(
                      gradient: const [Color(0xFFFFFFFF), Color(0xFFFFF4F9)],
                      borderColor: AppColors.pink200,
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 74,
                            height: 74,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 74,
                                  height: 74,
                                  child: CircularProgressIndicator(
                                    value: average / 100,
                                    strokeWidth: 8,
                                    backgroundColor: AppColors.pink200,
                                    color: AppColors.accent,
                                  ),
                                ),
                                Text(
                                  '$average%',
                                  style: AppTextStyles.bodyStrong.copyWith(
                                    fontSize: 17,
                                    color: AppColors.accentDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your learning',
                                  style: AppTextStyles.section,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${enrolled.length} enrolled course'
                                  '${enrolled.length == 1 ? '' : 's'} · '
                                  '$average% overall progress',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (enrolled.isNotEmpty) ...[
                  SectionHeader(
                    'Your courses',
                    subtitle: 'Courses you are enrolled in',
                    onTap: _vm.reload,
                    actionLabel: 'Refresh',
                  ),
                  for (var i = 0; i < enrolled.length; i++) ...[
                    Entrance(
                      delay: 80 + (i.clamp(0, 5) * 35),
                      child: CourseShowcaseCard(
                        course: enrolled[i],
                        interestSent: _vm.interestedCourses.contains(
                          enrolled[i].id,
                        ),
                        onTap: () => _openCourse(enrolled[i]),
                        onInterest: () => _expressInterest(enrolled[i]),
                      ),
                    ),
                    if (i != enrolled.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                ],
                SectionHeader(
                  'Featured courses',
                  subtitle: courses.isEmpty
                      ? 'The catalogue is being prepared'
                      : 'Other courses available to explore',
                  onTap: () => _openAllCourses(courses.where((c) => !c.isEnrolled).toList()),
                  actionLabel: 'View more',
                ),
                if (courses.where((c) => !c.isEnrolled).isEmpty &&
                    enrolled.isEmpty)
                  const EmptyView(
                    'No courses available yet',
                    message: 'The admin will publish the catalogue soon.',
                    icon: Icons.menu_book_outlined,
                  )
                else if (courses.where((c) => !c.isEnrolled).isEmpty)
                  const EmptyView(
                    'No more courses to explore',
                    message: 'You are enrolled in all available courses.',
                    icon: Icons.menu_book_outlined,
                    compact: true,
                  )
                else ...[
                  for (
                    var i = 0;
                    i < courses.where((c) => !c.isEnrolled).toList().length;
                    i++
                  )
                    Builder(
                      builder: (context) {
                        final featured = courses
                            .where((c) => !c.isEnrolled)
                            .toList();
                        final course = featured[i];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: i == featured.length - 1
                                ? 0
                                : AppSpacing.md,
                          ),
                          child: Entrance(
                            delay: 80 + (i.clamp(0, 5) * 35),
                            child: CourseShowcaseCard(
                              course: course,
                              interestSent: _vm.interestedCourses.contains(
                                course.id,
                              ),
                              onTap: () => _openCourse(course),
                              onInterest: () => _expressInterest(course),
                            ),
                          ),
                        );
                      },
                    ),
                ],
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        );
      },
    );
  }
}
