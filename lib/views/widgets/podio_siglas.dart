import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/views/tema.dart';

Color corDaPosicao(int posicao) => switch (posicao) {
      1 => Cores.ouro,
      2 => Cores.prata,
      3 => Cores.bronze,
      _ => Cores.superficieAlta,
    };

// Número da posição num círculo ouro, prata ou bronze (BRAND_SPEC § 5).
class SeloPosicao extends StatelessWidget {
  const SeloPosicao({super.key, required this.posicao, this.tamanho = 22});

  final int posicao;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final isPodio = posicao <= 3;

    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: corDaPosicao(posicao), shape: BoxShape.circle),
      child: Text(
        '$posicao',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: tamanho * 0.55,
          color: isPodio ? Cores.carbono : Cores.texto,
        ),
      ),
    );
  }
}

// As três siglas de um palpite, cada uma com a posição apostada.
class PodioSiglas extends StatelessWidget {
  const PodioSiglas({super.key, required this.siglas});

  final List<String> siglas;

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);

    return Semantics(
      label: [
        for (var indice = 0; indice < siglas.length; indice++)
          '${indice + 1}º ${siglas[indice]}',
      ].join(', '),
      child: ExcludeSemantics(
        child: Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            for (var indice = 0; indice < siglas.length; indice++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SeloPosicao(posicao: indice + 1, tamanho: 18),
                  const SizedBox(width: 4),
                  Text(siglas[indice], style: estilo),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
