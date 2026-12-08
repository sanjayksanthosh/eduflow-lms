import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../repos/student_repository.dart';
import '../../viewmodels/student_attendance_view_model.dart';

class StudentAttendanceScreen extends StatefulWidget {
  const StudentAttendanceScreen({super.key, required this.repo});

  final StudentRepository repo;

  @override
  State<StudentAttendanceScreen> createState() =>
      _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState extends State<StudentAttendanceScreen> {
  late final StudentAttendanceViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = StudentAttendanceViewModel(widget.repo);
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final vm = _vm;
        if (vm.loading) {
          return const LoadingView(message: 'Loading attendance…');
        }
        if (vm.hasError) {
          return ErrorView(vm.error, onRetry: _vm.load);
        }
        final history = vm.history;
        if (history == null) {
          return const LoadingView(message: 'Loading attendance…');
        }
        final records = vm.records;
        final present = history.summary['PRESENT'] ?? 0;
        final late = history.summary['LATE'] ?? 0;
        final absent = history.summary['ABSENT'] ?? 0;

        return ScreenPadding(
          child: RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.surface,
            onRefresh: () async => _vm.reload(),
            child: ListView(
              children: [
                Entrance(
                  child: PageHero(
                    eyebrow: 'Stay consistent',
                    title: 'Attendance',
                    subtitle: '${history.total} classes recorded so far.',
                    action: PillTag(
                      '${history.percent}%',
                      icon: Icons.fact_check_outlined,
                    ),
                  ),
                ),
                Entrance(
                  delay: 60,
                  child: SoftCard(
                    gradient: const [Color(0xFFFFFFFF), Color(0xFFFFF4F9)],
                    borderColor: AppColors.pink200,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${history.percent}%',
                              style: AppTextStyles.display.copyWith(
                                fontSize: 42,
                                color: AppColors.accentDark,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                'attendance rate',
                                style: AppTextStyles.caption,
                              ),
                            ),
                            const Spacer(),
                            const IconBadge(
                              icon: Icons.verified_outlined,
                              color: AppColors.accent,
                              tint: AppColors.surface,
                              size: 40,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ProgressLine(history.percent, height: 10),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _Count('$present', 'Present', AppColors.positive),
                            _Count('$late', 'Late', AppColors.caution),
                            _Count('$absent', 'Absent', AppColors.negative),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader('History'),
                SoftCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: history.records.isEmpty
                      ? const EmptyView(
                          'No attendance records',
                          message:
                              'Records will appear after your first class.',
                          icon: Icons.calendar_month_outlined,
                          compact: true,
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < records.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              ListTile(
                                leading: IconBadge(
                                  icon: _statusIcon(records[i].status),
                                  color: _statusColor(records[i].status),
                                  tint: _statusTint(records[i].status),
                                  size: 38,
                                ),
                                title: Text(
                                  Fmt.date(records[i].date),
                                  style: AppTextStyles.bodyStrong.copyWith(
                                    fontSize: 13.5,
                                  ),
                                ),
                                subtitle: records[i].remarks == null
                                    ? Text(
                                        Fmt.date(
                                          records[i].date,
                                          pattern: 'EEEE',
                                        ),
                                        style: AppTextStyles.caption.copyWith(
                                          fontSize: 11.5,
                                        ),
                                      )
                                    : Text(
                                        records[i].remarks!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.caption.copyWith(
                                          fontSize: 11.5,
                                        ),
                                      ),
                                trailing: StatusChip.status(records[i].status),
                                dense: true,
                              ),
                            ],
                          ],
                        ),
                ),
                if (vm.canExpand)
                  Align(
                    alignment: Alignment.center,
                    child: TextButton.icon(
                      onPressed: _vm.toggleVisible,
                      icon: Icon(
                        vm.showingAll
                            ? Icons.expand_less
                            : Icons.expand_more,
                      ),
                      label: Text(
                        vm.showingAll ? 'Show less' : 'View more',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static IconData _statusIcon(String status) {
    switch (status.toUpperCase()) {
      case 'PRESENT':
        return Icons.check_rounded;
      case 'LATE':
        return Icons.schedule_rounded;
      case 'ABSENT':
        return Icons.close_rounded;
      default:
        return Icons.event_available_outlined;
    }
  }

  static Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PRESENT':
        return AppColors.positive;
      case 'LATE':
        return AppColors.caution;
      case 'ABSENT':
        return AppColors.negative;
      default:
        return AppColors.ink2;
    }
  }

  static Color _statusTint(String status) {
    switch (status.toUpperCase()) {
      case 'PRESENT':
        return AppColors.positiveSoft;
      case 'LATE':
        return AppColors.cautionSoft;
      case 'ABSENT':
        return AppColors.negativeSoft;
      default:
        return AppColors.neutralSoft;
    }
  }
}

class _Count extends StatelessWidget {
  const _Count(this.value, this.label, this.color);

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: EdgeInsets.only(right: label == 'Absent' ? 0 : 8),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.bodyStrong.copyWith(
              fontSize: 19,
              color: color,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption.copyWith(fontSize: 10.5)),
        ],
      ),
    ),
  );
}
