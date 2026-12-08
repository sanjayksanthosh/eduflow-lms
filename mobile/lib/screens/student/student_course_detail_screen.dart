import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/lucide.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/student_repository.dart';
import '../../viewmodels/student_course_detail_view_model.dart';
import 'lesson_player_screen.dart';

/// Read-only course detail. Lesson completion is owned by the mentor, so this
/// page never exposes a completion toggle to students.
class StudentCourseDetailScreen extends StatefulWidget {
  const StudentCourseDetailScreen({
    super.key,
    required this.repo,
    required this.courseId,
    this.isEnrolledHint,
  });

  final StudentRepository repo;
  final String courseId;
  final bool? isEnrolledHint;

  @override
  State<StudentCourseDetailScreen> createState() =>
      _StudentCourseDetailScreenState();
}

class _StudentCourseDetailScreenState extends State<StudentCourseDetailScreen> {
  late final StudentCourseDetailViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = StudentCourseDetailViewModel(
      repo: widget.repo,
      courseId: widget.courseId,
    );
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _expressInterest() async {
    final message = await _vm.expressInterest();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _vm.hasError
              ? 'Could not send interest. Please try again.'
              : message ?? 'Interest sent to the admin.',
        ),
      ),
    );
  }

  Future<void> _openLink(String url) async {
    final absolute = _vm.mediaUrl(url);
    final uri = Uri.tryParse(absolute);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not open $absolute')));
    }
  }

  Future<void> _playLesson(Lesson lesson) async {
    final url = lesson.videoUrl;
    if (url == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonPlayerScreen(
          title: lesson.title,
          url: _vm.mediaUrl(url),
          provider: lesson.videoProvider,
        ),
      ),
    );
  }

  Future<void> _openLesson(Lesson lesson) async {
    if (lesson.locked) return;
    if (lesson.videoUrl == null && lesson.attachmentUrl == null) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(lesson.title),
          content: const Text(
            'Your mentor has not added a video or file to this lesson yet.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  lesson.title,
                  style: AppTextStyles.bodyStrong.copyWith(fontSize: 15),
                ),
              ),
            ),
            if (lesson.videoUrl != null)
              ListTile(
                leading: const AppAnimatedIcon(
                  AppIcons.play,
                  size: 22,
                  color: AppColors.accent,
                  trigger: AnimationTrigger.manual,
                ),
                title: const Text('Watch lesson video'),
                subtitle: Text(
                  lesson.videoProvider == 'GOOGLE_DRIVE'
                      ? 'Plays inside the app · Google Drive video'
                      : lesson.videoProvider == 'YOUTUBE'
                      ? 'Plays inside the app · YouTube video'
                      : 'Plays inside the app',
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _playLesson(lesson);
                },
              ),
            if (lesson.attachmentUrl != null)
              ListTile(
                leading: const AppAnimatedIcon(
                  AppIcons.file,
                  size: 22,
                  color: AppColors.accent,
                  trigger: AnimationTrigger.manual,
                ),
                title: Text(lesson.attachmentName ?? 'Open attachment'),
                subtitle: const Text('Lesson file'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openLink(lesson.attachmentUrl!);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlushBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) {
              final vm = _vm;
              if (vm.loading) {
                return const LoadingView(message: 'Opening course…');
              }
              if (vm.hasError) {
                return ErrorView(vm.error, onRetry: _vm.load);
              }
              final course = vm.course;
              if (course == null) {
                return const LoadingView(message: 'Opening course…');
              }
              final isEnrolled = widget.isEnrolledHint ?? course.isEnrolled;
              return Column(
                children: [
                  _DetailBar(
                    title: 'Course',
                    onBack: () => Navigator.of(context).maybePop(),
                    onRefresh: _vm.load,
                  ),
                  Expanded(
                    child: ScreenPadding(
                      child: ListView(
                        children: [
                          _CourseHero(course: course),
                          const SizedBox(height: AppSpacing.sm),
                          if (!isEnrolled) ...[
                            Align(
                              alignment: Alignment.centerLeft,
                              child: PrimaryButton(
                                label: vm.expressingInterest
                                    ? 'Sending…'
                                    : "I'm interested",
                                icon: Icons.favorite_border_rounded,
                                onPressed: vm.expressingInterest
                                    ? null
                                    : _expressInterest,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                          if (course.modules.isEmpty)
                            const EmptyView(
                              'No lessons published yet',
                              message: 'Your mentor will add lessons here.',
                              icon: Icons.playlist_play_outlined,
                            )
                          else
                            for (var m = 0; m < course.modules.length; m++) ...[
                              SectionHeader(
                                course.modules[m].title,
                                subtitle: course.modules[m].isCareerStage
                                    ? 'Career stage · ${course.modules[m].lessons.length} lessons'
                                    : '${course.modules[m].lessons.length} lessons',
                              ),
                              SoftCard(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Column(
                                  children: [
                                    for (
                                      var i = 0;
                                      i < course.modules[m].lessons.length;
                                      i++
                                    ) ...[
                                      if (i > 0)
                                        const SizedBox(height: AppSpacing.sm),
                                      _LessonRow(
                                        lesson: course.modules[m].lessons[i],
                                        onTap: () => _openLesson(
                                          course.modules[m].lessons[i],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                            ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DetailBar extends StatelessWidget {
  const _DetailBar({
    required this.title,
    required this.onBack,
    required this.onRefresh,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 14, 2),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.section.copyWith(fontSize: 16),
            ),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_outlined),
          ),
        ],
      ),
    );
  }
}

class _CourseHero extends StatelessWidget {
  const _CourseHero({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.accent, AppColors.accent2],
        ),
        borderRadius: BorderRadius.circular(AppRadius.hero),
        boxShadow: AppShadows.lifted,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -40,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  course.code.isEmpty ? 'COURSE' : course.code.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                course.title,
                style: AppTextStyles.title.copyWith(
                  color: Colors.white,
                  fontSize: 22,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${course.completedLessons}/${course.totalLessons} lessons complete',
                style: AppTextStyles.caption.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: (course.percent.clamp(0, 100)) / 100,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.24),
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Your mentor records lesson completion for your batch.',
                style: AppTextStyles.caption.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.lesson, required this.onTap});

  final Lesson lesson;
  final VoidCallback onTap;

  static String? _thumbnailUrl(Lesson lesson) {
    final url = lesson.videoUrl;
    if (url == null) return null;
    final provider = (lesson.videoProvider ?? '').toUpperCase();
    if (provider == 'YOUTUBE' ||
        url.contains('youtube.com') ||
        url.contains('youtu.be')) {
      final uri = Uri.tryParse(url);
      String? id;
      if (uri != null && uri.host.contains('youtube.com')) {
        id = uri.queryParameters['v'];
        if (id == null) {
          const markers = {'embed', 'shorts', 'live'};
          final index = uri.pathSegments.indexWhere(markers.contains);
          if (index >= 0 && index + 1 < uri.pathSegments.length) {
            id = uri.pathSegments[index + 1];
          }
        }
      } else if (uri != null &&
          uri.host == 'youtu.be' &&
          uri.pathSegments.isNotEmpty) {
        id = uri.pathSegments.first;
      }
      return id == null ? null : 'https://img.youtube.com/vi/$id/hqdefault.jpg';
    }
    if (!url.contains('drive.google.com')) return null;
    final match =
        RegExp(r'/file/d/([A-Za-z0-9_-]+)').firstMatch(url) ??
        RegExp(r'[?&]id=([A-Za-z0-9_-]+)').firstMatch(url);
    final id = match?.group(1);
    return id == null
        ? null
        : 'https://drive.google.com/thumbnail?id=$id&sz=w320';
  }

  @override
  Widget build(BuildContext context) {
    final playable =
        !lesson.locked &&
        (lesson.videoUrl != null || lesson.attachmentUrl != null);
    final color = lesson.locked
        ? AppColors.muted
        : lesson.completed
        ? AppColors.positive
        : AppColors.accent;
    final tint = lesson.locked
        ? AppColors.neutralSoft
        : lesson.completed
        ? AppColors.positiveSoft
        : AppColors.accentSoft;
    final iconWidget = AppAnimatedIcon(
      lesson.locked
          ? AppIcons.lock
          : lesson.completed
          ? AppIcons.check
          : playable
          ? AppIcons.play
          : AppIcons.file,
      size: 18,
      color: color,
      trigger: AnimationTrigger.manual,
    );

    return Semantics(
      button: !lesson.locked,
      child: Material(
        color: lesson.locked ? AppColors.neutralSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: lesson.locked ? null : onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _LessonThumb(
                  imageUrl: _thumbnailUrl(lesson),
                  locked: lesson.locked,
                  completed: lesson.completed,
                  tint: tint,
                  fallback: IconBadge(
                    iconWidget: iconWidget,
                    color: color,
                    tint: tint,
                    size: 36,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyStrong.copyWith(
                          fontSize: 13,
                          color: lesson.locked
                              ? AppColors.muted
                              : AppColors.ink,
                          decoration: lesson.completed
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lesson.locked
                            ? 'Locked — clear outstanding fees or ask your administrator.'
                            : [
                                lesson.completed
                                    ? 'Marked complete by your mentor'
                                    : 'Not completed yet',
                                if (lesson.duration > 0)
                                  '${lesson.duration} min',
                                if (lesson.videoUrl != null) 'video lesson',
                                if (lesson.attachmentUrl != null)
                                  'file attached',
                              ].join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                if (!lesson.locked)
                  AppAnimatedIcon(
                    lesson.completed ? AppIcons.check : AppIcons.chevronRight,
                    size: 18,
                    color: color,
                    trigger: AnimationTrigger.manual,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Video still shown on a lesson title card. Falls back to the existing icon
/// badge when a lesson has no video, or when the still cannot be loaded
/// (for example a Drive file that has not been shared yet).
class _LessonThumb extends StatelessWidget {
  const _LessonThumb({
    required this.imageUrl,
    required this.locked,
    required this.completed,
    required this.tint,
    required this.fallback,
  });

  final String? imageUrl;
  final bool locked;
  final bool completed;
  final Color tint;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null) return fallback;

    return SizedBox(
      width: 92,
      height: 56,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              url,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => Container(
                color: tint,
                alignment: Alignment.center,
                child: fallback,
              ),
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : Container(color: tint),
            ),
            if (locked)
              Container(
                color: Colors.black.withValues(alpha: 0.45),
                child: const Center(
                  child: Icon(
                    Icons.lock_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              )
            else
              Positioned(
                right: 4,
                bottom: 4,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    completed ? Icons.check_rounded : Icons.play_arrow_rounded,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
