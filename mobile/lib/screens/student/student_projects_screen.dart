import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/student_repository.dart';

class StudentProjectsScreen extends StatefulWidget {
  const StudentProjectsScreen({super.key, required this.repo});
  final StudentRepository repo;
  @override
  State<StudentProjectsScreen> createState() => _StudentProjectsScreenState();
}

class _StudentProjectsScreenState extends State<StudentProjectsScreen> {
  late Future<List<MentorSlotItem>> _slots;
  late Future<List<SlotBookingItem>> _bookings;
  late Future<List<ProjectSubmissionItem>> _projects;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _slots = widget.repo.openSlots();
    _bookings = widget.repo.mySlotBookings();
    _projects = widget.repo.myProjects();
    setState(() {});
  }

  Future<void> _submitProject() async {
    final title = TextEditingController();
    final desc = TextEditingController();
    final link = TextEditingController();
    String? filePath;
    String? fileName;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: StatefulBuilder(builder: (ctx, setM) => SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Submit project', style: Theme.of(ctx).textTheme.titleLarge),
          TextField(controller: title, decoration: const InputDecoration(labelText: 'Project title')),
          TextField(controller: desc, decoration: const InputDecoration(labelText: 'Description (optional)')),
          TextField(controller: link, decoration: const InputDecoration(labelText: 'Project link (GitHub/Drive/URL/any)')),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: () async {
            final res = await FilePicker.platform.pickFiles();
            if (res == null || res.files.isEmpty) return;
            final f = res.files.single;
            setM(() { filePath = f.path; fileName = f.name; });
          }, icon: const Icon(Icons.attach_file), label: Text(fileName ?? 'Pick file/image/zip (optional)')),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit'))),
        ]))),
      ),
    );
    if (ok != true || title.text.trim().isEmpty) return;
    try {
      await widget.repo.submitProject(title: title.text.trim(), description: desc.text.trim(), projectUrl: link.text.trim(), filePath: filePath);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Project submitted')));
      _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'PENDING_ADMIN_APPROVAL': return 'Waiting for admin approval';
      case 'PENDING_STUDENT_CONFIRMATION': return 'Approved - please confirm';
      case 'BOOKED': return 'Confirmed';
      case 'CANCELLED': return 'Cancelled';
      case 'COMPLETED': return 'Completed';
      default: return s.replaceAll('_', ' ');
    }
  }

  void _showBookingDetails(SlotBookingItem b) {
    final s = b.slot;
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s?.title ?? 'Slot details', style: Theme.of(ctx).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('Status: ${_statusLabel(b.status)}'),
        if (s != null) ...[
          Text('Type: ${s.type.replaceAll('_', ' ')}'),
          Text('Mode: ${s.mode}'),
          Text('Time: ${s.startsAt != null ? DateFormat('MMM d, yyyy h:mm a').format(s.startsAt!) : '-'}${s.endsAt != null ? ' - ${DateFormat('h:mm a').format(s.endsAt!)}' : ''}'),
          Text('Mentor: ${s.mentorName.isEmpty ? 'Mentor' : s.mentorName}'),
          if ((s.meetingLink ?? '').isNotEmpty) Text('Meeting link: ${s.meetingLink}'),
          if ((s.location ?? '').isNotEmpty) Text('Location: ${s.location}'),
          if ((s.description ?? '').isNotEmpty) Text('Details: ${s.description}'),
        ],
        const SizedBox(height: 12),
        if (b.status == 'PENDING_STUDENT_CONFIRMATION')
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () async {
            Navigator.pop(ctx);
            await widget.repo.confirmSlotBooking(b.id);
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Slot confirmed')));
            _reload();
          }, child: const Text('Accept / Confirm slot'))),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: OutlinedButton(onPressed: ()=>Navigator.pop(ctx), child: const Text('Close'))),
      ]),
    ));
  }

  Widget _slotsTab() => FutureBuilder<List<MentorSlotItem>>(
    future: _slots,
    builder: (context, snap) {
      if (snap.connectionState == ConnectionState.waiting) return const LoadingView(message: 'Loading slots...');
      if (snap.hasError) return ErrorView(snap.error.toString(), onRetry: _reload);
      final slots = snap.data ?? const [];
      return ListView(padding: const EdgeInsets.all(16), children: [
        const SoftCard(child: Padding(padding: EdgeInsets.all(12), child: Text('Mentors assign slots to specific students. After admin approval, your slot appears in "My Bookings" for you to confirm. You will only see slots assigned to you.'))),
        const SizedBox(height: 10),
        if (slots.isEmpty) const SoftCard(child: Padding(padding: EdgeInsets.all(16), child: Text('No slot information right now.'))),
        for (final s in slots) Padding(padding: const EdgeInsets.only(bottom: 10), child: SoftCard(child: ListTile(
          title: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${s.type.replaceAll('_', ' ')} • ${s.mode}\n${s.startsAt != null ? DateFormat('MMM d, h:mm a').format(s.startsAt!) : ''} - ${s.endsAt != null ? DateFormat('h:mm a').format(s.endsAt!) : ''}\nMentor: ${s.mentorName.isEmpty ? "Mentor" : s.mentorName}\nAssigned by mentor • admin approval required'),
          isThreeLine: true,
        ))),
      ]);
    },
  );

  Widget _bookingsTab() => FutureBuilder<List<SlotBookingItem>>(
    future: _bookings,
    builder: (context, snap) {
      if (snap.connectionState == ConnectionState.waiting) return const LoadingView(message: 'Loading bookings...');
      if (snap.hasError) return ErrorView(snap.error.toString(), onRetry: _reload);
      final bookings = snap.data ?? const [];
      return ListView(padding: const EdgeInsets.all(16), children: [
        if (bookings.isEmpty) const SoftCard(child: Padding(padding: EdgeInsets.all(16), child: Text('No slots assigned to you yet. After mentor assigns and admin approves, your slot will appear here.'))),
        for (final b in bookings) Padding(padding: const EdgeInsets.only(bottom: 10), child: SoftCard(child: ListTile(
          onTap: () => _showBookingDetails(b),
          title: Text(b.slot?.title ?? 'Slot', style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${_statusLabel(b.status)}\n${b.slot?.startsAt != null ? DateFormat('MMM d, h:mm a').format(b.slot!.startsAt!) : ''} • ${b.slot?.mode ?? ''}\n${(b.slot?.meetingLink ?? '').isNotEmpty ? b.slot!.meetingLink! : ((b.slot?.location ?? '').isNotEmpty ? b.slot!.location! : (b.slot?.mentorName ?? ''))}\nTap to view details'),
          isThreeLine: true,
          trailing: b.status == 'PENDING_STUDENT_CONFIRMATION'
              ? TextButton(onPressed: () async { await widget.repo.confirmSlotBooking(b.id); _reload(); }, child: const Text('Accept'))
              : b.status == 'BOOKED'
                  ? TextButton(onPressed: () async { await widget.repo.cancelSlotBooking(b.id); _reload(); }, child: const Text('Cancel'))
                  : const Icon(Icons.chevron_right),
        ))),
      ]);
    },
  );

  Widget _projectsTab() => FutureBuilder<List<ProjectSubmissionItem>>(
    future: _projects,
    builder: (context, snap) {
      if (snap.connectionState == ConnectionState.waiting) return const LoadingView(message: 'Loading projects...');
      if (snap.hasError) return ErrorView(snap.error.toString(), onRetry: _reload);
      final items = snap.data ?? const [];
      return ListView(padding: const EdgeInsets.all(16), children: [
        if (items.isEmpty) const SoftCard(child: Padding(padding: EdgeInsets.all(16), child: Text('No project submissions yet. Use Submit to upload a file or share a link.'))),
        for (final p in items) Padding(padding: const EdgeInsets.only(bottom: 10), child: SoftCard(child: ListTile(
          title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${p.status}${(p.projectUrl ?? '').isNotEmpty ? "\n${p.projectUrl}" : ''}${(p.fileName ?? '').isNotEmpty ? "\nFile: ${p.fileName}" : ''}${(p.feedback ?? '').isNotEmpty ? "\nFeedback: ${p.feedback}" : ''}'),
          isThreeLine: true,
        ))),
      ]);
    },
  );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: Row(children: [
          Expanded(child: Text('Projects & Interviews', style: AppTextStyles.section.copyWith(fontSize: 18))),
          FilledButton.icon(
            onPressed: _submitProject,
            icon: const Icon(Icons.upload_file),
            label: const Text('Submit'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 14)),
          ),
        ])),
        const TabBar(tabs: [Tab(text: 'Slots'), Tab(text: 'My Bookings'), Tab(text: 'My Projects')]),
        Expanded(child: TabBarView(children: [_slotsTab(), _bookingsTab(), _projectsTab()])),
      ]),
    );
  }
}
