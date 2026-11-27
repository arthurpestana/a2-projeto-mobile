import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/views/tema.dart';
import 'package:bolao_f1/views/widgets/logotipo_paths.dart';

enum FundoLogotipo { carbono, claro, vermelho }

// O ícone (balão) fica só no ícone do app e no favicon; dentro do app vão só os logotipos.
enum _Peca { horizontal, empilhado }

// Cores por peça e fundo do BRAND_SPEC § 6, na ordem das camadas.
const _cores = {
  _Peca.horizontal: {
    FundoLogotipo.carbono: [Cores.vermelho, Cores.texto],
    FundoLogotipo.claro: [Cores.carbono, Cores.carbono],
    FundoLogotipo.vermelho: [Cores.texto, Cores.texto],
  },
  _Peca.empilhado: {
    FundoLogotipo.carbono: [Cores.texto, Cores.vermelho],
    FundoLogotipo.claro: [Cores.carbono, Cores.carbono],
    FundoLogotipo.vermelho: [Cores.texto, Cores.texto],
  },
};

class _Desenho {
  const _Desenho(this.tamanho, this.tracos);

  final Size tamanho;
  final List<Path> tracos;
}

final _desenhos = {
  _Peca.horizontal: _Desenho(tamanhoHorizontal, [placaHorizontal(), nomeHorizontal()]),
  _Peca.empilhado: _Desenho(tamanhoEmpilhado, [empilhadoLinha1(), empilhadoLinha2()]),
};

class Logotipo extends StatelessWidget {
  const Logotipo.horizontal({
    super.key,
    required this.altura,
    this.fundo = FundoLogotipo.carbono,
    this.revelar,
  }) : _peca = _Peca.horizontal;

  const Logotipo.empilhado({
    super.key,
    required this.altura,
    this.fundo = FundoLogotipo.carbono,
    this.revelar,
  }) : _peca = _Peca.empilhado;

  final double altura;
  final FundoLogotipo fundo;

  // De 0 a 1: as camadas entram uma depois da outra, vindo da esquerda (no empilhado, o eco da
  // chamada "box, box"). Sem animação, a marca aparece inteira.
  final Animation<double>? revelar;

  final _Peca _peca;

  @override
  Widget build(BuildContext context) {
    final desenho = _desenhos[_peca]!;

    return Semantics(
      label: 'Box Box',
      image: true,
      child: SizedBox(
        height: altura,
        width: altura * desenho.tamanho.aspectRatio,
        child: CustomPaint(
          painter: _PintorLogotipo(desenho.tamanho, desenho.tracos, _cores[_peca]![fundo]!, revelar),
        ),
      ),
    );
  }
}

class _PintorLogotipo extends CustomPainter {
  _PintorLogotipo(this.prancheta, this.tracos, this.cores, this.revelar) : super(repaint: revelar);

  final Size prancheta;
  final List<Path> tracos;
  final List<Color> cores;
  final Animation<double>? revelar;

  // Cada camada usa 60% da animação, e a seguinte começa antes de a anterior terminar.
  static const _duracaoCamada = 0.6;
  static const _fracaoDeslize = 0.15;

  double _progressoDaCamada(int indiceCamada) {
    final progresso = revelar?.value ?? 1;
    final inicio = tracos.length == 1 ? 0.0 : indiceCamada * (1 - _duracaoCamada) / (tracos.length - 1);
    return Curves.easeOutCubic.transform(((progresso - inicio) / _duracaoCamada).clamp(0.0, 1.0));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.height / prancheta.height);

    for (var indiceCamada = 0; indiceCamada < tracos.length; indiceCamada++) {
      final progressoCamada = _progressoDaCamada(indiceCamada);
      if (progressoCamada == 0) continue;

      final cor = cores[indiceCamada];
      canvas.save();
      canvas.translate(-(1 - progressoCamada) * prancheta.width * _fracaoDeslize, 0);
      canvas.drawPath(tracos[indiceCamada], Paint()..color = cor.withValues(alpha: cor.a * progressoCamada));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PintorLogotipo oldDelegate) =>
      oldDelegate.cores != cores || oldDelegate.revelar != revelar;
}
