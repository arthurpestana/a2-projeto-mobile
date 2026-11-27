import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/views/tema.dart';

// 15°, a mesma inclinação das letras da marca.
final _inclinacao = math.tan(math.pi / 12);

class PodioIlustracao extends StatelessWidget {
  const PodioIlustracao({super.key});

  static const _alturaSegundo = 104.0;
  static const _alturaPrimeiro = 144.0;
  static const _alturaTerceiro = 80.0;

  // A inclinação leva o topo de cada degrau para a direita sem mexer na base, então a borda direita
  // do desenho é o canto de cima do 3º lugar: o conjunto volta metade dessa sobra para centralizar.
  static final _deslocamentoParaCentralizar = Offset(-_alturaTerceiro * _inclinacao / 2, 0);

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 280,
        height: 160,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Transform.translate(
            offset: _deslocamentoParaCentralizar,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _DegrauPodio(posicao: 2, altura: _alturaSegundo, cor: Cores.prata),
                SizedBox(width: 10),
                _DegrauPodio(posicao: 1, altura: _alturaPrimeiro, cor: Cores.ouro),
                SizedBox(width: 10),
                _DegrauPodio(posicao: 3, altura: _alturaTerceiro, cor: Cores.bronze),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DegrauPodio extends StatelessWidget {
  const _DegrauPodio({required this.posicao, required this.altura, required this.cor});

  final int posicao;
  final double altura;
  final Color cor;

  static final _inclinacaoItalico = Matrix4.skewX(-math.atan(_inclinacao));

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.bottomCenter,
      transform: _inclinacaoItalico,
      child: Container(
        width: 72,
        height: altura,
        padding: const EdgeInsets.only(top: 8),
        alignment: Alignment.topCenter,
        decoration: BoxDecoration(
          color: cor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
        child: Text(
          '$posicao',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Cores.carbono),
        ),
      ),
    );
  }
}
