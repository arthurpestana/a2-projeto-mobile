class Piloto {
  const Piloto({
    required this.sigla,
    required this.nome,
    required this.sobrenome,
    required this.equipe,
    this.numero,
    this.corEquipeHex,
    this.fotoUrl,
  });

  // RN-041: a sigla de 3 letras liga a Jolpica (`code`), a OpenF1 (`name_acronym`) e o banco.
  final String sigla;
  final String nome;
  final String sobrenome;
  final String equipe;
  final String? numero;

  // Hex sem "#", como a OpenF1 manda (ex.: "F47600").
  final String? corEquipeHex;
  final String? fotoUrl;

  String get nomeCompleto => '$nome $sobrenome';

  String get iniciais => '${nome[0]}${sobrenome[0]}'.toUpperCase();

  Piloto copyWith({String? corEquipeHex, String? fotoUrl}) => Piloto(
        sigla: sigla,
        nome: nome,
        sobrenome: sobrenome,
        equipe: equipe,
        numero: numero,
        corEquipeHex: corEquipeHex ?? this.corEquipeHex,
        fotoUrl: fotoUrl ?? this.fotoUrl,
      );
}
