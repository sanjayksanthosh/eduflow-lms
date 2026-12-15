import '../core/navigation.dart';
import '../models/models.dart';
import '../repos/mentor_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the app shell. Owns the selected section, the admin batch
/// sub-tab and the refresh tokens that tell tabs to reload after mutations.
class ShellViewModel extends BaseViewModel {
  ShellViewModel({required this.user, required this.mentorRepo});

  final AuthUser user;
  final MentorRepository mentorRepo;

  int index = 0;
  int batchShellTab = 0;
  int notificationVersion = 0;
  int assignmentVersion = 0;

  List<AppSection> get sections {
    switch (user.role) {
      case 'ADMIN':
        return const [
          AppSection.overview,
          AppSection.students,
          AppSection.mentors,
          AppSection.batches,
          AppSection.more,
          AppSection.profile,
        ];
      case 'MENTOR':
        return const [
          AppSection.overview,
          AppSection.batches,
          AppSection.students,
          AppSection.attendance,
          AppSection.tasks,
          AppSection.slots,
          AppSection.profile,
        ];
      default:
        return const [
          AppSection.overview,
          AppSection.batches,
          AppSection.projects,
          AppSection.tasks,
          AppSection.attendance,
          AppSection.fees,
          AppSection.profile,
        ];
    }
  }

  /// Returns the target page index, or -1 when the section is unavailable.
  int goToSection(AppSection section) {
    final list = sections;
    var target = list.indexOf(section);

    // Admin has no standalone Courses tab; it lives in the Batches workspace.
    if (section == AppSection.courses && user.role == 'ADMIN') {
      batchShellTab = 2;
      target = list.indexOf(AppSection.batches);
    }
    if (target < 0) return -1;

    index = target;
    if (section == AppSection.batches && user.role == 'ADMIN') {
      batchShellTab = 0;
    }
    notifyListeners();
    return target;
  }

  void setIndex(int value) {
    if (index == value) return;
    index = value;
    notifyListeners();
  }

  void bumpNotifications() {
    notificationVersion++;
    notifyListeners();
  }

  void bumpAssignments() {
    assignmentVersion++;
    notifyListeners();
  }

  /// Resolves the batch row for a mentor deep-link, falling back to a
  /// placeholder when the list no longer contains it.
  Future<BatchRow> mentorBatch(String batchId) async {
    final batches = await mentorRepo.batches();
    final matches = batches.where((batch) => batch.id == batchId).toList();
    if (matches.isNotEmpty) return matches.first;
    return BatchRow(
      id: batchId,
      name: 'Batch',
      code: '',
      courseTitle: '',
      status: 'ACTIVE',
      studentCount: 0,
      mentorName: null,
    );
  }

  Future<BatchDetail> mentorBatchDetail(
    String batchId,
    BatchRow placeholder,
  ) async {
    final detail = await mentorRepo.batchDetail(batchId);
    return detail.copyWith(
      mentorName: detail.mentorName ?? placeholder.mentorName,
    );
  }

  String get roleLabel {
    switch (user.role) {
      case 'ADMIN':
        return 'Administrator';
      case 'MENTOR':
        return 'Mentor';
      default:
        return 'Student';
    }
  }
}
