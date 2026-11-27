import 'package:bolao_f1/models/palpite.dart';

class PalpiteDto {
  const PalpiteDto({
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

  factory PalpiteDto.fromMap(Map<String, dynamic> map) {
    final autor = map['perfis'] as Map<String, dynamic>?;

    return PalpiteDto(
      id: map['id'] as String,
      grupoId: map['grupo_id'] as String,
      usuarioId: map['user_id'] as String,
      temporada: map['temporada'] as int,
      rodada: map['rodada'] as int,
      p1: map['p1'] as String,
      p2: map['p2'] as String,
      p3: map['p3'] as String,
      nomeAutor: autor?['nome'] as String?,
      fotoAutorUrl: autor?['foto_url'] as String?,
    );
  }

  final String id;
  final String grupoId;
  final String usuarioId;
  final int temporada;
  final int rodada;
  final String p1;
  final String p2;
  final String p3;
  final String? nomeAutor;
  final String? fotoAutorUrl;

  Palpite toModel() => Palpite(
        id: id,
        grupoId: grupoId,
        usuarioId: usuarioId,
        temporada: temporada,
        rodada: rodada,
        p1: p1,
        p2: p2,
        p3: p3,
        nomeAutor: nomeAutor,
        fotoAutorUrl: fotoAutorUrl,
      );
}

class SalvarPalpiteDto {
  const SalvarPalpiteDto({
    required this.grupoId,
    required this.temporada,
    required this.rodada,
    required this.p1,
    required this.p2,
    required this.p3,
  });

  final String grupoId;
  final int temporada;
  final int rodada;
  final String p1;
  final String p2;
  final String p3;

  Map<String, dynamic> toMap() => {
        'grupo_id': grupoId,
        'temporada': temporada,
        'rodada': rodada,
        'p1': p1,
        'p2': p2,
        'p3': p3,
      };

  Map<String, dynamic> toUpdateMap() => {'p1': p1, 'p2': p2, 'p3': p3};
}
