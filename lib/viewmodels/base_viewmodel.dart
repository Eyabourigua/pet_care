import 'package:flutter/foundation.dart';

import '../core/errors/error_mapper.dart';

/// Classe de base des ViewModels : gère l'état de chargement et l'erreur.
/// Les sous-classes appellent [runTask] pour toute opération asynchrone.
abstract class BaseViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    safeNotify();
  }

  /// Exécute [task] en affichant le chargement et en capturant l'erreur.
  /// Retourne `true` si l'opération a réussi.
  @protected
  Future<bool> runTask(Future<void> Function() task) async {
    _isLoading = true;
    _errorMessage = null;
    safeNotify();
    try {
      await task();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.from(e).message;
      return false;
    } finally {
      _isLoading = false;
      safeNotify();
    }
  }

  @protected
  void safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
