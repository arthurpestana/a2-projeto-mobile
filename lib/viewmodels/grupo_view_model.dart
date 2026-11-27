import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/core/ui_state.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/services/grupo_service.dart';
import 'package:bolao_f1/viewmodels/view_model.dart';

class GrupoViewModel extends ViewModel {
  GrupoViewModel(this.grupo, {GrupoService? grupoService})
      : _grupoService = grupoService ?? GrupoService.instance;

  final GrupoService _grupoService;

  Grupo grupo;
  UiState<List<Membro>> estadoMembros = const Loading();
  bool isBusy = false;

  // Erro da última ação (renomear, excluir, sair, remover); a View mostra num SnackBar.
  String? mensagemErroAcao;

  String get idUsuarioAtual => _grupoService.idUsuarioAtual;

  bool get souDono => _grupoService.isOwner(grupo);

  Future<void> carregarMembros() async {
    if (estadoMembros is! Success) {
      estadoMembros = const Loading();
      notify();
    }

    try {
      final membros = await _grupoService.buscarMembros(grupo.id);
      estadoMembros = Success(membros);
    } on DataException catch (error) {
      estadoMembros = Error(error.message);
    }

    notify();
  }

  String? validarNome(String? valor) => _grupoService.validarNome(valor);

  Future<bool> renomear(String nome) => _executarAcao(() async {
        await _grupoService.renomearGrupo(grupo.id, nome);
        grupo = grupo.copyWith(nome: nome.trim());
      });

  Future<bool> excluirGrupo() => _executarAcao(() => _grupoService.excluirGrupo(grupo.id));

  Future<bool> sairDoGrupo() => _executarAcao(() => _grupoService.sairDoGrupo(grupo.id));

  Future<bool> removerMembro(Membro membro) => _executarAcao(() async {
        await _grupoService.removerMembro(grupo.id, membro.usuarioId);
        await carregarMembros();
      });

  Future<bool> _executarAcao(Future<void> Function() acao) async {
    isBusy = true;
    mensagemErroAcao = null;
    notify();

    try {
      await acao();
      return true;
    } on DataException catch (error) {
      mensagemErroAcao = error.message;
      return false;
    } finally {
      isBusy = false;
      notify();
    }
  }
}
