import 'package:bolao_f1/dtos/piloto_openf1_dto.dart';
import 'package:bolao_f1/models/piloto.dart';
import 'package:bolao_f1/services/jolpica_service.dart';
import 'package:bolao_f1/services/openf1_service.dart';

class PilotoService {
  PilotoService({JolpicaService? jolpicaService, OpenF1Service? openF1Service})
      : _jolpicaService = jolpicaService ?? JolpicaService(),
        _openF1Service = openF1Service ?? OpenF1Service();

  static final instance = PilotoService();

  final JolpicaService _jolpicaService;
  final OpenF1Service _openF1Service;

  List<Piloto>? _grid;

  Future<List<Piloto>> buscarGrid({bool forceRefresh = false}) async {
    final cached = _grid;
    if (cached != null && !forceRefresh) return cached;

    final pilotosDto = await _jolpicaService.buscarGridAtual();
    final pilotos = [for (final dto in pilotosDto) dto.toModel()];

    final grid = await _completarComFotoECor(pilotos)
      ..sort((primeiro, segundo) => primeiro.sobrenome.compareTo(segundo.sobrenome));

    return _grid = grid;
  }

  // RN-042: se a OpenF1 falhar, o grid segue sem foto e sem cor, e nenhuma tela entra em erro.
  Future<List<Piloto>> _completarComFotoECor(List<Piloto> pilotos) async {
    try {
      final pilotosOpenF1 = await _openF1Service.buscarPilotosAtuais();
      final porSigla = <String, PilotoOpenF1Dto>{
        for (final dto in pilotosOpenF1) dto.sigla: dto,
      };

      return [
        for (final piloto in pilotos)
          porSigla[piloto.sigla] == null
              ? piloto
              : piloto.copyWith(
                  corEquipeHex: porSigla[piloto.sigla]!.corEquipeHex,
                  fotoUrl: porSigla[piloto.sigla]!.fotoUrl,
                ),
      ];
    } catch (_) {
      return pilotos;
    }
  }
}
