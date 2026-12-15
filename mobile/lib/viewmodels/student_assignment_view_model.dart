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
  String? pickedFilePath;
  String? pickedFileName;
  List<int>? pickedFileBytes;

  TextEditingController get noteController => _noteController;

  Assignment get currentAssignment => assignment;

  void setPickedFile({String? path, String? name, List<int>? bytes}) {
    pickedFilePath = path;
    pickedFileName = name;
    pickedFileBytes = bytes;
    notifyListeners();
  }

  void clearPickedFile() {
    pickedFilePath = null;
    pickedFileName = null;
    pickedFileBytes = null;
    notifyListeners();
  }

  Future<bool> submit() async {
    if (saving) return false;
    saving = true;
    error = null;
    notifyListeners();
    try {
      await repo.submitAssignment(
        assignment.id,
        content: _noteController.text.trim(),
        filePath: pickedFilePath,
        fileName: pickedFileName,
        fileBytes: pickedFileBytes,
      );
      error = null;
      return true;
    } on Object catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
