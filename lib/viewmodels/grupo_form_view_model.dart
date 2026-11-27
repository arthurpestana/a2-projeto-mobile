import 'package:bolao_f1/models/corrida.dart';
import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/services/grupo_service.dart';
import 'package:bolao_f1/viewmodels/view_model.dart';

enum ModoFormGrupo { criar, entrar }

class GrupoFormViewModel extends ViewModel {
  GrupoFormViewModel(this.modo, {GrupoService? grupoService})
      : _grupoService = grupoService ?? GrupoService.instance;

  final ModoFormGrupo modo;
  final GrupoService _grupoService;

  bool isSaving = false;
  String? mensagemErro;

  // O grupo criado ou encontrado; a View fecha o formulário quando ele aparece.
  Grupo? grupoSalvo;

  String? validar(String? valor) => modo == ModoFormGrupo.criar
      ? _grupoService.validarNome(valor)
      : _grupoService.validarCodigoConvite(valor);

  Future<void> enviar(String valor) async {
    if (validar(valor) != null || isSaving) return;

    isSaving = true;
    mensagemErro = null;
    notify();

    try {
      grupoSalvo = modo == ModoFormGrupo.criar
          ? await _grupoService.criarGrupo(nome: valor, temporada: Corrida.temporadaAtual)
          : await _grupoService.entrarNoGrupo(valor);
    } on DataException catch (error) {
      mensagemErro = error.message;
    } finally {
      isSaving = false;
      notify();
    }
  }
}
