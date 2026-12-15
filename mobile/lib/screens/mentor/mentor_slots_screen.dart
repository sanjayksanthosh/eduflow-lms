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
          TextField(controller: link, decoration: const InputDecoration(labelText: 'Meeting link (optional)')),
          TextField(controller: location, decoration: const InputDecoration(labelText: 'Location (optional)')),
          TextField(controller: capacity, decoration: const InputDecoration(labelText: 'Capacity'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create'))),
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
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Slot created')));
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
          return const LoadingView(message: 'Loading slots…');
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
                FilledButton(onPressed: _create, child: const Text('Create')),
              ]),
              const SizedBox(height: 12),
              if (slots.isEmpty)
                const SoftCard(child: Padding(padding: EdgeInsets.all(16), child: Text('No slots yet. Create one for project discussion or mock interview.'))),
              for (final s in slots) ...[
                SoftCard(child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  title: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${s.type.replaceAll('_', ' ')} · ${s.mode}\n${s.startsAt != null ? DateFormat('MMM d, h:mm a').format(s.startsAt!) : ''} - ${s.endsAt != null ? DateFormat('h:mm a').format(s.endsAt!) : ''}\nBooked: ${s.bookedCount}/${s.capacity}  Status: ${s.status}${(s.meetingLink ?? '').isNotEmpty ? "\nLink: ${s.meetingLink}" : ''}'),
                  isThreeLine: true,
                  trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { await widget.repo.deleteSlot(s.id); _reload(); }),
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
