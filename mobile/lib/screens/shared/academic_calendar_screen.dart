import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';

class AcademicCalendarScreen extends StatefulWidget {
  const AcademicCalendarScreen({super.key, required this.loader, this.title = 'Academic Calendar'});
  final Future<AcademicCalendarData> Function() loader;
  final String title;
  @override
  State<AcademicCalendarScreen> createState() => _AcademicCalendarScreenState();
}

class _AcademicCalendarScreenState extends State<AcademicCalendarScreen> {
  late Future<AcademicCalendarData> _future;
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selected = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  @override
  void initState() { super.initState(); _future = widget.loader(); }

  DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<AcademicCalendarData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingView(message: 'Loading calendar…');
          if (snap.hasError) return ErrorView(snap.error.toString(), onRetry: () => setState(() => _future = widget.loader()));
          final data = snap.data!;
          final byDay = <DateTime, List<CalendarEvent>>{};
          for (final a in data.announcements) {
            if (a.date == null) continue;
            final k = _day(a.date!);
            (byDay[k] ??= []).add(a);
          }
          final holidaySet = data.holidays.map(_day).toSet();
          final daysInMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
          final firstWeekday = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday % 7; // Sun=0
          final selectedEvents = byDay[_day(_selected)] ?? const [];

          return ListView(padding: const EdgeInsets.all(16), children: [
            SoftCard(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(data.instituteName.isEmpty ? 'Academic Calendar' : data.instituteName, style: AppTextStyles.section.copyWith(fontSize: 16)),
              const SizedBox(height: 4),
              Text([if (data.academicYear.isNotEmpty) 'Academic year: ${data.academicYear}', if (data.semester.isNotEmpty) data.semester].join(' · '), style: AppTextStyles.caption),
            ]))),
            const SizedBox(height: 12),
            SoftCard(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
              Row(children: [
                IconButton(onPressed: ()=>setState(()=>_focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1)), icon: const Icon(Icons.chevron_left)),
                Expanded(child: Center(child: Text(DateFormat('MMMM yyyy').format(_focusedMonth), style: AppTextStyles.bodyStrong))),
                IconButton(onPressed: ()=>setState(()=>_focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1)), icon: const Icon(Icons.chevron_right)),
              ]),
              const SizedBox(height: 6),
              Row(children: ['Sun','Mon','Tue','Wed','Thu','Fri','Sat'].map((d)=>Expanded(child: Center(child: Text(d, style: AppTextStyles.caption)))).toList()),
              const SizedBox(height: 6),
              GridView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 4, crossAxisSpacing: 4),
                itemCount: firstWeekday + daysInMonth,
                itemBuilder: (context, i) {
                  if (i < firstWeekday) return const SizedBox.shrink();
                  final dayNum = i - firstWeekday + 1;
                  final date = DateTime(_focusedMonth.year, _focusedMonth.month, dayNum);
                  final key = _day(date);
                  final isSelected = key == _day(_selected);
                  final hasEvents = byDay.containsKey(key);
                  final isHoliday = holidaySet.contains(key);
                  final isToday = key == _day(DateTime.now());
                  return InkWell(
                    onTap: ()=>setState(()=>_selected = key),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.accent : (isHoliday ? AppColors.caution.withOpacity(.12) : Colors.transparent),
                        borderRadius: BorderRadius.circular(10),
                        border: isToday && !isSelected ? Border.all(color: AppColors.accent) : null,
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('$dayNum', style: TextStyle(fontWeight: FontWeight.w600, color: isSelected ? Colors.white : (isHoliday ? AppColors.caution : AppColors.ink))),
                        const SizedBox(height: 2),
                        if (hasEvents) Container(width: 5, height: 5, decoration: BoxDecoration(color: isSelected ? Colors.white : AppColors.chartBlue, shape: BoxShape.circle)),
                      ]),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              Row(children: const [
                _Legend(color: AppColors.chartBlue, label: 'Announcement'),
                SizedBox(width: 12),
                _Legend(color: AppColors.caution, label: 'Holiday'),
              ]),
            ]))),
            const SizedBox(height: 14),
            Text('On ${DateFormat('EEE, MMM d, yyyy').format(_selected)}', style: AppTextStyles.bodyStrong),
            const SizedBox(height: 8),
            if (holidaySet.contains(_day(_selected)))
              const Padding(padding: EdgeInsets.only(bottom: 8), child: SoftCard(child: ListTile(leading: Icon(Icons.event_busy, color: AppColors.caution), title: Text('Holiday / Important date')))),
            if (selectedEvents.isEmpty && !holidaySet.contains(_day(_selected)))
              const SoftCard(child: Padding(padding: EdgeInsets.all(16), child: Text('No announcements for this date.'))),
            for (final e in selectedEvents) Padding(padding: const EdgeInsets.only(bottom: 8), child: SoftCard(child: ListTile(
              leading: const Icon(Icons.campaign_outlined, color: AppColors.accent),
              title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${e.content}${e.batchName != null ? "\nBatch: ${e.batchName}" : ""}'),
              isThreeLine: e.batchName != null,
              trailing: StatusChip.status(e.target),
            ))),
            const SizedBox(height: 16),
            Text('All upcoming announcements', style: AppTextStyles.bodyStrong),
            const SizedBox(height: 8),
            for (final e in data.announcements.take(30)) Padding(padding: const EdgeInsets.only(bottom: 8), child: SoftCard(child: ListTile(
              onTap: e.date == null ? null : () => setState(() { _selected = _day(e.date!); _focusedMonth = DateTime(e.date!.year, e.date!.month); }),
              title: Text(e.title),
              subtitle: Text(e.date != null ? DateFormat('MMM d, yyyy').format(e.date!) : 'No date'),
              trailing: StatusChip.status(e.target),
            ))),
          ]);
        },
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color; final String label;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [Container(width:10,height:10,decoration:BoxDecoration(color:color,shape:BoxShape.circle)), const SizedBox(width:6), Text(label, style: AppTextStyles.caption)]);
}
