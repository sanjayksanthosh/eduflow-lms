import 'package:flutter/material.dart';

import '../../core/feedback.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../repos/admin_repository.dart';
import '../../viewmodels/admin_course_content_view_model.dart';

class AdminCourseContentScreen extends StatefulWidget {
  const AdminCourseContentScreen({
    super.key,
    required this.repo,
    required this.courseId,
    required this.courseTitle,
  });

  final AdminRepository repo;
  final String courseId;
  final String courseTitle;

  @override
  State<AdminCourseContentScreen> createState() =>
      _AdminCourseContentScreenState();
}

class _AdminCourseContentScreenState extends State<AdminCourseContentScreen> {
  late final AdminCourseContentViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = AdminCourseContentViewModel(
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

  Future<void> _addModule() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add module'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    final title = titleCtrl.text.trim();
    if (title.isEmpty) {
      if (mounted) AppFeedback.error(context, 'Title is required');
      return;
    }
    final saved = await _vm.addModule(
      title,
      descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
    );
    if (!mounted) return;
    if (saved) {
      AppFeedback.success(context, 'Module added.');
    } else {
      AppFeedback.error(context, _vm.error);
    }
  }

  Future<void> _editModule(
    String moduleId,
    String currentTitle,
    String? currentDesc,
  ) async {
    final titleCtrl = TextEditingController(text: currentTitle);
    final descCtrl = TextEditingController(text: currentDesc ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit module'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    final saved = await _vm.updateModule(
      moduleId,
      titleCtrl.text.trim(),
      descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
    );
    if (!mounted) return;
    if (saved) {
      AppFeedback.success(context, 'Module updated.');
    } else {
      AppFeedback.error(context, _vm.error);
    }
  }

  Future<void> _deleteModule(String moduleId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete module?'),
        content: const Text('This will delete all lessons in this module.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirm != true) return;
    final deleted = await _vm.deleteModule(moduleId);
    if (!mounted) return;
    if (deleted) {
      AppFeedback.success(context, 'Module deleted.');
    } else {
      AppFeedback.error(context, _vm.error);
    }
  }

  Future<void> _addLesson(String moduleId) async {
    final titleCtrl = TextEditingController();
    final durationCtrl = TextEditingController(text: '0');
    final videoCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add lesson'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: durationCtrl,
                decoration: const InputDecoration(labelText: 'Duration (min)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: videoCtrl,
                decoration: const InputDecoration(
                  labelText: 'Video URL (optional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    final title = titleCtrl.text.trim();
    if (title.isEmpty) {
      if (mounted) AppFeedback.error(context, 'Title is required');
      return;
    }
    final saved = await _vm.addLesson(
      moduleId,
      title: title,
      duration: int.tryParse(durationCtrl.text.trim()) ?? 0,
      videoUrl: videoCtrl.text.trim().isEmpty
          ? null
          : videoCtrl.text.trim(),
    );
    if (!mounted) return;
    if (saved) {
      AppFeedback.success(context, 'Lesson added.');
    } else {
      AppFeedback.error(context, _vm.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.courseTitle)),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final vm = _vm;
          if (vm.loading) {
            return const LoadingView(message: 'Loading course...');
          }
          if (vm.hasError) {
            return ErrorView(vm.error, onRetry: _vm.load);
          }
          final modules = vm.modules;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  const Text(
                    'Modules',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _addModule,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add module'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (modules.isEmpty)
                const EmptyView(
                  'No modules yet',
                  message: 'Add a module to organize lessons.',
                ),
              for (final m in modules) ...[
                _ModuleCard(
                  module: m,
                  onEdit: () => _editModule(
                    m['id'] as String,
                    m['title'] as String? ?? 'Module',
                    m['description'] as String?,
                  ),
                  onDelete: () => _deleteModule(m['id'] as String),
                  onAddLesson: () => _addLesson(m['id'] as String),
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.onEdit,
    required this.onDelete,
    required this.onAddLesson,
  });

  final Map<String, dynamic> module;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAddLesson;

  @override
  Widget build(BuildContext context) {
    final lessons = (module['lessons'] as List?) ?? [];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(module['title'] as String? ?? 'Module', style: const TextStyle(fontWeight: FontWeight.bold))),
                IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: onEdit),
                IconButton(icon: const Icon(Icons.delete_outline, size: 20), onPressed: onDelete),
              ],
            ),
            if ((module['description'] as String?)?.isNotEmpty == true)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(module['description'] as String, style: AppTextStyles.caption),
              ),
            const Divider(),
            Row(
              children: [
                const Text('Lessons', style: TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                TextButton.icon(onPressed: onAddLesson, icon: const Icon(Icons.add, size: 18), label: const Text('Add lesson')),
              ],
            ),
            if (lessons.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No lessons yet.', style: TextStyle(color: AppColors.muted)),
              )
            else
              for (final l in lessons)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l['title'] as String? ?? 'Lesson'),
                  subtitle: Text('${l['duration'] ?? 0} min'),
                ),
          ],
        ),
      ),
    );
  }
}
