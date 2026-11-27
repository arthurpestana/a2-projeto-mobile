import 'package:bolao_f1/models/corrida.dart';
import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/core/ui_state.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/models/palpite.dart';
import 'package:bolao_f1/models/piloto.dart';
import 'package:bolao_f1/services/palpite_service.dart';
import 'package:bolao_f1/services/piloto_service.dart';
import 'package:bolao_f1/viewmodels/view_model.dart';

class PalpiteFormViewModel extends ViewModel {
  PalpiteFormViewModel({
    required this.corrida,
    required this.grupo,
    this.palpiteExistente,
    PilotoService? pilotoService,
    PalpiteService? palpiteService,
  })  : _pilotoService = pilotoService ?? PilotoService.instance,
        _palpiteService = palpiteService ?? PalpiteService.instance,
        siglasEscolhidas = List<String?>.of(palpiteExistente?.podio ?? const [null, null, null]);

  final Corrida corrida;
  final Grupo grupo;
  final Palpite? palpiteExistente;
  final PilotoService _pilotoService;
  final PalpiteService _palpiteService;

  // Sigla escolhida para 1º, 2º e 3º.
  final List<String?> siglasEscolhidas;

  UiState<List<Piloto>> estadoPilotos = const Loading();
  bool isSaving = false;
  bool foiSalvo = false;
  bool foiExcluido = false;
  String? mensagemErro;

  bool get isEditing => palpiteExistente != null;

  // A tela só espelha o prazo; quem recusa de fato é a RLS (RN-022).
  bool get estaAberta => corrida.estaAbertaEm(DateTime.now());

  Future<void> carregarPilotos() async {
    estadoPilotos = const Loading();
    notify();

    try {
      final pilotos = await _pilotoService.buscarGrid();
      estadoPilotos = pilotos.isEmpty
          ? const Empty('O grid desta temporada ainda não foi publicado.')
          : Success(pilotos);
    } on DataException catch (error) {
      estadoPilotos = Error(error.message);
    }

    notify();
  }

  void escolherPiloto(int posicao, String? sigla) {
    siglasEscolhidas[posicao] = sigla;
    mensagemErro = null;
    notify();
  }

  String? validarPosicao(int posicao) => _palpiteService.validarPosicao(siglasEscolhidas, posicao);

  bool get isValid => _palpiteService.isValidPodio(siglasEscolhidas);

  Future<void> salvar() async {
    if (!isValid || isSaving) return;

    isSaving = true;
    mensagemErro = null;
    notify();

    try {
      final podio = [for (final sigla in siglasEscolhidas) sigla!];
      final existente = palpiteExistente;

      if (existente == null) {
        await _palpiteService.criarPalpite(
          grupoId: grupo.id,
          temporada: corrida.temporada,
          rodada: corrida.rodada,
          podio: podio,
        );
      } else {
        await _palpiteService.editarPalpite(
          palpiteId: existente.id,
          grupoId: grupo.id,
          temporada: corrida.temporada,
          rodada: corrida.rodada,
          podio: podio,
        );
      }

      foiSalvo = true;
    } on DataException catch (error) {
      mensagemErro = error.message;
    } finally {
      isSaving = false;
      notify();
    }
  }

  Future<void> excluir() async {
    final existente = palpiteExistente;
    if (existente == null || isSaving) return;

    isSaving = true;
    mensagemErro = null;
    notify();

    try {
      await _palpiteService.excluirPalpite(existente.id);
      foiExcluido = true;
    } on DataException catch (error) {
      mensagemErro = error.message;
    } finally {
      isSaving = false;
      notify();
    }
  }
}
