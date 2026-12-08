import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/feedback.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../repos/mentor_repository.dart';
import '../../viewmodels/mentor_attendance_view_model.dart';

const statuses = ['PRESENT', 'ABSENT', 'LATE', 'LEAVE'];

class MentorAttendanceScreen extends StatefulWidget {
  const MentorAttendanceScreen({super.key, required this.repo});

  final MentorRepository repo;

  @override
  State<MentorAttendanceScreen> createState() => _MentorAttendanceScreenState();
}

class _MentorAttendanceScreenState extends State<MentorAttendanceScreen> {
  late final MentorAttendanceViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = MentorAttendanceViewModel(widget.repo);
    _vm.loadBatches();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _vm.date,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 1),
    );
    if (!mounted || picked == null) return;
    await _vm.pickDate(picked);
  }

  Future<void> _save() async {
    if (_vm.saving) return;
    if (_vm.batchId == null || _vm.statuses.isEmpty) {
      AppFeedback.info(context, 'Load students before saving attendance.');
      return;
    }
    await _vm.save();
    if (!mounted) return;
    if (_vm.error != null) {
      AppFeedback.error(context, _vm.error);
    } else {
      AppFeedback.success(context, 'Attendance saved.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final vm = _vm;
        final present =
            vm.statuses.values.where((s) => s == 'PRESENT').length;
        final absent = vm.statuses.values.where((s) => s == 'ABSENT').length;
        return ScreenPadding(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHero(
                eyebrow: 'Daily register',
                title: 'Attendance',
                subtitle: 'Choose a batch and date, then set each status.',
                action: PillTag(
                  '${vm.statuses.length} students',
                  icon: Icons.people_alt_outlined,
                ),
              ),
              if (vm.loading)
                const LinearProgressIndicator()
              else if (vm.hasError && vm.batches.isEmpty)
                ErrorView(vm.error, onRetry: _vm.loadBatches)
              else if (vm.batches.isEmpty)
                const EmptyView('No batches assigned to you')
              else
                SoftCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: vm.batchId,
                        decoration: const InputDecoration(
                          labelText: 'Batch',
                          prefixIcon: Icon(Icons.groups_outlined),
                          isDense: true,
                        ),
                        items: vm.batches
                            .map(
                              (batch) => DropdownMenuItem(
                                value: batch.id,
                                child: Text(
                                  '${batch.name} · ${batch.code}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: _vm.pickBatch,
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentSoft,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.event_outlined,
                                size: 19,
                                color: AppColors.accentDark,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  DateFormat('EEEE, d MMM y').format(vm.date),
                                  style: AppTextStyles.bodyStrong.copyWith(
                                    fontSize: 13,
                                    color: AppColors.accentDark,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: AppColors.accentDark,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text('Students', style: AppTextStyles.section),
                  ),
                  if (vm.statuses.isNotEmpty) ...[
                    PillTag(
                      '$present present',
                      color: AppColors.positive,
                      tint: AppColors.positiveSoft,
                    ),
                    const SizedBox(width: 6),
                    PillTag(
                      '$absent absent',
                      color: AppColors.negative,
                      tint: AppColors.negativeSoft,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: vm.sheet == null
                    ? const EmptyView('Select a batch to load students')
                    : Builder(
                        builder: (context) {
                          final students = vm.sheet!.students;
                          if (students.isEmpty) {
                            return const EmptyView(
                              'No students in this batch',
                            );
                          }
                          return ListView.separated(
                            padding: const EdgeInsets.only(bottom: 8),
                            itemCount: students.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final student = students[index];
                              return SoftCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                child: Row(
                                  children: [
                                    Avatar(student.name, radius: 19),
                                    const SizedBox(width: 11),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            student.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.bodyStrong
                                                .copyWith(fontSize: 13.5),
                                          ),
                                          Text(
                                            student.admissionNumber,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.caption
                                                .copyWith(fontSize: 10.5),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 120,
                                      ),
                                      child: _StatusMenu(
                                        value:
                                            vm.statuses[student.id] ??
                                            'PRESENT',
                                        onChanged: (value) {
                                          if (value != null) {
                                            _vm.setStatus(student.id, value);
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
              if (vm.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    vm.error!,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.negative,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: vm.saving ? null : _save,
                icon: vm.saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          color: AppColors.accentInk,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  vm.saving
                      ? 'Saving…'
                      : 'Save attendance (${vm.statuses.length})',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatusMenu extends StatelessWidget {
  const _StatusMenu({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String?> onChanged;

  static const _labels = {
    'PRESENT': ('Present', AppColors.positive, AppColors.positiveSoft),
    'ABSENT': ('Absent', AppColors.negative, AppColors.negativeSoft),
    'LATE': ('Late', AppColors.caution, AppColors.cautionSoft),
    'LEAVE': ('Leave', AppColors.chartBlue, AppColors.infoSoft),
  };

  @override
  Widget build(BuildContext context) {
    final item = _labels[value] ?? _labels['PRESENT']!;
    return PopupMenuButton<String>(
      initialValue: value,
      onSelected: onChanged,
      tooltip: 'Set status',
      itemBuilder: (context) => [
        for (final entry in statuses)
          PopupMenuItem(
            value: entry,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  entry == value
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 17,
                  color: _labels[entry]!.$2,
                ),
                const SizedBox(width: 8),
                Text(_labels[entry]!.$1),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: item.$3,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                item.$1,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: item.$2,
                ),
              ),
            ),
            const SizedBox(width: 1),
            Icon(Icons.keyboard_arrow_down_rounded, size: 13, color: item.$2),
          ],
        ),
      ),
    );
  }
}
