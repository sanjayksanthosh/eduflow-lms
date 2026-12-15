import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/admin_repository.dart';

class AdminAnnouncementsScreen extends StatefulWidget {
  const AdminAnnouncementsScreen({super.key, required this.repo});
  final AdminRepository repo;
  @override
  State<AdminAnnouncementsScreen> createState() => _AdminAnnouncementsScreenState();
}

class _AdminAnnouncementsScreenState extends State<AdminAnnouncementsScreen> {
  late Future<Paged<AnnouncementRow>> _future;
  List<BatchRow> _batches = const [];
  List<StudentRow> _students = const [];

  @override
  void initState() { super.initState(); _future = widget.repo.announcements(); _loadRefs(); }
  void _reload() => setState(() => _future = widget.repo.announcements());
  Future<void> _loadRefs() async {
    try { final b = await widget.repo.batches(); final s = await widget.repo.allStudents(); if (!mounted) return; setState(() { _batches = b; _students = s.items; }); } catch (_) {}
  }

  Future<void> _openForm({AnnouncementRow? existing}) async {
    final title = TextEditingController(text: existing?.title ?? '');
    final content = TextEditingController(text: existing?.content ?? '');
    String target = existing?.target ?? 'ALL';
    String? batchId = existing?.batchId;
    String? studentId = existing?.studentId;
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setM) => AlertDialog(
      title: Text(existing == null ? 'New announcement' : 'Edit announcement'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: target, items: const [DropdownMenuItem(value:'ALL',child:Text('Everyone')),DropdownMenuItem(value:'BATCH',child:Text('Specific batch')),DropdownMenuItem(value:'STUDENT',child:Text('Specific student'))], onChanged: (v)=>setM(()=>target=v??'ALL'), decoration: const InputDecoration(labelText: 'Audience')),
        if (target == 'BATCH')
          DropdownButtonFormField<String>(value: batchId, items: _batches.map((b)=>DropdownMenuItem(value:b.id, child: Text('${b.name} (${b.code})'))).toList(), onChanged: (v)=>setM(()=>batchId=v), decoration: const InputDecoration(labelText: 'Batch')),
        if (target == 'STUDENT')
          DropdownButtonFormField<String>(value: studentId, items: _students.map((s)=>DropdownMenuItem(value:s.userId.isNotEmpty?s.userId:s.id, child: Text(s.name.isEmpty?s.email:s.name))).toList(), onChanged: (v)=>setM(()=>studentId=v), decoration: const InputDecoration(labelText: 'Student')),
        const SizedBox(height: 8),
        TextField(controller: content, minLines: 4, maxLines: 6, decoration: const InputDecoration(labelText: 'Content')),
      ])),
      actions: [TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: const Text('Cancel')), FilledButton(onPressed: ()=>Navigator.pop(ctx,true), child: const Text('Save'))],
    )));
    if (ok != true) return;
    final payload = {
      'title': title.text.trim(),
      'content': content.text.trim(),
      'target': target,
      if (target == 'BATCH' && batchId != null) 'batchId': batchId,
      if (target == 'STUDENT' && studentId != null) 'studentId': studentId,
    };
    if (existing == null) { await widget.repo.createAnnouncement(payload); }
    else { await widget.repo.updateAnnouncement(existing.id, payload); }
    _reload();
  }

  Future<void> _delete(AnnouncementRow row) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx)=>AlertDialog(title: const Text('Delete announcement?'), content: Text('"${row.title}" will be deleted.'), actions:[TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: const Text('Cancel')), FilledButton(onPressed: ()=>Navigator.pop(ctx,true), child: const Text('Delete'))]));
    if (ok != true) return;
    await widget.repo.deleteAnnouncement(row.id);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Announcements'), actions: [IconButton(onPressed: ()=>_openForm(), icon: const Icon(Icons.add))]),
      floatingActionButton: FloatingActionButton(onPressed: ()=>_openForm(), child: const Icon(Icons.add)),
      body: FutureBuilder<Paged<AnnouncementRow>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingView(message: 'Loading announcements…');
          if (snap.hasError) return ErrorView(snap.error.toString(), onRetry: _reload);
          final items = snap.data?.items ?? const [];
          if (items.isEmpty) return const EmptyView('No announcements yet.', message: 'Publish one to reach students.', icon: Icons.campaign_outlined);
          return RefreshIndicator(onRefresh: () async => _reload(), child: ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, _)=>const SizedBox(height: 10), itemBuilder: (context, i) {
            final a = items[i];
            return SoftCard(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children:[Expanded(child: Text(a.title, style: AppTextStyles.bodyStrong)), StatusChip.status(a.target)]),
              const SizedBox(height: 6),
              Text(a.content, style: AppTextStyles.body),
              const SizedBox(height: 8),
              Row(children:[TextButton(onPressed: ()=>_openForm(existing: a), child: const Text('Edit')), TextButton(onPressed: ()=>_delete(a), child: const Text('Delete'))]),
            ])));
          }));
        },
      ),
    );
  }
}
