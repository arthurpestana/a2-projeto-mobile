import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/core/ui_state.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/services/grupo_service.dart';
import 'package:bolao_f1/viewmodels/view_model.dart';

class GruposViewModel extends ViewModel {
  GruposViewModel({GrupoService? grupoService})
      : _grupoService = grupoService ?? GrupoService.instance;

  final GrupoService _grupoService;

  UiState<List<Grupo>> estadoGrupos = const Loading();

  String get idUsuarioAtual => _grupoService.idUsuarioAtual;

  Future<void> carregar() async {
    if (estadoGrupos is! Success) {
      estadoGrupos = const Loading();
      notify();
    }

    try {
      final grupos = await _grupoService.buscarMeusGrupos();
      estadoGrupos = grupos.isEmpty
          ? const Empty('Você ainda não está em nenhum grupo. Crie um ou entre com um código.')
          : Success(grupos);
    } on DataException catch (error) {
      estadoGrupos = Error(error.message);
    }

    notify();
  }
}
