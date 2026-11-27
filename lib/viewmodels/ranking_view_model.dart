import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/core/ui_state.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/models/pontuacao.dart';
import 'package:bolao_f1/services/grupo_service.dart';
import 'package:bolao_f1/services/ranking_service.dart';
import 'package:bolao_f1/viewmodels/view_model.dart';

// ADR-006: o ranking é calculado no app, cruzando os palpites com o resultado da Jolpica.
class RankingViewModel extends ViewModel {
  RankingViewModel(
    this.grupo, {
    RankingService? rankingService,
    GrupoService? grupoService,
  })  : _rankingService = rankingService ?? RankingService.instance,
        _grupoService = grupoService ?? GrupoService.instance;

  final Grupo grupo;
  final RankingService _rankingService;
  final GrupoService _grupoService;

  UiState<List<LinhaRanking>> estadoRanking = const Loading();

  String get idUsuarioAtual => _grupoService.idUsuarioAtual;

  Future<void> carregar() async {
    if (estadoRanking is! Success) {
      estadoRanking = const Loading();
      notify();
    }

    try {
      final linhas = await _rankingService.calcularRanking(grupo);
      estadoRanking = linhas.isEmpty
          ? const Empty('O ranking começa quando sair o resultado da primeira corrida com palpites.')
          : Success(linhas);
    } on DataException catch (error) {
      estadoRanking = Error(error.message);
    }

    notify();
  }
}
