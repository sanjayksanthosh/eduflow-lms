import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/student_repository.dart';
import 'student_batch_chat_screen.dart';

class StudentBatchDetailScreen extends StatefulWidget {
  const StudentBatchDetailScreen({super.key, required this.repo});

  final StudentRepository repo;

  @override
  State<StudentBatchDetailScreen> createState() => _StudentBatchDetailScreenState();
}

class _StudentBatchDetailScreenState extends State<StudentBatchDetailScreen> {
  BatchDetail? _detail;
  bool _loading = true;
  String? _error;
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await widget.repo.myBatch();
      final detail = BatchDetail.fromJson(data);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlushBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(
                      child: Text('My batch', style: AppTextStyles.section.copyWith(fontSize: 16)),
                    ),
                    IconButton(
                      tooltip: 'Group chat',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => StudentBatchChatScreen(repo: widget.repo),
                          ),
                        );
                      },
                      icon: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.accent),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? const LoadingView(message: 'Opening batch…')
                    : _error != null && _detail == null
                        ? ErrorView(_error, onRetry: _load)
                        : RefreshIndicator(
                            color: AppColors.accent,
                            backgroundColor: AppColors.surface,
                            onRefresh: _load,
                            child: ScreenPadding(
                              child: ListView(
                                children: [
                                  if (_error != null) ...[
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.negative.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(AppRadius.md),
                                      ),
                                      child: Text(_error!, style: AppTextStyles.body.copyWith(color: AppColors.negative)),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  _buildHeader(),
                                  const SizedBox(height: 14),
                                  _buildInfoCards(),
                                  const SizedBox(height: 14),
                                  _buildStudentsSection(),
                                  const SizedBox(height: 24),
                                ],
                              ),
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final d = _detail!;
    return Container(
      width: double.infinity,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            d.code.isEmpty ? 'BATCH' : d.code.toUpperCase(),
            style: const TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 7),
          Text(d.name, style: AppTextStyles.title.copyWith(color: Colors.white, fontSize: 22, height: 1.2)),
          const SizedBox(height: 4),
          Text(d.courseTitle, style: AppTextStyles.caption.copyWith(color: Colors.white.withOpacity(0.9))),
        ],
      ),
    );
  }

  Widget _buildInfoCards() {
    final d = _detail!;
    return Row(
      children: [
        Expanded(
          child: SoftCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Course', style: AppTextStyles.micro),
                const SizedBox(height: 4),
                Text(d.courseTitle, style: AppTextStyles.section, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SoftCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mentor', style: AppTextStyles.micro),
                const SizedBox(height: 4),
                Text(d.mentorName?.isNotEmpty == true ? d.mentorName! : 'Not assigned', style: AppTextStyles.section, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStudentsSection() {
    final d = _detail!;
    final students = d.students;
    final showCount = _showAll ? students.length : (students.length > 6 ? 6 : students.length);
    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Students (${students.length})', style: AppTextStyles.section),
              const Spacer(),
              if (students.length > 6)
                TextButton(
                  onPressed: () => setState(() => _showAll = !_showAll),
                  child: Text(_showAll ? 'Show less' : 'Show all'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (students.isEmpty)
            const Text('No students in this batch yet.', style: AppTextStyles.caption)
          else
            ...List.generate(showCount, (i) {
              final s = students[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.accent.withOpacity(0.15),
                      child: Text(
                        s.name.isNotEmpty ? s.name[0].toUpperCase() : '?',
                        style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(s.name, style: AppTextStyles.body)),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
