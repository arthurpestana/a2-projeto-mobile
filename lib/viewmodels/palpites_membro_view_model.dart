import 'package:bolao_f1/models/corrida.dart';
import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/core/ui_state.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/models/palpite.dart';
import 'package:bolao_f1/models/pontuacao.dart';
import 'package:bolao_f1/services/corrida_service.dart';
import 'package:bolao_f1/services/palpite_service.dart';
import 'package:bolao_f1/services/ranking_service.dart';
import 'package:bolao_f1/viewmodels/view_model.dart';

class PalpiteNaCorrida {
  const PalpiteNaCorrida({required this.corrida, required this.palpite, required this.pontuacao});

  final Corrida corrida;
  final Palpite palpite;
  final PontuacaoPalpite? pontuacao;
}

class PalpitesMembroViewModel extends ViewModel {
  PalpitesMembroViewModel({
    required this.grupo,
    required this.membro,
    PalpiteService? palpiteService,
    CorridaService? corridaService,
  })  : _palpiteService = palpiteService ?? PalpiteService.instance,
        _corridaService = corridaService ?? CorridaService.instance;

  final Grupo grupo;
  final Membro membro;
  final PalpiteService _palpiteService;
  final CorridaService _corridaService;

  UiState<List<PalpiteNaCorrida>> estadoPalpites = const Loading();
  int totalPontos = 0;
  int totalAcertosExatos = 0;

  bool get souEu => membro.usuarioId == _palpiteService.idUsuarioAtual;

  Future<void> carregar() async {
    if (estadoPalpites is! Success) {
      estadoPalpites = const Loading();
      notify();
    }

    try {
      // A RLS só devolve os palpites já revelados, mais os do próprio usuário (RN-023).
      final palpites = await _palpiteService.buscarPalpitesDaTemporada(
        grupoId: grupo.id,
        temporada: grupo.temporada,
        usuarioId: membro.usuarioId,
      );

      final calendario = await _corridaService.buscarCalendario(grupo.temporada);
      final corridasPorRodada = {for (final corrida in calendario) corrida.rodada: corrida};
      final resultadosPorRodada =
          await _corridaService.buscarResultadosDaTemporada(grupo.temporada);

      final itens = <PalpiteNaCorrida>[];
      for (final palpite in palpites) {
        final corrida = corridasPorRodada[palpite.rodada];
        if (corrida == null) continue;

        final resultado = resultadosPorRodada[palpite.rodada];
        itens.add(PalpiteNaCorrida(
          corrida: corrida,
          palpite: palpite,
          pontuacao: resultado == null
              ? null
              : RankingService.pontuarPalpite(palpite.podio, resultado.siglasDoPodio),
        ));
      }
      itens.sort((primeiro, segundo) => segundo.corrida.rodada.compareTo(primeiro.corrida.rodada));

      totalPontos = itens.fold(0, (total, item) => total + (item.pontuacao?.pontos ?? 0));
      totalAcertosExatos =
          itens.fold(0, (total, item) => total + (item.pontuacao?.acertosExatos ?? 0));
      estadoPalpites = itens.isEmpty ? Empty(_motivoVazio()) : Success(itens);
    } on DataException catch (error) {
      estadoPalpites = Error(error.message);
    }

    notify();
  }

  String _motivoVazio() => souEu
      ? 'Você ainda não palpitou neste grupo.'
      : 'Nenhum palpite revelado ainda. Os palpites aparecem na largada de cada corrida.';
}
