import 'package:flutter/material.dart';
import '../../core/widgets.dart';
import '../../repos/admin_repository.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key, required this.repo});
  final AdminRepository repo;
  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _year = TextEditingController();
  final _semester = TextEditingController();
  final _holidays = TextEditingController();
  String _theme = 'light';
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _name.dispose(); _address.dispose(); _year.dispose(); _semester.dispose(); _holidays.dispose(); super.dispose(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final s = await widget.repo.settings();
      if (!mounted) return;
      _name.text = s.instituteName; _address.text = s.address; _year.text = s.academicYear; _semester.text = s.semester; _theme = s.theme; _holidays.text = s.holidays.join('\n');
      setState(() { _loading = false; });
    } catch (e) { if (!mounted) return; setState(() { _error = e.toString(); _loading = false; }); }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final holidays = _holidays.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      await widget.repo.saveSettings({'instituteName': _name.text.trim(), 'address': _address.text.trim(), 'theme': _theme, 'academicYear': _year.text.trim(), 'semester': _semester.text.trim(), 'holidays': holidays});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally { if (mounted) setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), actions: [TextButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save'))]),
      body: _loading ? const LoadingView(message: 'Loading settings…') : _error != null ? ErrorView(_error, onRetry: _load) : ListView(padding: const EdgeInsets.all(16), children: [
        const PageHero(eyebrow: 'Admin', title: 'Institute settings', subtitle: 'Configure institute-wide preferences.'),
        SoftCard(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Institute name')),
          const SizedBox(height: 10),
          TextField(controller: _address, decoration: const InputDecoration(labelText: 'Address'), minLines: 2, maxLines: 3),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(value: _theme, items: const [DropdownMenuItem(value:'light', child: Text('Light')), DropdownMenuItem(value:'dark', child: Text('Dark'))], onChanged: (v)=>setState(()=>_theme=v??'light'), decoration: const InputDecoration(labelText: 'Theme')),
          const SizedBox(height: 10),
          TextField(controller: _year, decoration: const InputDecoration(labelText: 'Academic year')),
          const SizedBox(height: 10),
          TextField(controller: _semester, decoration: const InputDecoration(labelText: 'Semester')),
          const SizedBox(height: 10),
          TextField(controller: _holidays, decoration: const InputDecoration(labelText: 'Holidays / important dates (one per line, YYYY-MM-DD)'), minLines: 3, maxLines: 6),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save settings'))),
        ]))),
      ]),
    );
  }
}
