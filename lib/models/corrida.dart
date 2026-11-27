class Corrida {
  const Corrida({
    required this.temporada,
    required this.rodada,
    required this.nome,
    required this.circuito,
    required this.cidade,
    required this.pais,
    required this.largadaEm,
  });

  static int get temporadaAtual => DateTime.now().year;

  final int temporada;
  final int rodada;
  final String nome;
  final String circuito;
  final String cidade;
  final String pais;

  // Em UTC. Vale o `corridas.largada_em` quando existe, a mesma fonte do prazo na RLS (ADR-003).
  final DateTime largadaEm;

  bool estaAbertaEm(DateTime momento) => momento.isBefore(largadaEm);

  Corrida copyWith({DateTime? largadaEm}) => Corrida(
        temporada: temporada,
        rodada: rodada,
        nome: nome,
        circuito: circuito,
        cidade: cidade,
        pais: pais,
        largadaEm: largadaEm ?? this.largadaEm,
      );
}
