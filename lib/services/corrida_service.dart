import 'package:bolao_f1/models/corrida.dart';
import 'package:bolao_f1/models/resultado_corrida.dart';
import 'package:bolao_f1/repositories/corrida_repository.dart';
import 'package:bolao_f1/services/jolpica_service.dart';

class CorridaService {
  CorridaService({JolpicaService? jolpicaService, CorridaRepository? corridaRepository})
      : _jolpicaService = jolpicaService ?? JolpicaService(),
        _corridaRepository = corridaRepository ?? CorridaRepository.instance;

  static final instance = CorridaService();

  final JolpicaService _jolpicaService;
  final CorridaRepository _corridaRepository;

  final _calendariosPorTemporada = <int, List<Corrida>>{};

  // Chave no formato 'temporada-rodada', ex.: '2026-21'.
  final _resultadosPorCorrida = <String, ResultadoCorrida>{};

  Future<List<Corrida>> buscarCalendario(int temporada, {bool forceRefresh = false}) async {
    final cached = _calendariosPorTemporada[temporada];
    if (cached != null && !forceRefresh) return cached;

    final corridasDto = await _jolpicaService.buscarCalendario(temporada);
    final prazos = await _corridaRepository.buscarPrazos(temporada);

    final calendario = [
      for (final dto in corridasDto) dto.toModel().copyWith(largadaEm: prazos[dto.rodada]),
    ]..sort((primeira, segunda) => primeira.rodada.compareTo(segunda.rodada));

    return _calendariosPorTemporada[temporada] = calendario;
  }

  Corrida? encontrarProximaCorrida(List<Corrida> corridas, {DateTime? momento}) {
    final referencia = momento ?? DateTime.now();
    for (final corrida in corridas) {
      if (corrida.estaAbertaEm(referencia)) return corrida;
    }

    return null;
  }

  // `null` quando a corrida ainda não tem resultado. Resultado publicado não muda: fica em cache.
  Future<ResultadoCorrida?> buscarResultado(int temporada, int rodada) async {
    final cached = _resultadosPorCorrida['$temporada-$rodada'];
    if (cached != null) return cached;

    final dto = await _jolpicaService.buscarResultadoDaCorrida(temporada, rodada);
    if (dto == null) return null;

    final result = dto.toModel();
    return _resultadosPorCorrida['$temporada-$rodada'] = result;
  }

  Future<Map<int, ResultadoCorrida>> buscarResultadosDaTemporada(int temporada) async {
    final dtosPorRodada = await _jolpicaService.buscarResultadosDaTemporada(temporada);

    final results = <int, ResultadoCorrida>{};
    for (final entry in dtosPorRodada.entries) {
      final result = entry.value.toModel();
      results[entry.key] = result;
      _resultadosPorCorrida['$temporada-${entry.key}'] = result;
    }

    return results;
  }
}
