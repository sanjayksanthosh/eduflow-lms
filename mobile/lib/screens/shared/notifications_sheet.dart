import 'package:flutter/material.dart';

import '../../core/feedback.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/notifications_repository.dart';
import '../../viewmodels/notifications_view_model.dart';
import 'notification_detail_screen.dart';

/// A bottom sheet rather than a full page: notifications are a quick check,
/// not a destination. Available wherever the signed-in user is in the app.
Future<void> showNotificationsSheet(
  BuildContext context, {
  required NotificationsRepository repo,
  required VoidCallback onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      side: BorderSide(color: AppColors.line),
    ),
    builder: (_) => _NotificationsSheet(repo: repo, onChanged: onChanged),
  );
}

class _NotificationsSheet extends StatefulWidget {
  const _NotificationsSheet({required this.repo, required this.onChanged});

  final NotificationsRepository repo;
  final VoidCallback onChanged;

  @override
  State<_NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<_NotificationsSheet> {
  late final NotificationsViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = NotificationsViewModel(widget.repo);
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _markRead(Notice notice) async {
    if (notice.isRead || _vm.markingIds.contains(notice.id)) return;
    await _vm.markRead(notice.id);
    if (!mounted) return;
    if (_vm.hasError) {
      AppFeedback.error(context, _vm.error);
    } else {
      widget.onChanged();
    }
  }

  Future<void> _markAll() async {
    if (_vm.markingAll) return;
    await _vm.markAllRead();
    if (!mounted) return;
    if (_vm.hasError) {
      AppFeedback.error(context, _vm.error);
    } else {
      widget.onChanged();
      AppFeedback.success(context, 'All notifications marked as read.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Notifications', style: AppTextStyles.heading),
                  ),
                  ListenableBuilder(
                    listenable: _vm,
                    builder: (context, _) => TextButton(
                      onPressed: _vm.markingAll ? null : _markAll,
                      child: Text(
                        _vm.markingAll ? 'Marking…' : 'Mark all read',
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close notifications',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListenableBuilder(
                listenable: _vm,
                builder: (context, _) {
                  final vm = _vm;
                  if (vm.loading) {
                    return const InlineLoader(
                      message: 'Checking notifications…',
                    );
                  }
                  if (vm.hasError) {
                    return ErrorView(vm.error, onRetry: _vm.load);
                  }
                  final notices = vm.notices;
                  if (notices.isEmpty) {
                    return const EmptyView(
                      'You are all caught up',
                      message: 'New assignment and class updates appear here.',
                      icon: Icons.notifications_none,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: notices.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final notice = notices[index];
                      final busy = vm.markingIds.contains(notice.id);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          notice.isRead
                              ? Icons.notifications_none
                              : Icons.notifications_active_outlined,
                          color: notice.isRead
                              ? AppColors.muted
                              : AppColors.accent,
                        ),
                        title: Text(
                          notice.title,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: notice.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          '${notice.content}\n${Fmt.relative(notice.createdAt)}',
                          maxLines: 3,
                        ),
                        isThreeLine: true,
                        trailing: busy
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : notice.isRead
                            ? null
                            : const Icon(
                                Icons.circle,
                                size: 8,
                                color: AppColors.accent,
                              ),
                        onTap: busy
                            ? null
                            : () async {
                                if (!notice.isRead) {
                                  await _markRead(notice);
                                }
                                if (!context.mounted) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => NotificationDetailScreen(
                                      notice: notice,
                                    ),
                                  ),
                                );
                              },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
