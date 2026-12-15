import 'package:flutter/material.dart';
import '../../core/format.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/admin_repository.dart';

class AdminActivityLogsScreen extends StatefulWidget {
  const AdminActivityLogsScreen({super.key, required this.repo});
  final AdminRepository repo;
  @override
  State<AdminActivityLogsScreen> createState() => _AdminActivityLogsScreenState();
}

class _AdminActivityLogsScreenState extends State<AdminActivityLogsScreen> {
  late Future<Paged<ActivityLogRow>> _future;
  @override
  void initState() { super.initState(); _future = widget.repo.activityLogs(); }
  void _reload() => setState(() => _future = widget.repo.activityLogs());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activity Logs')),
      body: FutureBuilder<Paged<ActivityLogRow>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingView(message: 'Loading activity…');
          if (snap.hasError) return ErrorView(snap.error.toString(), onRetry: _reload);
          final items = snap.data?.items ?? const [];
          if (items.isEmpty) return const EmptyView('No activity yet.', icon: Icons.history_rounded);
          return RefreshIndicator(onRefresh: () async => _reload(), child: ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, _)=>const SizedBox(height: 10), itemBuilder: (context, i) {
            final l = items[i];
            return SoftCard(child: ListTile(
              title: Text(l.description),
              subtitle: Text('${l.type}${l.userName != null ? ' · ${l.userName}' : ''}${l.userEmail != null ? ' (${l.userEmail})' : ''}${l.createdAt != null ? '\n${Fmt.date(l.createdAt!)}' : ''}'),
              isThreeLine: true,
            ));
          }));
        },
      ),
    );
  }
}
