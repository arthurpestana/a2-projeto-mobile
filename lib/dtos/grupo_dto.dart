import 'package:bolao_f1/models/grupo.dart';

class GrupoDto {
  const GrupoDto({
    required this.id,
    required this.nome,
    required this.codigoConvite,
    required this.donoId,
    required this.temporada,
    required this.totalMembros,
  });

  factory GrupoDto.fromMap(Map<String, dynamic> map) {
    // `membros(count)` no select vem como [{count: n}]; a função `criar_grupo` não traz contagem.
    final contagemMembros = map['membros'];

    return GrupoDto(
      id: map['id'] as String,
      nome: map['nome'] as String,
      codigoConvite: map['codigo_convite'] as String,
      donoId: map['dono_id'] as String,
      temporada: map['temporada'] as int,
      totalMembros: contagemMembros is List && contagemMembros.isNotEmpty
          ? (contagemMembros.first as Map<String, dynamic>)['count'] as int
          : 1,
    );
  }

  final String id;
  final String nome;
  final String codigoConvite;
  final String donoId;
  final int temporada;
  final int totalMembros;

  Grupo toModel() => Grupo(
        id: id,
        nome: nome,
        codigoConvite: codigoConvite,
        donoId: donoId,
        temporada: temporada,
        totalMembros: totalMembros,
      );
}
