import 'package:flutter/material.dart';

import '../models/models.dart';
import '../repos/student_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the student assignment detail / submission screen.
class StudentAssignmentViewModel extends BaseViewModel {
  StudentAssignmentViewModel({
    required this.repo,
    required this.assignment,
  }) : _noteController = TextEditingController(
          text: assignment.mySubmission?.content ?? '',
        );

  final StudentRepository repo;
  final Assignment assignment;
  final TextEditingController _noteController;

  bool saving = false;

  TextEditingController get noteController => _noteController;

  Assignment get currentAssignment => assignment;

  Future<bool> submit() async {
    if (saving) return false;
    saving = true;
    error = null;
    notifyListeners();
    try {
      await repo.submitAssignment(assignment.id, _noteController.text.trim());
      error = null;
      return true;
    } on Object {
      fail('Could not submit your assignment. Please try again.');
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
