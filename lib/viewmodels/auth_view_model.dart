import 'package:bolao_f1/models/usuario.dart';
import 'package:bolao_f1/services/auth_service.dart';

class AuthViewModel {
  AuthViewModel({AuthService? authService}) : _authService = authService ?? AuthService.instance;

  final AuthService _authService;

  Stream<Usuario?> get mudancasDeUsuario => _authService.mudancasDeUsuario;

  Usuario? get usuarioAtual => _authService.usuarioAtual;
}
