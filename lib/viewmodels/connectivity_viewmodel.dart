import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/services/connectivity_service.dart';

/// Expose l'état en ligne / hors ligne à toute l'application.
class ConnectivityViewModel extends ChangeNotifier {
  final ConnectivityService _service;
  StreamSubscription<bool>? _sub;
  bool _isOnline = true;

  bool get isOnline => _isOnline;

  ConnectivityViewModel(this._service) {
    _service.isOnline().then(_update);
    _sub = _service.onlineChanges.listen(_update);
  }

  void _update(bool online) {
    if (online == _isOnline) return;
    _isOnline = online;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
