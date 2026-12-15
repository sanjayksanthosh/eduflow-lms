import 'package:flutter/material.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/admin_repository.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key, required this.repo});
  final AdminRepository repo;
  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  List<BatchRow> _batches = const [];
  String _batchId = 'all';
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _attendance;
  List<Map<String, dynamic>> _performance = const [];
  List<Map<String, dynamic>> _assignments = const [];
  List<Map<String, dynamic>> _batchRows = const [];
  List<Map<String, dynamic>> _mentorRows = const [];

  @override
  void initState() { super.initState(); _tabs = TabController(length: 5, vsync: this); _load(); }
  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final batches = _batches.isEmpty ? await widget.repo.batches() : _batches;
      final results = await Future.wait([
        widget.repo.attendanceReport(batchId: _batchId),
        widget.repo.performanceReport(batchId: _batchId),
        widget.repo.assignmentReport(batchId: _batchId),
        widget.repo.batchReport(),
        widget.repo.mentorReport(),
      ]);
      if (!mounted) return;
      setState(() {
        _batches = batches;
        _attendance = results[0] as Map<String, dynamic>;
        _performance = results[1] as List<Map<String, dynamic>>;
        _assignments = results[2] as List<Map<String, dynamic>>;
        _batchRows = results[3] as List<Map<String, dynamic>>;
        _mentorRows = results[4] as List<Map<String, dynamic>>;
        _loading = false;
      });
    } catch (e) { if (!mounted) return; setState(() { _error = e.toString(); _loading = false; }); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports'), bottom: TabBar(controller: _tabs, isScrollable: true, tabs: const [Tab(text:'Attendance'),Tab(text:'Performance'),Tab(text:'Assignments'),Tab(text:'Batches'),Tab(text:'Mentors')])),
      body: _loading ? const LoadingView(message: 'Loading reports…') : _error != null ? ErrorView(_error, onRetry: _load) : Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16,12,16,0), child: DropdownButtonFormField<String>(value: _batchId, items: [const DropdownMenuItem(value:'all', child: Text('All batches')), ..._batches.map((b)=>DropdownMenuItem(value:b.id, child: Text('${b.name} (${b.code})')))], onChanged: (v){ setState(()=>_batchId=v??'all'); _load(); }, decoration: const InputDecoration(labelText:'Batch filter (attendance/performance/assignments)'))),
        Expanded(child: TabBarView(controller: _tabs, children: [
          _attendanceTab(),
          _simpleTable(_performance, ['student','batch','averageMarks','attendancePercent','assignmentsSubmitted']),
          _simpleTable(_assignments, ['title','batch','submissions','graded','averageMarks','dueDate']),
          _simpleTable(_batchRows, ['name','code','course','mentor','students','attendancePercent','averageMarks']),
          _simpleTable(_mentorRows, ['name','department','batches','students','assignmentsCreated','submissionsGraded']),
        ])),
      ]),
    );
  }

  Widget _attendanceTab() {
    final summary = asMap(_attendance?['summary']);
    final rows = asMaps(_attendance?['rows']);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final k in ['PRESENT','ABSENT','LATE','LEAVE'])
          Chip(label: Text('$k: ${summary[k] ?? 0}')),
        Chip(label: Text('Total: ${_attendance?['total'] ?? 0}')),
      ]),
      const SizedBox(height: 12),
      if (rows.isEmpty) const EmptyView('No attendance records for this filter.'),
      for (final r in rows.take(100)) Card(child: ListTile(title: Text(asString(r['student'])), subtitle: Text('${asString(r['batch'])} · ${asString(r['status'])} · ${r['date'] != null ? Fmt.date(r['date'].toString()) : ''}'))),
    ]);
  }

  Widget _simpleTable(List<Map<String, dynamic>> rows, List<String> keys) {
    if (rows.isEmpty) return const EmptyView('No data available.');
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final r in rows.take(100)) Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final k in keys) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('$k: ${_fmtVal(r[k])}', style: k == keys.first ? AppTextStyles.bodyStrong : AppTextStyles.body)),
      ]))),
    ]);
  }

  String _fmtVal(dynamic v) {
    if (v == null) return '-';
    if (v is num) return v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);
    final s = v.toString();
    final d = DateTime.tryParse(s);
    if (d != null && s.contains('T')) return Fmt.date(s);
    return s.isEmpty ? '-' : s;
  }
}
