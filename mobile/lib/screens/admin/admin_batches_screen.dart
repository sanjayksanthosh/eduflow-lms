import 'package:flutter/material.dart';

import '../../core/feedback.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/admin_repository.dart';
import '../../viewmodels/admin_batches_view_model.dart';
import '../shared/batch_detail_screen.dart';
import 'admin_course_content_screen.dart';

const _batchStatuses = ['ACTIVE', 'COMPLETED', 'ARCHIVED'];
const _dayLabels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

class AdminBatchesScreen extends StatefulWidget {
  const AdminBatchesScreen({
    super.key,
    required this.repo,
    this.initialTab = 0,
  });

  final AdminRepository repo;
  final int initialTab;

  @override
  State<AdminBatchesScreen> createState() => _AdminBatchesScreenState();
}

class _AdminBatchesScreenState extends State<AdminBatchesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late final AdminBatchesViewModel _vm;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 3,
      initialIndex: widget.initialTab.clamp(0, 2),
      vsync: this,
    );
    _vm = AdminBatchesViewModel(widget.repo);
    _vm.load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _showBatchForm({BatchRow? batch}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _BatchFormDialog(
        repo: widget.repo,
        mentors: _vm.mentors,
        courses: _vm.courses,
        batch: batch,
      ),
    );
    if (saved == true && mounted) _vm.reload();
  }

  Future<void> _showBatchDetail(BatchRow batch) async {
    final result = await Navigator.of(context).push<String>(
      AppPageRoute(
        child: BatchDetailScreen(
          batch: batch,
          canManage: true,
          detail: () => _vm.batchDetail(batch.id),
          onDelete: () => _vm.deleteBatch(batch.id),
          onAssignStudents: (existing) => _assignStudents(batch, existing),
          onRemoveStudent: (student) =>
              _vm.removeStudent(batch.id, student.id),
        ),
      ),
    );
    if (!mounted) return;
    if (result == 'deleted' || result == 'changed') {
      _vm.reload();
    } else if (result == 'edit') {
      await _showBatchForm(batch: batch);
    }
  }

  Future<void> _deleteBatch(BatchRow batch) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete batch?'),
        content: Text('“${batch.name}” and its batch assignments will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _vm.deleteBatch(batch.id);
    if (mounted) _vm.reload();
  }

  Future<bool> _assignStudents(
    BatchRow batch,
    List<StudentRow> existing,
  ) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _AssignStudentsDialog(
        repo: widget.repo,
        batchId: batch.id,
        batchName: batch.name,
        existingIds: existing.map((student) => student.id).toSet(),
      ),
    );
    return saved == true;
  }

  Future<void> _showMentorForm({MentorRow? mentor}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _MentorFormDialog(repo: widget.repo, mentor: mentor),
    );
    if (saved == true && mounted) _vm.reload();
  }

  Future<void> _showCourseForm({CourseProgress? course}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _CourseFormDialog(repo: widget.repo, course: course),
    );
    if (saved == true && mounted) _vm.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
          child: Column(
            children: [
              AnimatedBuilder(
                animation: _tabs,
                builder: (context, _) {
                  const titles = [
                    (
                      'Cohorts',
                      'Batches',
                      'Create cohorts and track learners.',
                    ),
                    (
                      'People',
                      'Mentors',
                      'Assign mentors to guide each batch.',
                    ),
                    (
                      'Curriculum',
                      'Courses',
                      'The course catalog available to batches.',
                    ),
                  ];
                  final item = titles[_tabs.index.clamp(0, 2)];
                  return PageHero(
                    eyebrow: item.$1,
                    title: item.$2,
                    subtitle: item.$3,
                  );
                },
              ),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: AppColors.line),
                ),
                child: TabBar(
                  controller: _tabs,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.muted,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(height: 34, text: 'Batches'),
                    Tab(height: 34, text: 'Mentors'),
                    Tab(height: 34, text: 'Courses'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _BatchList(
                vm: _vm,
                onCreate: () => _showBatchForm(),
                onOpen: _showBatchDetail,
                onEdit: (batch) => _showBatchForm(batch: batch),
                onDelete: _deleteBatch,
              ),
              _MentorList(
                vm: _vm,
                onCreate: () => _showMentorForm(),
                onOpen: (mentor) => _showMentorForm(mentor: mentor),
              ),
              _CourseList(
                vm: _vm,
                onCreate: () => _showCourseForm(),
                onOpen: (course) {
                  Navigator.of(context)
                      .push(
                        MaterialPageRoute(
                          builder: (_) => AdminCourseContentScreen(
                            repo: widget.repo,
                            courseId: course.courseId,
                            courseTitle: course.title,
                          ),
                        ),
                      )
                      .then((_) {
                        if (mounted) _vm.reload();
                      });
                },
                onEdit: (course) => _showCourseForm(course: course),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BatchList extends StatelessWidget {
  const _BatchList({
    required this.vm,
    required this.onCreate,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final AdminBatchesViewModel vm;
  final VoidCallback onCreate;
  final Future<void> Function(BatchRow batch) onOpen;
  final Future<void> Function(BatchRow batch) onEdit;
  final Future<void> Function(BatchRow batch) onDelete;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: vm,
    builder: (context, _) {
      if (vm.batchesLoading) {
        return const LoadingView();
      }
      if (vm.batchesError != null) {
        return ErrorView(vm.batchesError, onRetry: vm.loadBatches);
      }
      final batches = vm.batches;
      return RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.surface,
        onRefresh: vm.loadBatches,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded),
                label: const Text('New batch'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (batches.isEmpty)
              const EmptyView(
                'No batches yet.',
                message:
                    'Create a batch to schedule classes and assign learners.',
                icon: Icons.groups_outlined,
              )
            else
              for (var i = 0; i < batches.length; i++)
                Column(
                  children: [
                    if (i > 0) const SizedBox(height: 10),
                    _BatchTile(
                      batch: batches[i],
                      onOpen: () => onOpen(batches[i]),
                      onEdit: () => onEdit(batches[i]),
                      onDelete: () => onDelete(batches[i]),
                    ),
                  ],
                ),
          ],
        ),
      );
    },
  );
}

class _BatchTile extends StatelessWidget {
  const _BatchTile({
    required this.batch,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final BatchRow batch;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.fromLTRB(14, 14, 12, 13),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IconBadge(
          icon: Icons.groups_outlined,
          color: AppColors.accent,
          tint: AppColors.accentSoft,
          size: 42,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      batch.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 6),
                  StatusChip.status(batch.status),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                batch.courseTitle.isEmpty ? 'No course set' : batch.courseTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(fontSize: 11.5),
              ),
              const SizedBox(height: 9),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MetaChip(
                    icon: Icons.tag_rounded,
                    label: batch.code.isEmpty ? 'No code' : batch.code,
                  ),
                  _MetaChip(
                    icon: Icons.people_alt_outlined,
                    label: '${batch.studentCount} students',
                  ),
                  _MetaChip(
                    icon: Icons.workspace_premium_outlined,
                    label: batch.mentorName ?? 'No mentor',
                  ),
                ],
              ),
              if (batch.scheduleLabel.isNotEmpty) ...[
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (var day = 0; day < 7; day++)
                            _ScheduleDayPill(
                              label: const [
                                'S',
                                'M',
                                'T',
                                'W',
                                'T',
                                'F',
                                'S',
                              ][day],
                              selected: batch.classDays.contains(day),
                            ),
                          if (batch.classTime != null &&
                              batch.classTime!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: 3),
                              child: Text(
                                batch.classTime!,
                                style: AppTextStyles.caption.copyWith(fontSize: 10),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 9),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.visibility_outlined, size: 15),
                    label: const Text('View details'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      textStyle: const TextStyle(fontSize: 11),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text('Edit'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      textStyle: const TextStyle(fontSize: 11),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, size: 15),
                    label: const Text('Delete'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      textStyle: const TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
      ],
    ),
  );
}

class _ScheduleDayPill extends StatelessWidget {
  const _ScheduleDayPill({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: selected ? AppColors.accent : Colors.transparent,
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? AppColors.accent : AppColors.line,
      ),
    ),
    child: Text(
      label,
      style: AppTextStyles.caption.copyWith(
        fontSize: 9,
        color: selected ? Colors.white : AppColors.muted,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.muted),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyles.caption.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}

class _MentorList extends StatelessWidget {
  const _MentorList({
    required this.vm,
    required this.onCreate,
    required this.onOpen,
  });

  final AdminBatchesViewModel vm;
  final VoidCallback onCreate;
  final void Function(MentorRow mentor) onOpen;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: vm,
    builder: (context, _) {
      if (vm.mentorsLoading) {
        return const LoadingView();
      }
      if (vm.mentorsError != null) {
        return ErrorView(vm.mentorsError, onRetry: vm.loadMentors);
      }
      final mentors = vm.mentors;
      return RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.surface,
        onRefresh: vm.loadMentors,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('New mentor'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (mentors.isEmpty)
              const EmptyView(
                'No mentors yet.',
                message: 'Add a mentor before assigning one to a batch.',
                icon: Icons.person_outline,
              )
            else
              for (var i = 0; i < mentors.length; i++)
                Column(
                  children: [
                    if (i > 0) const SizedBox(height: 10),
                    _MentorTile(mentors[i], () => onOpen(mentors[i])),
                  ],
                ),
          ],
        ),
      );
    },
  );
}

class _MentorTile extends StatelessWidget {
  const _MentorTile(this.mentor, this.onOpen);

  final MentorRow mentor;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.all(14),
    onTap: onOpen,
    child: Row(
      children: [
        Avatar(mentor.name, radius: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mentor.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 2),
              Text(
                '${mentor.email} · ${mentor.department ?? 'Mentor'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        PillTag(
          '${mentor.batchCount ?? 0} batches',
          color: AppColors.chartPurple,
          tint: const Color(0xFFF3E9FE),
        ),
      ],
    ),
  );
}

class _CourseList extends StatelessWidget {
  const _CourseList({
    required this.vm,
    required this.onCreate,
    required this.onOpen,
    required this.onEdit,
  });

  final AdminBatchesViewModel vm;
  final VoidCallback onCreate;
  final void Function(CourseProgress course) onOpen;
  final void Function(CourseProgress course) onEdit;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: vm,
    builder: (context, _) {
      if (vm.coursesLoading) {
        return const LoadingView();
      }
      if (vm.coursesError != null) {
        return ErrorView(vm.coursesError, onRetry: vm.loadCourses);
      }
      final courses = vm.courses;
      return RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.surface,
        onRefresh: vm.loadCourses,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded),
                label: const Text('New course'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (courses.isEmpty)
              const EmptyView(
                'No courses yet.',
                message: 'Add a course to use it in batches.',
                icon: Icons.menu_book_outlined,
              )
            else
              for (var i = 0; i < courses.length; i++)
                Column(
                  children: [
                    if (i > 0) const SizedBox(height: 10),
                    _CourseTile(
                      courses[i],
                      () => onOpen(courses[i]),
                      onEdit: () => onEdit(courses[i]),
                    ),
                  ],
                ),
          ],
        ),
      );
    },
  );
}

class _CourseTile extends StatelessWidget {
  const _CourseTile(this.course, this.onTap, {required this.onEdit});

  final CourseProgress course;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final details = <String>[];
    if (course.code != null && course.code!.isNotEmpty) {
      details.add(course.code!);
    }
    if (course.duration != null && course.duration!.isNotEmpty) {
      details.add(course.duration!);
    }
    if (course.fees != null) {
      details.add('₹${course.fees!.toStringAsFixed(0)}');
    }
    return SoftCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          IconBadge(
            icon: Icons.menu_book_outlined,
            color: AppColors.chartBlue,
            tint: AppColors.infoSoft,
            size: 42,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  details.isEmpty ? 'Course in the catalog' : details.join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(fontSize: 11.5),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.muted),
            onPressed: onEdit,
            tooltip: 'Edit course',
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}

String _isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

class _BatchFormDialog extends StatefulWidget {
  const _BatchFormDialog({
    required this.repo,
    required this.mentors,
    required this.courses,
    this.batch,
  });

  final AdminRepository repo;
  final List<MentorRow> mentors;
  final List<CourseProgress> courses;
  final BatchRow? batch;

  @override
  State<_BatchFormDialog> createState() => _BatchFormDialogState();
}

class _BatchFormDialogState extends State<_BatchFormDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _startDate = TextEditingController();
  final _endDate = TextEditingController();
  final _classTime = TextEditingController();
  final _capacity = TextEditingController(text: '30');
  final _description = TextEditingController();

  String? _courseId;
  String? _mentorId;
  String _status = 'ACTIVE';
  List<int> _classDays = <int>[];
  late final BatchFormViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = BatchFormViewModel(repo: widget.repo, batchId: widget.batch?.id);
    final batch = widget.batch;
    if (batch != null) {
      _name.text = batch.name;
      _code.text = batch.code;
      _startDate.text = batch.startDate == null
          ? ''
          : _isoDate(batch.startDate!);
      _endDate.text = batch.endDate == null ? '' : _isoDate(batch.endDate!);
      _classTime.text = batch.classTime ?? '';
      _capacity.text = '${batch.capacity ?? 30}';
      _description.text = batch.description ?? '';
      _courseId = batch.courseId.isEmpty ? null : batch.courseId;
      _mentorId = batch.mentorId;
      _status = _batchStatuses.contains(batch.status) ? batch.status : 'ACTIVE';
      _classDays = [...batch.classDays];
    } else if (widget.courses.isNotEmpty) {
      _courseId = widget.courses.first.courseId;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _startDate.dispose();
    _endDate.dispose();
    _classTime.dispose();
    _capacity.dispose();
    _description.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final initial = DateTime.tryParse(controller.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) controller.text = _isoDate(picked);
  }

  Future<void> _pickTime() async {
    final parts = _classTime.text.split(':');
    final initial = parts.length == 2
        ? TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 9,
            minute: int.tryParse(parts[1]) ?? 0,
          )
        : const TimeOfDay(hour: 9, minute: 0);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      _classTime.text =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final payload = <String, dynamic>{
      'name': _name.text.trim(),
      if (_code.text.trim().isNotEmpty) 'code': _code.text.trim(),
      'courseId': _courseId,
      'mentorId': _mentorId,
      'startDate': _startDate.text.trim().isEmpty
          ? null
          : _startDate.text.trim(),
      'endDate': _endDate.text.trim().isEmpty ? null : _endDate.text.trim(),
      'capacity': int.tryParse(_capacity.text.trim()) ?? 30,
      'status': _status,
      'description': _description.text.trim(),
      'classDays': _classDays,
      'classTime': _classTime.text.trim().isEmpty
          ? null
          : _classTime.text.trim(),
    };
    final ok = await _vm.save(payload);
    if (!mounted) return;
    if (ok) Navigator.pop(context, true);
  }

  Widget _dateField(String label, TextEditingController controller) =>
      TextFormField(
        controller: controller,
        readOnly: true,
        onTap: () => _pickDate(controller),
        decoration: InputDecoration(
          labelText: label,
          hintText: 'YYYY-MM-DD',
          suffixIcon: const Icon(Icons.event_outlined),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) return null;
          return DateTime.tryParse(value.trim()) == null
              ? 'Enter a valid date'
              : null;
        },
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final saving = _vm.saving;
      return PopScope(
    canPop: !saving,
    child: Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.batch == null ? 'Create batch' : 'Edit batch',
                      style: AppTextStyles.section.copyWith(fontSize: 18),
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
              child: Form(
                key: _form,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: 'Batch name',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Batch name is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _code,
                        decoration: const InputDecoration(
                          labelText: 'Batch code',
                          hintText: 'Generated if left empty',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _courseId,
                        decoration: const InputDecoration(labelText: 'Course'),
                        items: widget.courses
                            .map(
                              (course) => DropdownMenuItem(
                                value: course.courseId,
                                child: Text(course.title),
                              ),
                            )
                            .toList(),
                        onChanged: saving
                            ? null
                            : (value) => setState(() => _courseId = value),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Choose a course'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        initialValue: _mentorId,
                        decoration: const InputDecoration(labelText: 'Mentor'),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('No mentor yet'),
                          ),
                          ...widget.mentors.map(
                            (mentor) => DropdownMenuItem<String?>(
                              value: mentor.id,
                              child: Text('${mentor.name}, ${mentor.email}'),
                            ),
                          ),
                        ],
                        onChanged: saving
                            ? null
                            : (value) => setState(() => _mentorId = value),
                      ),
                      const SizedBox(height: 16),
                      _dateField('Start date', _startDate),
                      const SizedBox(height: 12),
                      _dateField('End date', _endDate),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _classTime,
                        readOnly: true,
                        onTap: _pickTime,
                        decoration: const InputDecoration(
                          labelText: 'Weekly class time',
                          hintText: '09:30',
                          suffixIcon: Icon(Icons.schedule_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return null;
                          }
                          return RegExp(r'^([01]\d|2[0-3]):[0-5]\d$')
                                  .hasMatch(value.trim())
                              ? null
                              : 'Use 24-hour time such as 09:30';
                        },
                      ),
                      const SizedBox(height: 12),
                      const Text('Class days', style: AppTextStyles.section),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (var day = 0; day < 7; day++)
                            FilterChip(
                              label: Text(_dayLabels[day]),
                              selected: _classDays.contains(day),
                              onSelected: saving
                                  ? null
                                  : (selected) {
                                      setState(() {
                                        if (selected) {
                                          _classDays = [..._classDays, day]
                                            ..sort();
                                        } else {
                                          _classDays = _classDays
                                              .where((item) => item != day)
                                              .toList();
                                        }
                                      });
                                    },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _capacity,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Capacity',
                              ),
                              validator: (value) {
                                final capacity = int.tryParse(value ?? '');
                                if (capacity == null ||
                                    capacity < 1 ||
                                    capacity > 500) {
                                  return 'Use 1–500';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _status,
                              decoration: const InputDecoration(
                                labelText: 'Status',
                              ),
                              items: _batchStatuses
                                  .map(
                                    (status) => DropdownMenuItem(
                                      value: status,
                                      child: Text(status),
                                    ),
                                  )
                                  .toList(),
                              onChanged: saving
                                  ? null
                                  : (value) => setState(
                                      () => _status = value ?? 'ACTIVE',
                                    ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _description,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                      if (_vm.error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _vm.error!,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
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
                        onPressed: saving ? null : () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        label: widget.batch == null
                            ? 'Save batch'
                            : 'Save changes',
                        busy: saving,
                        onPressed: saving ? null : _save,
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

class _AssignStudentsDialog extends StatefulWidget {
  const _AssignStudentsDialog({
    required this.repo,
    required this.batchId,
    required this.batchName,
    required this.existingIds,
  });

  final AdminRepository repo;
  final String batchId;
  final String batchName;
  final Set<String> existingIds;

  @override
  State<_AssignStudentsDialog> createState() => _AssignStudentsDialogState();
}

class _AssignStudentsDialogState extends State<_AssignStudentsDialog> {
  final _search = TextEditingController();
  late final AssignStudentsViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = AssignStudentsViewModel(
      repo: widget.repo,
      batchId: widget.batchId,
      existingIds: widget.existingIds,
    );
    _vm.load();
  }

  @override
  void dispose() {
    _search.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ok = await _vm.save();
    if (!mounted) return;
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final saving = _vm.saving;
      final students = _vm.visibleStudents;
      return Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Assign to ${widget.batchName}',
                        style: AppTextStyles.section.copyWith(fontSize: 18),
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
                child: TextField(
                  controller: _search,
                  onChanged: _vm.setQuery,
                  decoration: const InputDecoration(
                    hintText: 'Search students',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _vm.loading
                    ? const LoadingView()
                    : _vm.hasError
                    ? ErrorView(_vm.error, onRetry: _vm.load)
                    : students.isEmpty
                    ? const EmptyView('No available students')
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];
                          return CheckboxListTile(
                            value: _vm.selected.contains(student.id),
                            onChanged: saving
                                ? null
                                : (checked) =>
                                      _vm.toggle(student.id, checked == true),
                            title: Text(student.name),
                            subtitle: Text(
                              '${student.admissionNumber} · ${student.email}',
                              style: AppTextStyles.caption,
                            ),
                          );
                        },
                      ),
              ),
              if (_vm.error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    _vm.error!,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.danger,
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
                        child: PrimaryButton(
                          label: _vm.selected.isEmpty
                              ? 'Assign students'
                              : 'Assign (${_vm.selected.length})',
                          busy: saving,
                          onPressed: _vm.canSave ? _save : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _MentorFormDialog extends StatefulWidget {
  const _MentorFormDialog({required this.repo, this.mentor});

  final AdminRepository repo;
  final MentorRow? mentor;

  @override
  State<_MentorFormDialog> createState() => _MentorFormDialogState();
}

class _MentorFormDialogState extends State<_MentorFormDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _department = TextEditingController();
  String _status = 'ACTIVE';
  late final MentorFormViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = MentorFormViewModel(repo: widget.repo, mentorId: widget.mentor?.id);
    final mentor = widget.mentor;
    if (mentor != null) {
      _name.text = mentor.name;
      _email.text = mentor.email;
      _department.text = mentor.department ?? '';
      if (mentor.status != null && mentor.status!.isNotEmpty) {
        _status = mentor.status!;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _department.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final bool ok;
    if (widget.mentor == null) {
      ok = await _vm.create({
        'fullName': _name.text.trim(),
        'email': _email.text.trim(),
        'password': _password.text,
        if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
        if (_department.text.trim().isNotEmpty)
          'department': _department.text.trim(),
      });
    } else {
      ok = await _vm.update(
        {
          'fullName': _name.text.trim(),
          'status': _status,
          if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
          if (_department.text.trim().isNotEmpty)
            'department': _department.text.trim(),
        },
        newPassword: _password.text,
      );
    }
    if (!mounted) return;
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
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
                  Expanded(
                    child: Text(
                      widget.mentor == null ? 'Create mentor' : 'Edit mentor',
                      style: AppTextStyles.section.copyWith(fontSize: 18),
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
              child: Form(
                key: _form,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: 'Full name',
                        ),
                        validator: (value) =>
                            value == null || value.trim().length < 2
                            ? 'Full name is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _email,
                        enabled: widget.mentor == null,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (value) {
                          if (widget.mentor != null) return null;
                          if (value == null ||
                              !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(value.trim())) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phone,
                        decoration: const InputDecoration(labelText: 'Phone'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _department,
                        decoration: const InputDecoration(
                          labelText: 'Department',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: const [
                          DropdownMenuItem(value: 'ACTIVE', child: Text('Active')),
                          DropdownMenuItem(value: 'SUSPENDED', child: Text('Suspended')),
                          DropdownMenuItem(value: 'INACTIVE', child: Text('Inactive')),
                        ],
                        onChanged: saving ? null : (v) => setState(() => _status = v ?? 'ACTIVE'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: widget.mentor == null
                              ? 'Initial password'
                              : 'New password (optional)',
                        ),
                        validator: (value) {
                          if (widget.mentor != null) return null;
                          if (value == null || value.length < 6) {
                            return 'At least 6 characters';
                          }
                          return null;
                        },
                      ),
                      if (_vm.error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _vm.error!,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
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
                        onPressed: saving ? null : () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        label: widget.mentor == null
                            ? 'Save mentor'
                            : 'Save changes',
                        busy: saving,
                        onPressed: saving ? null : _save,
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

class _CourseFormDialog extends StatefulWidget {
  const _CourseFormDialog({required this.repo, this.course});

  final AdminRepository repo;
  final CourseProgress? course;

  @override
  State<_CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends State<_CourseFormDialog> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _code = TextEditingController();
  final _description = TextEditingController();
  final _fees = TextEditingController();
  final _duration = TextEditingController();
  final _color = TextEditingController(text: '#6366f1');
  late final CourseFormViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = CourseFormViewModel(
      repo: widget.repo,
      courseId: widget.course?.courseId,
    );
    final course = widget.course;
    if (course != null) {
      _title.text = course.title;
      _code.text = course.code ?? '';
      _description.text = course.description ?? '';
      _fees.text = course.fees?.toStringAsFixed(0) ?? '';
      _duration.text = course.duration ?? '';
      _color.text = course.color ?? '#6366f1';
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _code.dispose();
    _description.dispose();
    _fees.dispose();
    _duration.dispose();
    _color.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _vm.saving) return;
    final payload = <String, dynamic>{
      'title': _title.text.trim(),
      'code': _code.text.trim(),
      'description': _description.text.trim().isEmpty
          ? null
          : _description.text.trim(),
      'color': _color.text.trim().isEmpty ? '#6366f1' : _color.text.trim(),
      'fees': _fees.text.trim().isEmpty
          ? null
          : double.tryParse(_fees.text.trim()),
      'duration': _duration.text.trim().isEmpty
          ? null
          : _duration.text.trim(),
    };
    final ok = await _vm.save(payload);
    if (!mounted) return;
    if (!ok) {
      AppFeedback.error(context, _vm.error);
      return;
    }
    Navigator.pop(context, true);
    AppFeedback.success(
      context,
      widget.course == null ? 'Course created.' : 'Course updated.',
    );
  }

  Future<void> _delete() async {
    if (widget.course == null || _vm.saving) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete course?'),
        content: const Text(
          'This will remove the course if no batches are attached.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final ok = await _vm.delete();
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
      AppFeedback.success(context, 'Course deleted.');
    } else {
      AppFeedback.error(context, _vm.error);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final saving = _vm.saving;
      return Dialog.fullscreen(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.course == null
                            ? 'Create course'
                            : 'Edit course',
                        style: AppTextStyles.section.copyWith(fontSize: 18),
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
                child: Form(
                  key: _form,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _title,
                          decoration: const InputDecoration(
                            labelText: 'Course title',
                          ),
                          validator: (v) =>
                              v == null || v.trim().isEmpty
                              ? 'Title is required'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _code,
                          decoration: const InputDecoration(
                            labelText: 'Course code',
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Code is required'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _description,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _fees,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Fees (optional)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _duration,
                          decoration: const InputDecoration(
                            labelText: 'Duration (e.g. 6 weeks)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _color,
                          decoration: const InputDecoration(
                            labelText: 'Color (hex)',
                          ),
                        ),
                        if (_vm.error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _vm.error!,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Row(
                  children: [
                    if (widget.course != null)
                      TextButton(
                        onPressed: saving ? null : _delete,
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: AppColors.danger),
                        ),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: saving
                          ? null
                          : () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    PrimaryButton(
                      label: widget.course == null
                          ? 'Create course'
                          : 'Save changes',
                      busy: saving,
                      onPressed: saving ? null : _save,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
