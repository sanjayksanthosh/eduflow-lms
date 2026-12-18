import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/mentor_repository.dart';

class MentorSlotsScreen extends StatefulWidget {
  const MentorSlotsScreen({super.key, required this.repo});
  final MentorRepository repo;
  @override
  State<MentorSlotsScreen> createState() => _MentorSlotsScreenState();
}

class _MentorSlotsScreenState extends State<MentorSlotsScreen> {
  late Future<List<MentorSlotItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repo.slots();
  }

  void _reload() => setState(() => _future = widget.repo.slots());

  String _fmt(DateTime? d) => d == null ? '' : DateFormat('MMM d, h:mm a').format(d);
  String _studentLabel(Map<String, dynamic> st) {
    final u = (st['user'] as Map?) ?? const {};
    final name = ('${u['firstName'] ?? ''} ${u['lastName'] ?? ''}').trim();
    final adm = (st['admissionNumber'] ?? '').toString();
    return name.isEmpty ? adm : (adm.isEmpty ? name : '$name ($adm)');
  }

  Future<void> _create() async {
    final type = ValueNotifier<String>('PROJECT_DISCUSSION');
    final mode = ValueNotifier<String>('ONLINE');
    final title = TextEditingController();
    final desc = TextEditingController();
    final link = TextEditingController();
    final location = TextEditingController();
    final capacity = TextEditingController(text: '1');
    DateTime start = DateTime.now().add(const Duration(hours: 1));
    DateTime end = DateTime.now().add(const Duration(hours: 2));
    List<Map<String, dynamic>> students = const [];
    String? selectedStudentId;
    try { students = await widget.repo.slotStudents(); } catch (_) {}

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: StatefulBuilder(builder: (ctx, setM) => SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Create slot', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: type.value, items: const [
            DropdownMenuItem(value: 'PROJECT_DISCUSSION', child: Text('Project Discussion')),
            DropdownMenuItem(value: 'MOCK_INTERVIEW', child: Text('Mock Interview')),
          ], onChanged: (v) => setM(() => type.value = v ?? type.value), decoration: const InputDecoration(labelText: 'Type')),
          TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
          TextField(controller: desc, decoration: const InputDecoration(labelText: 'Description (optional)')),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () async {
              final d = await showDatePicker(context: ctx, firstDate: DateTime.now(), lastDate: DateTime(2030), initialDate: start);
              if (d == null || !ctx.mounted) return;
              final t = await showTimePicker(context: ctx, initialTime: TimeOfDay.fromDateTime(start));
              if (t == null) return;
              setM(() => start = DateTime(d.year, d.month, d.day, t.hour, t.minute));
            }, child: Text('Start: ${DateFormat('MM/dd HH:mm').format(start)}'))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton(onPressed: () async {
              final d = await showDatePicker(context: ctx, firstDate: DateTime.now(), lastDate: DateTime(2030), initialDate: end);
              if (d == null || !ctx.mounted) return;
              final t = await showTimePicker(context: ctx, initialTime: TimeOfDay.fromDateTime(end));
              if (t == null) return;
              setM(() => end = DateTime(d.year, d.month, d.day, t.hour, t.minute));
            }, child: Text('End: ${DateFormat('MM/dd HH:mm').format(end)}'))),
          ]),
          DropdownButtonFormField<String>(value: mode.value, items: const [DropdownMenuItem(value: 'ONLINE', child: Text('Online')), DropdownMenuItem(value: 'OFFLINE', child: Text('Offline'))], onChanged: (v)=> setM(()=> mode.value = v ?? mode.value), decoration: const InputDecoration(labelText: 'Mode')),
          TextField(controller: link, decoration: const InputDecoration(labelText: 'Meeting link (online)')),
          TextField(controller: location, decoration: const InputDecoration(labelText: 'Location (offline)')),
          TextField(controller: capacity, decoration: const InputDecoration(labelText: 'Capacity'), keyboardType: TextInputType.number),
          DropdownButtonFormField<String?>(
            value: selectedStudentId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Assign to student (recommended)'),
            items: [
              const DropdownMenuItem<String?>(value: null, child: Text('No student selected')),
              for (final st in students)
                DropdownMenuItem<String?>(value: (st['userId'] ?? st['id']).toString(), child: Text(_studentLabel(st), overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) => setM(() => selectedStudentId = v),
          ),
          const SizedBox(height: 6),
          const Text('Admin approval is required. After approval, the student will be notified and can confirm the slot.', style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create & notify'))),
        ]))),
      ),
    );
    if (ok != true) return;
    if (title.text.trim().isEmpty) return;
    try {
      await widget.repo.createSlot({
        'type': type.value,
        'title': title.text.trim(),
        'description': desc.text.trim(),
        'startsAt': start.toIso8601String(),
        'endsAt': end.toIso8601String(),
        'mode': mode.value,
        'meetingLink': link.text.trim(),
        'location': location.text.trim(),
        'capacity': int.tryParse(capacity.text) ?? 1,
        if (selectedStudentId != null) 'studentId': selectedStudentId,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(selectedStudentId != null ? 'Slot created; sent for admin approval' : 'Slot created')));
      _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _assign(MentorSlotItem slot) async {
    List<Map<String, dynamic>> students = const [];
    try { students = await widget.repo.slotStudents(); } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      return;
    }
    String? selectedStudentId;
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: const Text('Assign student'),
      content: DropdownButtonFormField<String?>(
        value: selectedStudentId,
        isExpanded: true,
        items: [
          const DropdownMenuItem<String?>(value: null, child: Text('Select student')),
          for (final st in students)
            DropdownMenuItem<String?>(value: (st['userId'] ?? st['id']).toString(), child: Text(_studentLabel(st), overflow: TextOverflow.ellipsis)),
        ],
        onChanged: (v) => setD(() => selectedStudentId = v),
        decoration: const InputDecoration(labelText: 'Student'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Assign')),
      ],
    )));
    if (ok != true || selectedStudentId == null) return;
    try {
      await widget.repo.assignSlot(slot.id, selectedStudentId!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Student assigned; awaiting admin approval')));
      _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<MentorSlotItem>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const LoadingView(message: 'Loading slots...');
        }
        if (snap.hasError) {
          return ErrorView(snap.error.toString(), onRetry: _reload);
        }
        final slots = snap.data ?? const [];
        return RefreshIndicator(
          color: AppColors.accent,
          backgroundColor: AppColors.surface,
          onRefresh: () async => _reload(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            children: [
              Row(children: [
                Expanded(child: Text('Interview / Project Slots', style: AppTextStyles.section.copyWith(fontSize: 18))),
                FilledButton(
                  onPressed: _create,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 14)),
                  child: const Text('Create'),
                ),
              ]),
              const SizedBox(height: 12),
              if (slots.isEmpty)
                const SoftCard(child: Padding(padding: EdgeInsets.all(16), child: Text('No slots yet. Create one and assign a student for project discussion or mock interview.'))),
              for (final s in slots) ...[
                SoftCard(child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w600))),
                      IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { await widget.repo.deleteSlot(s.id); _reload(); }),
                    ]),
                    Text('${s.type.replaceAll('_', ' ')} • ${s.mode} • ${s.status}'),
                    Text('${_fmt(s.startsAt)} - ${s.endsAt != null ? DateFormat('h:mm a').format(s.endsAt!) : ''}'),
                    if ((s.meetingLink ?? '').isNotEmpty) Text('Link: ${s.meetingLink}'),
                    if ((s.location ?? '').isNotEmpty) Text('Location: ${s.location}'),
                    Text('Requests/Booked: ${s.bookedCount}/${s.capacity}'),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      OutlinedButton.icon(onPressed: () => _assign(s), icon: const Icon(Icons.person_add_alt_1), label: const Text('Assign student')),
                    ]),
                    if (s.bookedCount > 0) ...[
                      const SizedBox(height: 6),
                      const Text('Assigned students will appear after refresh if included by API.', style: TextStyle(fontSize: 12, color: Colors.black54)),
                    ],
                  ]),
                )),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }
}
