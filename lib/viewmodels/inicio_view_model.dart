import 'package:bolao_f1/models/corrida.dart';
import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/core/ui_state.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/models/palpite.dart';
import 'package:bolao_f1/services/corrida_service.dart';
import 'package:bolao_f1/services/grupo_service.dart';
import 'package:bolao_f1/services/palpite_service.dart';
import 'package:bolao_f1/viewmodels/view_model.dart';

class PalpiteDoGrupo {
  const PalpiteDoGrupo({required this.grupo, required this.palpite});

  final Grupo grupo;
  final Palpite? palpite;
}

class InicioViewModel extends ViewModel {
  InicioViewModel({
    CorridaService? corridaService,
    GrupoService? grupoService,
    PalpiteService? palpiteService,
  })  : _corridaService = corridaService ?? CorridaService.instance,
        _grupoService = grupoService ?? GrupoService.instance,
        _palpiteService = palpiteService ?? PalpiteService.instance;

  final CorridaService _corridaService;
  final GrupoService _grupoService;
  final PalpiteService _palpiteService;

  final int temporada = Corrida.temporadaAtual;

  UiState<List<Corrida>> estadoCalendario = const Loading();
  UiState<List<PalpiteDoGrupo>> estadoPalpites = const Loading();

  // A primeira corrida ainda aberta; `null` quando a temporada acabou.
  Corrida? proximaCorrida;

  Future<void> carregar({bool forceRefresh = false}) async {
    if (estadoCalendario is! Success) {
      estadoCalendario = const Loading();
      notify();
    }

    try {
      final corridas =
          await _corridaService.buscarCalendario(temporada, forceRefresh: forceRefresh);

      proximaCorrida = _corridaService.encontrarProximaCorrida(corridas);
      estadoCalendario = corridas.isEmpty
          ? Empty('O calendário de $temporada ainda não foi publicado.')
          : Success(corridas);
    } on DataException catch (error) {
      proximaCorrida = null;
      estadoCalendario = Error(error.message);
    }

    notify();

    await carregarPalpites();
  }

  Future<void> carregarPalpites() async {
    final corrida = proximaCorrida;
    if (corrida == null) return;

    try {
      final gruposDaTemporada = await _grupoService.buscarMeusGruposDaTemporada(corrida.temporada);
      final palpitesPorGrupo = await _palpiteService.buscarMeusPalpitesPorGrupo(
        temporada: corrida.temporada,
        rodada: corrida.rodada,
      );

      estadoPalpites = gruposDaTemporada.isEmpty
          ? const Empty('Você ainda não está em nenhum grupo. Crie um ou entre com um código.')
          : Success([
              for (final grupo in gruposDaTemporada)
                PalpiteDoGrupo(grupo: grupo, palpite: palpitesPorGrupo[grupo.id]),
            ]);
    } on DataException catch (error) {
      estadoPalpites = Error(error.message);
    }

    notify();
  }
}
