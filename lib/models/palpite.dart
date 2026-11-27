class Palpite {
  const Palpite({
    required this.id,
    required this.grupoId,
    required this.usuarioId,
    required this.temporada,
    required this.rodada,
    required this.p1,
    required this.p2,
    required this.p3,
    this.nomeAutor,
    this.fotoAutorUrl,
  });

  final String id;
  final String grupoId;
  final String usuarioId;
  final int temporada;
  final int rodada;

  // Siglas apostadas para 1º, 2º e 3º (RN-041).
  final String p1;
  final String p2;
  final String p3;

  final String? nomeAutor;
  final String? fotoAutorUrl;

  List<String> get podio => [p1, p2, p3];
}
