import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/viewmodels/auth_view_model.dart';
import 'package:bolao_f1/views/auth_gate.dart';
import 'package:bolao_f1/views/widgets/faixas_fundo.dart';
import 'package:bolao_f1/views/widgets/logotipo.dart';

// Para conferir a abertura: com --dart-define=KEEP_SPLASH=true ela não sai e um toque repete a animação.
const _manterAbertura = bool.fromEnvironment('KEEP_SPLASH');

// Sem ViewModel: a abertura não tem estado nem dado, só a animação e a navegação.
class AberturaView extends StatefulWidget {
  const AberturaView({super.key, this.authViewModel});

  final AuthViewModel? authViewModel;

  @override
  State<AberturaView> createState() => _AberturaViewState();
}

class _AberturaViewState extends State<AberturaView> with SingleTickerProviderStateMixin {
  late final _animacao =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  // Primeiro as faixas, depois o logotipo; o último trecho segura a marca parada antes do login.
  late final _revelarFaixas =
      CurvedAnimation(parent: _animacao, curve: const Interval(0, 0.5));
  late final _revelarLogotipo =
      CurvedAnimation(parent: _animacao, curve: const Interval(0.3, 0.85));

  bool _foiIniciada = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_foiIniciada) return;

    _foiIniciada = true;

    // Quem pediu menos movimento no sistema vê a marca parada e segue direto para o app.
    if (MediaQuery.disableAnimationsOf(context)) {
      _animacao.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _abrirApp());
    } else {
      _animacao.forward().whenComplete(_abrirApp);
    }
  }

  void _abrirApp() {
    if (!mounted || _manterAbertura) return;

    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) =>
          AuthGate(authViewModel: widget.authViewModel),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    ));
  }

  @override
  void dispose() {
    _animacao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _manterAbertura ? () => _animacao.forward(from: 0) : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FaixasFundo(revelar: _revelarFaixas),
            Center(child: Logotipo.empilhado(altura: 88, revelar: _revelarLogotipo)),
          ],
        ),
      ),
    );
  }
}
