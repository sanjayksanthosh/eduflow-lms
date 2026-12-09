import 'package:flutter/foundation.dart';

/// Base class for every ViewModel in the app.
///
/// A ViewModel is the presentation-layer state holder: it owns the UI state
/// for a single feature (loading / error flags plus the feature data) and
/// exposes async actions that talk to the repositories (the Model layer).
///
/// Views never call repositories directly (for complex flows); they observe
/// the ViewModel through provider (`context.watch` / `context.read`) and call
/// its actions. This keeps the Model <-> ViewModel <-> View separation strict.
abstract class BaseViewModel extends ChangeNotifier {
  bool _disposed = false;

  /// True once [dispose] has been called.
  bool get isDisposed => _disposed;

  /// True while a ViewModel-driven load/mutation is in flight.
  bool loading = false;

  /// Last error message produced by a ViewModel action, if any.
  String? error;

  /// True when there is a non-empty error message to surface.
  bool get hasError => error?.trim().isNotEmpty ?? false;

  /// Clears the last error (e.g. before a retry).
  void clearError() {
    if (error != null) {
      error = null;
      notifyListeners();
    }
  }

  /// Stores an error to be surfaced by the view.
  ///
  /// Views map the raw error through `AppFeedback` / `friendlyError` when
  /// they render it.
  void fail(Object error, {String? fallback}) {
    this.error = fallback ?? 'Something went wrong. Please try again.';
    notifyListeners();
  }

  /// Swallows notifications once the ViewModel is disposed.
  ///
  /// Async loads often finish after their screen has been closed. Calling
  /// [ChangeNotifier.notifyListeners] then would assert in debug builds
  /// ("used after being disposed"), so this guard makes late completions a
  /// harmless no-op for every ViewModel.
  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
