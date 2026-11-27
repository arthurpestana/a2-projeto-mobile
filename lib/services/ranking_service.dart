import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/models/palpite.dart';
import 'package:bolao_f1/models/pontuacao.dart';
import 'package:bolao_f1/services/corrida_service.dart';
import 'package:bolao_f1/services/grupo_service.dart';
import 'package:bolao_f1/services/palpite_service.dart';

// RN-030 [PROPOSTA]: valores a fechar com o grupo até 28/11.
const pontosAcertoExato = 5;
const pontosAcertoPodio = 2;

class RankingService {
  RankingService({
    GrupoService? grupoService,
    PalpiteService? palpiteService,
    CorridaService? corridaService,
  })  : _grupoService = grupoService ?? GrupoService.instance,
        _palpiteService = palpiteService ?? PalpiteService.instance,
        _corridaService = corridaService ?? CorridaService.instance;

  static final instance = RankingService();

  final GrupoService _grupoService;
  final PalpiteService _palpiteService;
  final CorridaService _corridaService;

  // Palpite ausente vale zero, não é erro (RN-033).
  static PontuacaoPalpite pontuarPalpite(List<String>? podioApostado, List<String> podioOficial) {
    if (podioApostado == null) return PontuacaoPalpite.zero;

    var pontos = 0;
    var acertosExatos = 0;
    for (var posicao = 0; posicao < podioApostado.length; posicao++) {
      final siglaPiloto = podioApostado[posicao];

      if (posicao < podioOficial.length && podioOficial[posicao] == siglaPiloto) {
        pontos += pontosAcertoExato;
        acertosExatos++;
      } else if (podioOficial.contains(siglaPiloto)) {
        pontos += pontosAcertoPodio;
      }
    }

    return PontuacaoPalpite(pontos: pontos, acertosExatos: acertosExatos);
  }

  // RN-031 e RN-032: só pontua rodada com resultado; desempate por acertos exatos e, persistindo,
  // os empatados dividem a posição (1, 1, 3).
  static List<LinhaRanking> montarRanking({
    required List<Membro> membros,
    required List<Palpite> palpites,
    required Map<int, List<String>> podiosOficiaisPorRodada,
  }) {
    final pontosPorUsuario = <String, int>{};
    final acertosExatosPorUsuario = <String, int>{};
    for (final palpite in palpites) {
      final podioOficial = podiosOficiaisPorRodada[palpite.rodada];
      if (podioOficial == null) continue;

      final pontuacao = pontuarPalpite(palpite.podio, podioOficial);
      pontosPorUsuario.update(palpite.usuarioId, (total) => total + pontuacao.pontos,
          ifAbsent: () => pontuacao.pontos);
      acertosExatosPorUsuario.update(palpite.usuarioId, (total) => total + pontuacao.acertosExatos,
          ifAbsent: () => pontuacao.acertosExatos);
    }

    final membrosOrdenados = [...membros]..sort((primeiro, segundo) {
        final porPontos = (pontosPorUsuario[segundo.usuarioId] ?? 0)
            .compareTo(pontosPorUsuario[primeiro.usuarioId] ?? 0);
        if (porPontos != 0) return porPontos;

        final porAcertosExatos = (acertosExatosPorUsuario[segundo.usuarioId] ?? 0)
            .compareTo(acertosExatosPorUsuario[primeiro.usuarioId] ?? 0);
        if (porAcertosExatos != 0) return porAcertosExatos;

        return primeiro.nome.compareTo(segundo.nome);
      });

    final linhas = <LinhaRanking>[];
    for (var indice = 0; indice < membrosOrdenados.length; indice++) {
      final membro = membrosOrdenados[indice];
      final pontos = pontosPorUsuario[membro.usuarioId] ?? 0;
      final acertosExatos = acertosExatosPorUsuario[membro.usuarioId] ?? 0;

      final anterior = linhas.isEmpty ? null : linhas.last;
      final estaEmpatado =
          anterior != null && anterior.pontos == pontos && anterior.acertosExatos == acertosExatos;

      linhas.add(LinhaRanking(
        membro: membro,
        posicao: estaEmpatado ? anterior.posicao : indice + 1,
        pontos: pontos,
        acertosExatos: acertosExatos,
      ));
    }

    return linhas;
  }

  Future<List<LinhaRanking>> calcularRanking(Grupo grupo) async {
    final membros = await _grupoService.buscarMembros(grupo.id);

    // A RLS só devolve os palpites já revelados (e os do próprio usuário): RN-023.
    final palpites = await _palpiteService.buscarPalpitesDaTemporada(
      grupoId: grupo.id,
      temporada: grupo.temporada,
    );

    final rodadas = {for (final palpite in palpites) palpite.rodada};
    final resultadosPorRodada =
        await _corridaService.buscarResultadosDaTemporada(grupo.temporada);

    final podiosOficiaisPorRodada = <int, List<String>>{};
    for (final rodada in rodadas) {
      final resultado = resultadosPorRodada[rodada];
      if (resultado != null) podiosOficiaisPorRodada[rodada] = resultado.siglasDoPodio;
    }

    if (podiosOficiaisPorRodada.isEmpty) return const [];

    return montarRanking(
      membros: membros,
      palpites: palpites,
      podiosOficiaisPorRodada: podiosOficiaisPorRodada,
    );
  }
}
