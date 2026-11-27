import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/models/piloto.dart';
import 'package:bolao_f1/views/tema.dart';
import 'package:bolao_f1/views/widgets/pessoa_avatar.dart';

// Cor da equipe vinda da OpenF1, em hex sem "#"; sem ela (RN-042), a borda neutra.
Color corDaEquipe(Piloto piloto) {
  final hex = piloto.corEquipeHex;
  final valor = hex == null ? null : int.tryParse('FF$hex', radix: 16);
  return valor == null ? Cores.borda : Color(valor);
}

class PilotoAvatar extends StatelessWidget {
  const PilotoAvatar({super.key, required this.piloto, this.tamanho = 40});

  final Piloto piloto;
  final double tamanho;

  @override
  Widget build(BuildContext context) => PessoaAvatar(
        nome: piloto.nomeCompleto,
        fotoUrl: piloto.fotoUrl,
        tamanho: tamanho,
        corBorda: corDaEquipe(piloto),
      );
}
