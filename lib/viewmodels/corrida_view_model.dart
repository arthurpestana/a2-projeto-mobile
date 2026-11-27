import 'package:bolao_f1/models/corrida.dart';
import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/core/ui_state.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/models/palpite.dart';
import 'package:bolao_f1/models/piloto.dart';
import 'package:bolao_f1/models/pontuacao.dart';
import 'package:bolao_f1/models/resultado_corrida.dart';
import 'package:bolao_f1/services/corrida_service.dart';
import 'package:bolao_f1/services/grupo_service.dart';
import 'package:bolao_f1/services/palpite_service.dart';
import 'package:bolao_f1/services/piloto_service.dart';
import 'package:bolao_f1/services/ranking_service.dart';
import 'package:bolao_f1/viewmodels/view_model.dart';

class PalpitePontuado {
  const PalpitePontuado({required this.palpite, required this.pontuacao});

  final Palpite palpite;
  final PontuacaoPalpite? pontuacao;
}

class CorridaViewModel extends ViewModel {
  CorridaViewModel(
    this.corrida, {
    CorridaService? corridaService,
    GrupoService? grupoService,
    PalpiteService? palpiteService,
    PilotoService? pilotoService,
  })  : _corridaService = corridaService ?? CorridaService.instance,
        _grupoService = grupoService ?? GrupoService.instance,
        _palpiteService = palpiteService ?? PalpiteService.instance,
        _pilotoService = pilotoService ?? PilotoService.instance;

  final Corrida corrida;
  final CorridaService _corridaService;
  final GrupoService _grupoService;
  final PalpiteService _palpiteService;
  final PilotoService _pilotoService;

  UiState<ResultadoCorrida> estadoResultado = const Loading();
  UiState<List<Grupo>> estadoGrupos = const Loading();
  UiState<List<PalpitePontuado>> estadoPalpites = const Loading();

  Grupo? grupoEscolhido;
  List<Membro> membros = const [];
  List<Piloto> pilotos = const [];
  String? filtroMembro;
  String? filtroPiloto;

  Map<String, Palpite> _meusPalpitesPorGrupo = const {};

  bool get estaAberta => corrida.estaAbertaEm(DateTime.now());

  String get idUsuarioAtual => _palpiteService.idUsuarioAtual;

  Palpite? get meuPalpite =>
      grupoEscolhido == null ? null : _meusPalpitesPorGrupo[grupoEscolhido!.id];

  bool get temFiltros => filtroMembro != null || filtroPiloto != null;

  Future<void> carregar() async {
    await Future.wait([_carregarResultado(), _carregarPilotos(), _carregarGrupos()]);
  }

  Future<void> _carregarResultado() async {
    // Antes da largada não há resultado: nem pergunta à Jolpica.
    if (estaAberta) {
      estadoResultado = const Empty('A corrida ainda não aconteceu.');
      notify();
      return;
    }

    try {
      final resultado = await _corridaService.buscarResultado(corrida.temporada, corrida.rodada);
      estadoResultado = resultado == null
          ? const Empty('O resultado ainda não foi publicado.')
          : Success(resultado);
    } on DataException catch (error) {
      estadoResultado = Error(error.message);
    }

    notify();

    // Os pontos de cada palpite dependem do resultado.
    if (estadoPalpites is Success) await _carregarPalpites();
  }

  // Sem o grid, os filtros e os nomes usam só as siglas; não é motivo para erro na tela.
  Future<void> _carregarPilotos() async {
    try {
      pilotos = await _pilotoService.buscarGrid();
      notify();
    } on DataException {
      pilotos = const [];
    }
  }

  Future<void> _carregarGrupos() async {
    try {
      final gruposDaTemporada = await _grupoService.buscarMeusGruposDaTemporada(corrida.temporada);
      _meusPalpitesPorGrupo = await _palpiteService.buscarMeusPalpitesPorGrupo(
        temporada: corrida.temporada,
        rodada: corrida.rodada,
      );

      estadoGrupos = gruposDaTemporada.isEmpty
          ? const Empty('Entre num grupo para palpitar e ver os palpites dos amigos.')
          : Success(gruposDaTemporada);

      final idGrupoAnterior = grupoEscolhido?.id;
      grupoEscolhido = gruposDaTemporada.isEmpty
          ? null
          : gruposDaTemporada.firstWhere((grupo) => grupo.id == idGrupoAnterior,
              orElse: () => gruposDaTemporada.first);
    } on DataException catch (error) {
      estadoGrupos = Error(error.message);
    }

    notify();

    if (grupoEscolhido != null) await _carregarDetalhesDoGrupo();
  }

  Future<void> escolherGrupo(Grupo grupo) async {
    if (grupo.id == grupoEscolhido?.id) return;

    grupoEscolhido = grupo;
    filtroMembro = null;
    filtroPiloto = null;
    notify();

    await _carregarDetalhesDoGrupo();
  }

  Future<void> filtrarPorMembro(String? usuarioId) async {
    filtroMembro = usuarioId;
    await _carregarPalpites();
  }

  Future<void> filtrarPorPiloto(String? sigla) async {
    filtroPiloto = sigla;
    await _carregarPalpites();
  }

  Future<void> _carregarDetalhesDoGrupo() async {
    final grupo = grupoEscolhido;
    if (grupo == null) return;

    try {
      membros = await _grupoService.buscarMembros(grupo.id);
    } on DataException {
      membros = const [];
    }

    await _carregarPalpites();
  }

  Future<void> _carregarPalpites() async {
    final grupo = grupoEscolhido;
    if (grupo == null) return;

    estadoPalpites = const Loading();
    notify();

    try {
      final palpites = await _palpiteService.buscarPalpitesDaCorrida(
        grupoId: grupo.id,
        temporada: corrida.temporada,
        rodada: corrida.rodada,
        usuarioId: filtroMembro,
        siglaPiloto: filtroPiloto,
      );

      final resultado = estadoResultado;
      final podioOficial =
          resultado is Success<ResultadoCorrida> ? resultado.data.siglasDoPodio : null;

      estadoPalpites = palpites.isEmpty
          ? Empty(_motivoSemPalpites())
          : Success([
              for (final palpite in palpites)
                PalpitePontuado(
                  palpite: palpite,
                  pontuacao: podioOficial == null
                      ? null
                      : RankingService.pontuarPalpite(palpite.podio, podioOficial),
                ),
            ]);
    } on DataException catch (error) {
      estadoPalpites = Error(error.message);
    }

    notify();
  }

  String _motivoSemPalpites() {
    if (temFiltros) return 'Nenhum palpite com esses filtros.';
    if (estaAberta) return 'Você ainda não palpitou neste grupo.';
    return 'Ninguém do grupo palpitou nesta corrida.';
  }

  String nomeDoPiloto(String sigla) {
    for (final piloto in pilotos) {
      if (piloto.sigla == sigla) return piloto.nomeCompleto;
    }

    return sigla;
  }
}
