import 'package:bolao_f1/services/auth_service.dart';

// Sem ChangeNotifier: os dados da conta não mudam enquanto a tela existe.
class ContaViewModel {
  ContaViewModel({AuthService? authService}) : _authService = authService ?? AuthService.instance;

  final AuthService _authService;

  String get nome => _authService.usuarioAtual?.nome ?? 'Piloto';

  String? get email => _authService.usuarioAtual?.email;

  String? get fotoUrl => _authService.usuarioAtual?.fotoUrl;

  Future<void> sair() => _authService.sair();
}
