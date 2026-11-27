import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/services/auth_service.dart';
import 'package:bolao_f1/viewmodels/view_model.dart';

// O login troca de tela pelo AuthGate e pode descartar este ViewModel no meio do await.
class LoginViewModel extends ViewModel {
  LoginViewModel({AuthService? authService}) : _authService = authService ?? AuthService.instance;

  final AuthService _authService;

  bool isLoading = false;
  String? mensagemErro;

  Future<void> entrarComGoogle() async {
    isLoading = true;
    mensagemErro = null;
    notify();

    try {
      await _authService.entrarComGoogle();
    } on DataException catch (error) {
      mensagemErro = error.message;
    } finally {
      isLoading = false;
      notify();
    }
  }
}
