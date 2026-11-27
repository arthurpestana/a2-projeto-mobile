import 'package:bolao_f1/dtos/corrida_jolpica_dto.dart';
import 'package:bolao_f1/dtos/piloto_jolpica_dto.dart';
import 'package:bolao_f1/dtos/resultado_corrida_jolpica_dto.dart';
import 'package:bolao_f1/core/api_http_client.dart';

class JolpicaService {
  JolpicaService({ApiHttpClient? httpClient}) : _httpClient = httpClient ?? ApiHttpClient();

  final ApiHttpClient _httpClient;

  static const _baseUrl = 'https://api.jolpi.ca/ergast/f1';

  Future<List<CorridaJolpicaDto>> buscarCalendario(int temporada) => handleApiErrors(() async {
        final json = await _httpClient.getJson(Uri.parse('$_baseUrl/$temporada.json?limit=30'));
        final corridas = _extrairCorridas(json);

        return [
          for (final corrida in corridas)
            CorridaJolpicaDto.fromJson(corrida as Map<String, dynamic>),
        ];
      });

  // `null` quando a corrida ainda não tem resultado.
  Future<ResultadoCorridaJolpicaDto?> buscarResultadoDaCorrida(int temporada, int rodada) =>
      handleApiErrors(() async {
        final json = await _httpClient
            .getJson(Uri.parse('$_baseUrl/$temporada/$rodada/results.json?limit=3'));
        final corridas = _extrairCorridas(json);

        return corridas.isEmpty
            ? null
            : ResultadoCorridaJolpicaDto.fromJson(corridas.first as Map<String, dynamic>);
      });

  // Pede o 1º, o 2º e o 3º da temporada: uma requisição por corrida estoura o limite da Jolpica (429).
  Future<Map<int, ResultadoCorridaJolpicaDto>> buscarResultadosDaTemporada(int temporada) =>
      handleApiErrors(() async {
        final corridasPorPosicao = await Future.wait([
          for (var posicao = 1; posicao <= 3; posicao++)
            _buscarResultadosNaPosicao(temporada, posicao),
        ]);

        final corridasPorRodada = <int, Map<String, dynamic>>{};
        for (final corridas in corridasPorPosicao) {
          for (final corrida in corridas.cast<Map<String, dynamic>>()) {
            final rodada = int.parse(corrida['round'] as String);
            final resultadosDaCorrida = corrida['Results'] as List<dynamic>;
            final corridaJuntada = corridasPorRodada[rodada];

            if (corridaJuntada == null) {
              final novaCorrida = Map<String, dynamic>.of(corrida);
              novaCorrida['Results'] = List<dynamic>.of(resultadosDaCorrida);
              corridasPorRodada[rodada] = novaCorrida;
            } else {
              (corridaJuntada['Results'] as List<dynamic>).addAll(resultadosDaCorrida);
            }
          }
        }

        final resultadosPorRodada = <int, ResultadoCorridaJolpicaDto>{};
        for (final entry in corridasPorRodada.entries) {
          resultadosPorRodada[entry.key] = ResultadoCorridaJolpicaDto.fromJson(entry.value);
        }

        return resultadosPorRodada;
      });

  // O grid é o resultado da última corrida disputada: só traz quem está correndo.
  Future<List<PilotoJolpicaDto>> buscarGridAtual() => handleApiErrors(() async {
        final json =
            await _httpClient.getJson(Uri.parse('$_baseUrl/current/last/results.json?limit=30'));
        final corridas = _extrairCorridas(json);
        if (corridas.isEmpty) return const [];

        final results = (corridas.first as Map<String, dynamic>)['Results'] as List<dynamic>;
        return [
          for (final result in results)
            PilotoJolpicaDto.fromJson(result as Map<String, dynamic>),
        ];
      });

  Future<List<dynamic>> _buscarResultadosNaPosicao(int temporada, int posicao) async {
    final json = await _httpClient
        .getJson(Uri.parse('$_baseUrl/$temporada/results/$posicao.json?limit=30'));
    return _extrairCorridas(json);
  }

  List<dynamic> _extrairCorridas(dynamic json) =>
      ((json as Map<String, dynamic>)['MRData']['RaceTable']['Races']) as List<dynamic>;
}
