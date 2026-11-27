import 'package:bolao_f1/models/resultado_corrida.dart';

class ResultadoCorridaJolpicaDto {
  const ResultadoCorridaJolpicaDto({
    required this.temporada,
    required this.rodada,
    required this.podio,
  });

  factory ResultadoCorridaJolpicaDto.fromJson(Map<String, dynamic> json) {
    PosicaoNoPodio converterPosicao(Map<String, dynamic> resultado) {
      final piloto = resultado['Driver'] as Map<String, dynamic>;
      final construtor = resultado['Constructor'] as Map<String, dynamic>;

      return PosicaoNoPodio(
        posicao: int.parse(resultado['position'] as String),
        siglaPiloto: piloto['code'] as String,
        nomePiloto: '${piloto['givenName']} ${piloto['familyName']}',
        equipe: construtor['name'] as String,
      );
    }

    final posicoes = (json['Results'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(converterPosicao)
        .toList()
      ..sort((primeira, segunda) => primeira.posicao.compareTo(segunda.posicao));

    return ResultadoCorridaJolpicaDto(
      temporada: int.parse(json['season'] as String),
      rodada: int.parse(json['round'] as String),
      podio: posicoes.take(3).toList(),
    );
  }

  final int temporada;
  final int rodada;
  final List<PosicaoNoPodio> podio;

  ResultadoCorrida toModel() => ResultadoCorrida(
        temporada: temporada,
        rodada: rodada,
        podio: podio,
      );
}
