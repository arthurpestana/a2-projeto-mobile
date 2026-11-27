import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/core/ui_state.dart';
import 'package:bolao_f1/models/piloto.dart';
import 'package:bolao_f1/services/piloto_service.dart';
import 'package:bolao_f1/viewmodels/view_model.dart';

class PilotosViewModel extends ViewModel {
  PilotosViewModel({PilotoService? pilotoService})
      : _pilotoService = pilotoService ?? PilotoService.instance;

  final PilotoService _pilotoService;

  UiState<List<Piloto>> estadoPilotos = const Loading();

  Future<void> carregar({bool forceRefresh = false}) async {
    if (estadoPilotos is! Success) {
      estadoPilotos = const Loading();
      notify();
    }

    try {
      final pilotos = await _pilotoService.buscarGrid(forceRefresh: forceRefresh);
      estadoPilotos = pilotos.isEmpty
          ? const Empty('O grid desta temporada ainda não foi publicado.')
          : Success(pilotos);
    } on DataException catch (error) {
      estadoPilotos = Error(error.message);
    }

    notify();
  }
}
