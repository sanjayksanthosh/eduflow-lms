import '../models/models.dart';
import '../repos/mentor_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the mentor batches list: batch rows for the workspace.
class MentorBatchesViewModel extends BaseViewModel {
  MentorBatchesViewModel(this.repo);

  final MentorRepository repo;

  List<BatchRow> batches = <BatchRow>[];

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      batches = await repo.batches();
      error = null;
    } on Object {
      fail('Could not load your batches. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  Future<BatchDetail> batchDetail(String id) => repo.batchDetail(id);
}
