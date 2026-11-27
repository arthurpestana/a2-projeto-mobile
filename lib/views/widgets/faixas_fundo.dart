import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/views/tema.dart';

class FaixasFundo extends StatelessWidget {
  const FaixasFundo({super.key, this.revelar});

  // De 0 a 1: as faixas deslizam da direita para o lugar, uma depois da outra. Sem animação, já
  // aparecem paradas.
  final Animation<double>? revelar;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: CustomPaint(painter: _PintorFaixas(revelar), size: Size.infinite));
}

class _PintorFaixas extends CustomPainter {
  _PintorFaixas(this.revelar) : super(repaint: revelar);

  final Animation<double>? revelar;

  // 15°, a mesma inclinação das letras da marca.
  static final _inclinacao = math.tan(math.pi / 12);
  static const _atrasoFaixa = 0.12;
  static const _duracaoFaixa = 0.64;
  static const _fracaoDeslize = 0.3;

  @override
  void paint(Canvas canvas, Size size) {
    final progresso = revelar?.value ?? 1;
    final deslocamentoTopo = size.height * _inclinacao;
    var indiceFaixa = 0;

    void desenharFaixa(double fracaoEsquerda, double fracaoDireita, Color cor) {
      final progressoFaixa = Curves.easeOutCubic
          .transform(((progresso - indiceFaixa++ * _atrasoFaixa) / _duracaoFaixa).clamp(0.0, 1.0));
      if (progressoFaixa == 0) return;

      final deslize = (1 - progressoFaixa) * size.width * _fracaoDeslize;
      final faixa = Path()
        ..moveTo(size.width * fracaoEsquerda + deslocamentoTopo + deslize, 0)
        ..lineTo(size.width * fracaoDireita + deslocamentoTopo + deslize, 0)
        ..lineTo(size.width * fracaoDireita + deslize, size.height)
        ..lineTo(size.width * fracaoEsquerda + deslize, size.height)
        ..close();

      canvas.drawPath(faixa, Paint()..color = cor.withValues(alpha: cor.a * progressoFaixa));
    }

    desenharFaixa(-0.45, 0.02, Cores.superficie);
    desenharFaixa(0.40, 0.58, Cores.superficie.withValues(alpha: 0.6));
    desenharFaixa(0.66, 0.70, Cores.vermelho.withValues(alpha: 0.35));
    desenharFaixa(0.80, 1.25, Cores.superficieAlta.withValues(alpha: 0.35));
  }

  @override
  bool shouldRepaint(_PintorFaixas oldDelegate) => oldDelegate.revelar != revelar;
}
