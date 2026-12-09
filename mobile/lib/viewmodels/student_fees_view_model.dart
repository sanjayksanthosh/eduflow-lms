import '../models/models.dart';
import '../repos/student_repository.dart';
import 'base_view_model.dart';

/// Fee summary + payment history fetched together for the fees screen.
class FeesData {
  const FeesData({required this.summary, required this.payments});

  final FeeSummary? summary;
  final List<FeePayment> payments;
}

/// ViewModel for the student fees screen: fee summary + payment history.
class StudentFeesViewModel extends BaseViewModel {
  StudentFeesViewModel(this.repo);

  final StudentRepository repo;

  FeesData? data;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final summary = await repo.myFees();
      final payments = await repo.myPayments();
      data = FeesData(summary: summary, payments: payments);
      error = null;
    } on Object {
      fail('Could not load your fees. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();
}
