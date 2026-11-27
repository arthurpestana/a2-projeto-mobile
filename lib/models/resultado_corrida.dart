class PosicaoNoPodio {
  const PosicaoNoPodio({
    required this.posicao,
    required this.siglaPiloto,
    required this.nomePiloto,
    required this.equipe,
  });

  final int posicao;
  final String siglaPiloto;
  final String nomePiloto;
  final String equipe;
}

class ResultadoCorrida {
  const ResultadoCorrida({required this.temporada, required this.rodada, required this.podio});

  final int temporada;
  final int rodada;
  final List<PosicaoNoPodio> podio;

  List<String> get siglasDoPodio => [for (final posicao in podio) posicao.siglaPiloto];
}
