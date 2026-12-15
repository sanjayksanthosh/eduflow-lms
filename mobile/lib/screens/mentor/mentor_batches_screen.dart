import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/mentor_repository.dart';
import '../../viewmodels/mentor_batches_view_model.dart';
import '../shared/batch_detail_screen.dart';
import 'mentor_batch_chat_screen.dart';

/// A dedicated batch destination for mentors. Tapping a batch now opens the
/// batch itself instead of silently landing on the students list.
class MentorBatchesScreen extends StatefulWidget {
  const MentorBatchesScreen({
    super.key,
    required this.repo,
    this.initialBatchId,
  });

  final MentorRepository repo;
  final String? initialBatchId;

  @override
  State<MentorBatchesScreen> createState() => _MentorBatchesScreenState();
}

class _MentorBatchesScreenState extends State<MentorBatchesScreen> {
  late final MentorBatchesViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = MentorBatchesViewModel(widget.repo);
    _vm.load();
    if (widget.initialBatchId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openBatchById(widget.initialBatchId!);
      });
    }
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _openBatch(BatchRow batch) async {
    final changed = await Navigator.of(context).push<bool>(
      AppPageRoute(
        child: BatchDetailScreen(
          batch: batch,
          detail: () async {
            final detail = await _vm.batchDetail(batch.id);
            return detail.copyWith(
              mentorName: detail.mentorName ?? batch.mentorName,
            );
          },
          onOpenChat: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MentorBatchChatScreen(repo: widget.repo, batchId: batch.id, batchName: batch.name))),
        ),
      ),
    );
    if (changed == true && mounted) _vm.reload();
  }

  Future<void> _openBatchById(String id) async {
    if (!mounted) return;
    final matches = _vm.batches.where((batch) => batch.id == id).toList();
    if (matches.isNotEmpty) await _openBatch(matches.first);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Batches')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final vm = _vm;
          if (vm.loading) {
            return const LoadingView(message: 'Loading batches…');
          }
          if (vm.hasError) {
            return ErrorView(vm.error, onRetry: _vm.load);
          }
          final batches = vm.batches;
          if (batches.isEmpty) {
            return const EmptyView(
              'No batches assigned',
              message: 'Ask an admin to assign you to a batch.',
              icon: Icons.groups_outlined,
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _vm.reload(),
            child: ScreenPadding(
              child: ListView.separated(
                itemCount: batches.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final batch = batches[index];
                  return Card(
                    child: ListTile(
                      onTap: () => _openBatch(batch),
                      leading: const Icon(
                        Icons.groups_outlined,
                        color: AppColors.ink2,
                      ),
                      title: Text(
                        batch.name,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${batch.courseTitle} · ${batch.scheduleLabel}\n'
                        '${batch.studentCount} students',
                        maxLines: 2,
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right, size: 18),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
