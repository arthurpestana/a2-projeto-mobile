import 'package:bolao_f1/models/grupo.dart';

class MembroDto {
  const MembroDto({
    required this.usuarioId,
    required this.nome,
    required this.entrouEm,
    this.fotoUrl,
  });

  factory MembroDto.fromMap(Map<String, dynamic> map) {
    final perfil = map['perfis'] as Map<String, dynamic>;

    return MembroDto(
      usuarioId: perfil['id'] as String,
      nome: perfil['nome'] as String,
      fotoUrl: perfil['foto_url'] as String?,
      entrouEm: DateTime.parse(map['entrou_em'] as String),
    );
  }

  final String usuarioId;
  final String nome;
  final String? fotoUrl;
  final DateTime entrouEm;

  Membro toModel() => Membro(
        usuarioId: usuarioId,
        nome: nome,
        entrouEm: entrouEm,
        fotoUrl: fotoUrl,
      );
}
