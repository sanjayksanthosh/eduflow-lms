import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../repos/admin_repository.dart';

class AdminSlotApprovalsScreen extends StatefulWidget {
  const AdminSlotApprovalsScreen({super.key, required this.repo});
  final AdminRepository repo;
  @override
  State<AdminSlotApprovalsScreen> createState() => _AdminSlotApprovalsScreenState();
}

class _AdminSlotApprovalsScreenState extends State<AdminSlotApprovalsScreen> {
  late Future<List<Map<String, dynamic>>> _future;
  @override
  void initState() { super.initState(); _future = widget.repo.slotApprovals(); }
  void _reload() => setState(() => _future = widget.repo.slotApprovals());

  String _name(Map? u) => ('${u?['firstName'] ?? ''} ${u?['lastName'] ?? ''}').trim();
  String _fmt(dynamic v) { final d = DateTime.tryParse((v ?? '').toString()); return d == null ? '' : DateFormat('MMM d, yyyy h:mm a').format(d); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Slot approvals')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingView(message: 'Loading approvals...');
          if (snap.hasError) return ErrorView(snap.error.toString(), onRetry: _reload);
          final items = snap.data ?? const [];
          if (items.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('No slot assignments pending approval.')));
          return RefreshIndicator(onRefresh: () async => _reload(), child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final b = items[i];
              final slot = (b['slot'] as Map?)?.cast<String, dynamic>() ?? const {};
              final student = (b['student'] as Map?)?.cast<String, dynamic>() ?? const {};
              final mentor = (slot['mentor'] as Map?)?.cast<String, dynamic>() ?? const {};
              return SoftCard(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text((slot['title'] ?? 'Slot').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text('${(slot['type'] ?? '').toString().replaceAll('_',' ')} • ${(slot['mode'] ?? '').toString()}'),
                Text('When: ${_fmt(slot['startsAt'])}'),
                Text('Student: ${_name(student)} (${student['email'] ?? ''})'),
                Text('Mentor: ${_name(mentor)}'),
                if ((slot['meetingLink'] ?? '').toString().isNotEmpty) Text('Link: ${slot['meetingLink']}'),
                if ((slot['location'] ?? '').toString().isNotEmpty) Text('Location: ${slot['location']}'),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: OutlinedButton(onPressed: () async {
                    await widget.repo.rejectSlotAssignment((b['id'] ?? '').toString());
                    if (!mounted) return; _reload();
                  }, child: const Text('Reject'))),
                  const SizedBox(width: 10),
                  Expanded(child: FilledButton(onPressed: () async {
                    await widget.repo.approveSlotAssignment((b['id'] ?? '').toString());
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Approved. Student can now confirm.')));
                    _reload();
                  }, child: const Text('Approve'))),
                ])
              ])));
            },
          ));
        },
      ),
    );
  }
}
