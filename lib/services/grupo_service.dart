import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/repositories/grupo_repository.dart';
import 'package:bolao_f1/services/auth_service.dart';

class GrupoService {
  GrupoService({GrupoRepository? grupoRepository, AuthService? authService})
      : _grupoRepository = grupoRepository ?? GrupoRepository.instance,
        _authService = authService ?? AuthService.instance;

  static final instance = GrupoService();

  final GrupoRepository _grupoRepository;
  final AuthService _authService;

  // O código nasce de um md5 em maiúsculas: só números e letras de A a F.
  static final _formatoCodigoConvite = RegExp(r'^[0-9A-F]{6}$');

  String get idUsuarioAtual => _authService.idUsuarioAtual;

  bool isOwner(Grupo grupo) => grupo.donoId == idUsuarioAtual;

  // RN-010; o banco confere de novo com o check em `grupos.nome`.
  String? validarNome(String? valor) {
    final nome = valor?.trim() ?? '';
    return nome.length < 3 || nome.length > 40
        ? 'O nome precisa ter entre 3 e 40 caracteres.'
        : null;
  }

  // RN-011.
  String? validarCodigoConvite(String? valor) {
    final codigo = valor?.trim().toUpperCase() ?? '';
    return _formatoCodigoConvite.hasMatch(codigo)
        ? null
        : 'O código tem 6 caracteres: números e letras de A a F.';
  }

  Future<List<Grupo>> buscarMeusGrupos() => _grupoRepository.buscarMeusGrupos();

  Future<List<Grupo>> buscarMeusGruposDaTemporada(int temporada) async {
    final grupos = await _grupoRepository.buscarMeusGrupos();
    return [
      for (final grupo in grupos)
        if (grupo.temporada == temporada) grupo,
    ];
  }

  Future<Grupo> criarGrupo({required String nome, required int temporada}) =>
      _grupoRepository.criarGrupo(nome: nome, temporada: temporada);

  Future<Grupo> entrarNoGrupo(String codigo) => _grupoRepository.entrarNoGrupo(codigo);

  Future<List<Membro>> buscarMembros(String grupoId) => _grupoRepository.buscarMembros(grupoId);

  Future<void> renomearGrupo(String grupoId, String nome) =>
      _grupoRepository.renomearGrupo(grupoId, nome);

  Future<void> excluirGrupo(String grupoId) => _grupoRepository.excluirGrupo(grupoId);

  Future<void> sairDoGrupo(String grupoId) =>
      _grupoRepository.sairDoGrupo(grupoId, idUsuarioAtual);

  Future<void> removerMembro(String grupoId, String usuarioId) =>
      _grupoRepository.removerMembro(grupoId, usuarioId);
}
