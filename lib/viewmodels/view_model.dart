import 'package:flutter/foundation.dart';

// A resposta de um await pode chegar depois de a tela fechar; notificar um ChangeNotifier
// descartado lança exceção (armadilha 2 do AGENTS.md).
abstract class ViewModel extends ChangeNotifier {
  bool _isDisposed = false;

  @protected
  void notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
