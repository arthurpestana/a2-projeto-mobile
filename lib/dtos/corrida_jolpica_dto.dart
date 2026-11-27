import 'package:bolao_f1/models/corrida.dart';

class CorridaJolpicaDto {
  const CorridaJolpicaDto({
    required this.temporada,
    required this.rodada,
    required this.nome,
    required this.circuito,
    required this.cidade,
    required this.pais,
    required this.largadaEm,
  });

  factory CorridaJolpicaDto.fromJson(Map<String, dynamic> json) {
    final circuito = json['Circuit'] as Map<String, dynamic>;
    final local = circuito['Location'] as Map<String, dynamic>;
    // Corrida sem horário definido ainda vem só com a data.
    final horario = json['time'] as String? ?? '00:00:00Z';

    return CorridaJolpicaDto(
      temporada: int.parse(json['season'] as String),
      rodada: int.parse(json['round'] as String),
      nome: json['raceName'] as String,
      circuito: circuito['circuitName'] as String,
      cidade: local['locality'] as String,
      pais: local['country'] as String,
      largadaEm: DateTime.parse('${json['date']}T$horario').toUtc(),
    );
  }

  final int temporada;
  final int rodada;
  final String nome;
  final String circuito;
  final String cidade;
  final String pais;
  final DateTime largadaEm;

  Corrida toModel() => Corrida(
        temporada: temporada,
        rodada: rodada,
        nome: nome,
        circuito: circuito,
        cidade: cidade,
        pais: pais,
        largadaEm: largadaEm,
      );
}
