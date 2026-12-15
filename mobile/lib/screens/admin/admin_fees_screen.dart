import 'package:flutter/material.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../repos/admin_repository.dart';

class AdminFeesScreen extends StatefulWidget {
  const AdminFeesScreen({super.key, required this.repo});
  final AdminRepository repo;
  @override
  State<AdminFeesScreen> createState() => _AdminFeesScreenState();
}

class _AdminFeesScreenState extends State<AdminFeesScreen> {
  FeeOverviewData? _overview;
  List<FeeRow> _rows = const [];
  bool _loading = true;
  String? _error;
  String _status = 'ALL';
  final _search = TextEditingController();

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _search.dispose(); super.dispose(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait([
        widget.repo.feeOverview(),
        widget.repo.fees(search: _search.text.trim(), status: _status),
      ]);
      if (!mounted) return;
      setState(() { _overview = results[0] as FeeOverviewData; _rows = (results[1] as Paged<FeeRow>).items; _loading = false; });
    } catch (e) { if (!mounted) return; setState(() { _error = e.toString(); _loading = false; }); }
  }

  Future<void> _setFee(FeeRow row) async {
    final ctrl = TextEditingController(text: row.summary.totalFee.toStringAsFixed(0));
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Set total fee'),
      content: TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total fee')),
      actions: [TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: const Text('Cancel')), FilledButton(onPressed: ()=>Navigator.pop(ctx,true), child: const Text('Save'))],
    ));
    if (ok != true) return;
    await widget.repo.setStudentFee(row.summary.studentId, double.tryParse(ctrl.text) ?? 0);
    _load();
  }

  Future<void> _recordPayment(FeeRow row) async {
    final amount = TextEditingController();
    final ref = TextEditingController();
    final note = TextEditingController();
    String method = 'CASH';
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setM) => AlertDialog(
      title: Text('Record payment · ${row.name}'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Remaining: ${Fmt.money(row.summary.remaining)}', style: AppTextStyles.caption),
        TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount')),
        DropdownButtonFormField<String>(value: method, items: ['CASH','UPI','CARD','BANK_TRANSFER','CHEQUE','OTHER'].map((m)=>DropdownMenuItem(value:m,child:Text(m))).toList(), onChanged:(v)=>setM(()=>method=v??method), decoration: const InputDecoration(labelText: 'Method')),
        TextField(controller: ref, decoration: const InputDecoration(labelText: 'Reference (optional)')),
        TextField(controller: note, decoration: const InputDecoration(labelText: 'Note (optional)')),
      ])),
      actions: [TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: const Text('Cancel')), FilledButton(onPressed: ()=>Navigator.pop(ctx,true), child: const Text('Record'))],
    )));
    if (ok != true) return;
    final v = double.tryParse(amount.text) ?? 0;
    if (v <= 0) return;
    await widget.repo.recordStudentPayment(row.summary.studentId, amount: v, method: method, reference: ref.text.trim().isEmpty?null:ref.text.trim(), note: note.text.trim().isEmpty?null:note.text.trim());
    _load();
  }

  Future<void> _history(FeeRow row) async {
    final items = await widget.repo.feeHistory(row.summary.studentId);
    if (!mounted) return;
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      Text('Payment history · ${row.name}', style: AppTextStyles.section.copyWith(fontSize: 16)),
      const SizedBox(height: 8),
      if (items.isEmpty) const Text('No payments yet.'),
      for (final p in items) ListTile(title: Text(Fmt.money(p.amount)), subtitle: Text('${p.method} · ${p.paidAt != null ? Fmt.date(p.paidAt!.toIso8601String()) : ''}${(p.reference ?? '').isNotEmpty ? ' · ${p.reference}' : ''}')),
    ])));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fees')),
      body: _loading ? const LoadingView(message: 'Loading fees…') : _error != null ? ErrorView(_error, onRetry: _load) : RefreshIndicator(
        onRefresh: _load,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          if (_overview != null) Wrap(spacing: 10, runSpacing: 10, children: [
            _mini('Collected', Fmt.money(_overview!.totalCollected), AppColors.positive),
            _mini('Outstanding', Fmt.money(_overview!.totalOutstanding), AppColors.caution),
            _mini('Paid students', '${_overview!.paidStudents}', AppColors.chartBlue),
            _mini('Unpaid', '${_overview!.unpaidStudents}', AppColors.negative),
          ]),
          const SizedBox(height: 14),
          TextField(controller: _search, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search student/admission no.'), onSubmitted: (_) => _load()),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(value: _status, items: const [DropdownMenuItem(value:'ALL',child:Text('All statuses')),DropdownMenuItem(value:'PAID',child:Text('Paid')),DropdownMenuItem(value:'PARTIAL',child:Text('Partial')),DropdownMenuItem(value:'UNPAID',child:Text('Unpaid'))], onChanged: (v){ setState(()=>_status=v??'ALL'); _load(); }, decoration: const InputDecoration(labelText: 'Status')),
          const SizedBox(height: 12),
          for (final r in _rows) Padding(padding: const EdgeInsets.only(bottom: 10), child: SoftCard(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(r.name, style: AppTextStyles.bodyStrong)), StatusChip.status(r.summary.status)]),
            const SizedBox(height: 4),
            Text('${r.summary.admissionNumber} · ${r.email}', style: AppTextStyles.caption),
            const SizedBox(height: 6),
            Text('Total ${Fmt.money(r.summary.totalFee)}  ·  Paid ${Fmt.money(r.summary.totalPaid)}  ·  Remaining ${Fmt.money(r.summary.remaining)}', style: AppTextStyles.body),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              OutlinedButton(onPressed: ()=>_setFee(r), child: const Text('Set fee')),
              FilledButton(onPressed: ()=>_recordPayment(r), child: const Text('Record payment')),
              TextButton(onPressed: ()=>_history(r), child: const Text('History')),
            ]),
          ])))),
          if (_rows.isEmpty) const EmptyView('No fee records found.'),
        ]),
      ),
    );
  }

  Widget _mini(String label, String value, Color color) => Container(width: 160, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(.08), borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: color.withOpacity(.2))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(label, style: AppTextStyles.caption), const SizedBox(height:4), Text(value, style: AppTextStyles.amount.copyWith(fontSize: 18, color: color))]));
}
