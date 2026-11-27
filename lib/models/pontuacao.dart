import 'package:bolao_f1/models/grupo.dart';

class PontuacaoPalpite {
  const PontuacaoPalpite({required this.pontos, required this.acertosExatos});

  static const zero = PontuacaoPalpite(pontos: 0, acertosExatos: 0);

  final int pontos;
  final int acertosExatos;
}

class LinhaRanking {
  const LinhaRanking({
    required this.membro,
    required this.posicao,
    required this.pontos,
    required this.acertosExatos,
  });

  final Membro membro;
  final int posicao;
  final int pontos;
  final int acertosExatos;
}
