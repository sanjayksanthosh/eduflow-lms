import 'package:intl/intl.dart';

import '../core/api_client.dart';
import '../models/models.dart';
import '../repos/mentor_repository.dart';
import 'base_view_model.dart';

const mentorStatuses = ['PRESENT', 'ABSENT', 'LATE', 'LEAVE'];

/// ViewModel for the mentor attendance screen: batch picker, daily sheet and
/// save flow.
class MentorAttendanceViewModel extends BaseViewModel {
  MentorAttendanceViewModel(this.repo);

  final MentorRepository repo;

  List<BatchRow> batches = <BatchRow>[];
  AttendanceSheet? sheet;
  String? batchId;
  DateTime date = DateTime.now();
  Map<String, String> statuses = {};
  bool saving = false;

  int sheetRequest = 0;

  Future<void> loadBatches() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final loaded = await repo.batches();
      batches = loaded;
      if (loaded.isNotEmpty) {
        batchId = batchId != null && loaded.any((b) => b.id == batchId)
            ? batchId
            : loaded.first.id;
      } else {
        batchId = null;
      }
    } on Object {
      fail('Could not load your batches. Please try again.');
      return;
    } finally {
      loading = false;
      notifyListeners();
    }
    if (batchId != null) {
      await loadSheet();
    }
  }

  Future<void> loadSheet() async {
    final currentBatchId = batchId;
    if (currentBatchId == null) return;
    final request = ++sheetRequest;
    final dateKey = DateFormat('yyyy-MM-dd').format(date);
    try {
      final loaded = await repo.attendanceSheet(currentBatchId, dateKey);
      if (request != sheetRequest) return;
      statuses = {
        for (final student in loaded.students) student.id: student.status ?? 'PRESENT',
      };
      sheet = loaded;
      error = null;
    } on ApiException catch (exception) {
      if (request != sheetRequest) return;
      error = exception.message;
    } finally {
      if (request == sheetRequest) {
        notifyListeners();
      }
    }
  }

  Future<void> pickDate(DateTime picked) async {
    date = picked;
    await loadSheet();
  }

  void pickBatch(String? value) {
    if (value == null || value == batchId) return;
    batchId = value;
    statuses = <String, String>{};
    sheet = null;
    notifyListeners();
    loadSheet();
  }

  void setStatus(String studentId, String value) {
    statuses = {...statuses, studentId: value};
    notifyListeners();
  }

  Future<void> save() async {
    final currentBatchId = batchId;
    if (saving) return;
    if (currentBatchId == null || statuses.isEmpty) {
      error = 'Load students before saving attendance.';
      notifyListeners();
      return;
    }
    final statusMap = Map<String, String>.from(statuses);
    final dateKey = DateFormat('yyyy-MM-dd').format(date);
    saving = true;
    try {
      await repo.markAttendance(currentBatchId, dateKey, statusMap);
      error = null;
      await loadSheet();
    } on ApiException catch (exception) {
      error = exception.message;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
