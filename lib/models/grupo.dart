class Grupo {
  const Grupo({
    required this.id,
    required this.nome,
    required this.codigoConvite,
    required this.donoId,
    required this.temporada,
    this.totalMembros = 1,
  });

  final String id;
  final String nome;
  final String codigoConvite;
  final String donoId;
  final int temporada;
  final int totalMembros;

  Grupo copyWith({String? nome}) => Grupo(
        id: id,
        nome: nome ?? this.nome,
        codigoConvite: codigoConvite,
        donoId: donoId,
        temporada: temporada,
        totalMembros: totalMembros,
      );
}

class Membro {
  const Membro({
    required this.usuarioId,
    required this.nome,
    required this.entrouEm,
    this.fotoUrl,
  });

  final String usuarioId;
  final String nome;
  final String? fotoUrl;
  final DateTime entrouEm;
}
