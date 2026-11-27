import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/views/tema.dart';

// Situação escrita ao lado do ponto colorido: status nunca só por cor (BRAND_SPEC § 8).
class SituacaoCorridaChip extends StatelessWidget {
  const SituacaoCorridaChip({super.key, required this.estaAberta});

  final bool estaAberta;

  @override
  Widget build(BuildContext context) {
    final cor = estaAberta ? Cores.aberto : Cores.textoSecundario;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: const ShapeDecoration(color: Cores.superficieAlta, shape: StadiumBorder()),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            estaAberta ? 'ABERTO' : 'ENCERRADO',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cor),
          ),
        ],
      ),
    );
  }
}
