import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../models/models.dart';
import '../repos/mentor_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the mentor assignment composer: batch list, form state and
/// publish flow.
class MentorAssignmentEditorViewModel extends BaseViewModel {
  MentorAssignmentEditorViewModel(this._repo)
      : _title = TextEditingController(),
        _description = TextEditingController(),
        _instructions = TextEditingController(),
        _maxMarks = TextEditingController(text: '100') {
    final now = DateTime.now();
    dueDate = DateTime(now.year, now.month, now.day + 1, 18);
  }

  final MentorRepository _repo;
  final TextEditingController _title;
  final TextEditingController _description;
  final TextEditingController _instructions;
  final TextEditingController _maxMarks;

  List<BatchRow> batches = <BatchRow>[];
  String? batchId;
  DateTime? dueDate;
  bool lateAllowed = false;
  bool saving = false;
  String? formError;

  TextEditingController get title => _title;
  TextEditingController get description => _description;
  TextEditingController get instructions => _instructions;
  TextEditingController get maxMarks => _maxMarks;

  Future<void> loadBatches() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final loaded = await _repo.batches();
      batches = loaded;
      if (loaded.isNotEmpty) {
        final ids = loaded.map((batch) => batch.id).toSet();
        batchId = batchId != null && ids.contains(batchId!) ? batchId : loaded.first.id;
      } else {
        batchId = null;
      }
      error = null;
    } on ApiException catch (exception) {
      error = exception.message;
    } on Object {
      fail('Could not load batches. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void reload() => loadBatches();

  void selectBatch(String? value) {
    batchId = value;
    notifyListeners();
  }

  void setLateAllowed(bool value) {
    lateAllowed = value;
    notifyListeners();
  }

  void setDueDate(DateTime value) {
    dueDate = value;
    notifyListeners();
  }

  Future<bool> save() async {
    if (saving) return false;
    if (title.text.trim().isEmpty) {
      formError = 'Title is required';
      notifyListeners();
      return false;
    }
    final marks = int.tryParse(maxMarks.text.trim());
    if (marks == null || marks < 1) {
      formError = 'Enter 1+';
      notifyListeners();
      return false;
    }
    if (batchId == null || batchId!.isEmpty) {
      formError = 'Choose the batch this assignment belongs to.';
      notifyListeners();
      return false;
    }
    if (dueDate == null) {
      formError = 'Choose a due date and time.';
      notifyListeners();
      return false;
    }
    saving = true;
    formError = null;
    try {
      await _repo.createAssignment({
        'title': title.text.trim(),
        'description': description.text.trim(),
        'instructions': instructions.text.trim(),
        'maxMarks': marks,
        'dueDate': dueDate!.toIso8601String(),
        'lateSubmissionAllowed': lateAllowed,
        'batchId': batchId,
        'status': 'PUBLISHED',
      });
      return true;
    } on ApiException catch (exception) {
      formError = exception.message;
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
