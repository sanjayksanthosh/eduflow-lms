import '../core/api_client.dart';
import '../models/models.dart';
import 'base_view_model.dart';

/// Authenticates the user and exposes the signed-in [AuthUser].
///
/// This is the app's auth ViewModel: it owns the auth state (user, restore /
/// sign-in / sign-out lifecycle, busy + error flags) and the actions that
/// mutate it. Views (login gate, splash, profile) only observe and call it.
class AuthViewModel extends BaseViewModel {
  AuthViewModel(this.api) {
    api.onAuthLost = _handleAuthLost;
  }

  final ApiClient api;

  AuthUser? user;
  bool restoring = true;
  bool busy = false;

  bool get isSignedIn => user != null;

  /// The API base URL currently in use (shown in the profile settings).
  String get serverUrl => api.baseUrl;

  void _handleAuthLost() {
    user = null;
    error = 'Your session expired. Please sign in again.';
    notifyListeners();
  }

  Future<void> restore() async {
    // `restoring` is already true on first build, so no notification is needed
    // here; notifying synchronously from AuthGate.initState throws in Flutter 3.
    restoring = true;
    error = null;
    await api.init();
    if (api.accessToken != null) {
      try {
        await api.ensureFreshAccessToken();
        if (api.accessToken != null) {
          final result = await api.get('/auth/me');
          user = AuthUser.fromMe(result.data as Map<String, dynamic>);
        }
      } on Object {
        await api.clearTokens();
      }
    }
    restoring = false;
    notifyListeners();
  }

  Future<bool> signIn(String identifier, String password) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      final tokens = await api.login(identifier, password);
      user = AuthUser.fromLogin(tokens.user);
      return true;
    } on ApiException catch (exception) {
      error = exception.message;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    busy = true;
    notifyListeners();
    try {
      await api.logout();
    } finally {
      user = null;
      error = null;
      busy = false;
      notifyListeners();
    }
  }

  Future<void> reloadUser() async {
    try {
      final result = await api.get('/auth/me');
      user = AuthUser.fromMe(result.data as Map<String, dynamic>);
      error = null;
      notifyListeners();
    } on Object {
      // The cached user is kept; screens show their own load errors.
    }
  }

  /// Changes the signed-in user's password. Returns false and stores [error]
  /// when the API rejects the request.
  Future<bool> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      await api.post('/auth/change-password', {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
      error = null;
      return true;
    } on ApiException catch (exception) {
      error = exception.message;
      notifyListeners();
      return false;
    }
  }

  /// Persists a new API base URL. The caller signs out afterwards so stale
  /// tokens are not reused against the new server.
  Future<bool> updateServerUrl(String url) async {
    try {
      await api.setBaseUrl(url);
      error = null;
      return true;
    } on Object catch (exception) {
      error = 'Could not save server URL: $exception';
      notifyListeners();
      return false;
    }
  }
}
