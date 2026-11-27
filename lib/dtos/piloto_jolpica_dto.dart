import 'package:bolao_f1/models/piloto.dart';

class PilotoJolpicaDto {
  const PilotoJolpicaDto({
    required this.sigla,
    required this.nome,
    required this.sobrenome,
    required this.equipe,
    this.numero,
  });

  factory PilotoJolpicaDto.fromJson(Map<String, dynamic> json) {
    final piloto = json['Driver'] as Map<String, dynamic>;
    final construtor = json['Constructor'] as Map<String, dynamic>;

    return PilotoJolpicaDto(
      sigla: piloto['code'] as String,
      nome: piloto['givenName'] as String,
      sobrenome: piloto['familyName'] as String,
      numero: piloto['permanentNumber'] as String?,
      equipe: construtor['name'] as String,
    );
  }

  final String sigla;
  final String nome;
  final String sobrenome;
  final String equipe;
  final String? numero;

  Piloto toModel() => Piloto(
        sigla: sigla,
        nome: nome,
        sobrenome: sobrenome,
        equipe: equipe,
        numero: numero,
      );
}
