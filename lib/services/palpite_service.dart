import 'package:bolao_f1/dtos/palpite_dto.dart';
import 'package:bolao_f1/models/palpite.dart';
import 'package:bolao_f1/repositories/palpite_repository.dart';
import 'package:bolao_f1/services/auth_service.dart';

class PalpiteService {
  PalpiteService({PalpiteRepository? palpiteRepository, AuthService? authService})
      : _palpiteRepository = palpiteRepository ?? PalpiteRepository.instance,
        _authService = authService ?? AuthService.instance;

  static final instance = PalpiteService();

  final PalpiteRepository _palpiteRepository;
  final AuthService _authService;

  String get idUsuarioAtual => _authService.idUsuarioAtual;

  // RN-021; o banco confere de novo com o check em `palpites`.
  String? validarPosicao(List<String?> siglasEscolhidas, int posicao) {
    final sigla = siglasEscolhidas[posicao];
    if (sigla == null) return 'Escolha o piloto.';

    final vezesEscolhido = siglasEscolhidas.where((outraSigla) => outraSigla == sigla).length;
    return vezesEscolhido > 1 ? 'Cada piloto só pode aparecer uma vez.' : null;
  }

  bool isValidPodio(List<String?> siglasEscolhidas) =>
      siglasEscolhidas.length == 3 &&
      [0, 1, 2].every((posicao) => validarPosicao(siglasEscolhidas, posicao) == null);

  Future<Map<String, Palpite>> buscarMeusPalpitesPorGrupo({
    required int temporada,
    required int rodada,
  }) async {
    final palpites = await _palpiteRepository.buscarPalpitesDoUsuario(
      usuarioId: idUsuarioAtual,
      temporada: temporada,
      rodada: rodada,
    );

    return {for (final palpite in palpites) palpite.grupoId: palpite};
  }

  Future<List<Palpite>> buscarPalpitesDaCorrida({
    required String grupoId,
    required int temporada,
    required int rodada,
    String? usuarioId,
    String? siglaPiloto,
  }) =>
      _palpiteRepository.buscarPalpitesDaCorrida(
        grupoId: grupoId,
        temporada: temporada,
        rodada: rodada,
        usuarioId: usuarioId,
        siglaPiloto: siglaPiloto,
      );

  Future<List<Palpite>> buscarPalpitesDaTemporada({
    required String grupoId,
    required int temporada,
    String? usuarioId,
  }) =>
      _palpiteRepository.buscarPalpitesDaTemporada(
        grupoId: grupoId,
        temporada: temporada,
        usuarioId: usuarioId,
      );

  Future<Palpite> criarPalpite({
    required String grupoId,
    required int temporada,
    required int rodada,
    required List<String> podio,
  }) =>
      _palpiteRepository.criarPalpite(SalvarPalpiteDto(
        grupoId: grupoId,
        temporada: temporada,
        rodada: rodada,
        p1: podio[0],
        p2: podio[1],
        p3: podio[2],
      ));

  Future<Palpite> editarPalpite({
    required String palpiteId,
    required String grupoId,
    required int temporada,
    required int rodada,
    required List<String> podio,
  }) =>
      _palpiteRepository.editarPalpite(
        palpiteId,
        SalvarPalpiteDto(
          grupoId: grupoId,
          temporada: temporada,
          rodada: rodada,
          p1: podio[0],
          p2: podio[1],
          p3: podio[2],
        ),
      );

  Future<void> excluirPalpite(String palpiteId) => _palpiteRepository.excluirPalpite(palpiteId);
}
