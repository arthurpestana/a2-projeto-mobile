import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bolao_f1/dtos/prazo_corrida_dto.dart';
import 'package:bolao_f1/core/supabase_error_handler.dart';

class CorridaRepository {
  CorridaRepository({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  static final instance = CorridaRepository();

  final SupabaseClient _supabaseClient;

  // ADR-003: o prazo que vale é o de `corridas`, o mesmo que a RLS lê.
  Future<Map<int, DateTime>> buscarPrazos(int temporada) => handleSupabaseErrors(() async {
        final rows = await _supabaseClient
            .from('corridas')
            .select('rodada, largada_em')
            .eq('temporada', temporada);

        final prazos = <int, DateTime>{};
        for (final row in rows) {
          final dto = PrazoCorridaDto.fromMap(row);
          prazos[dto.rodada] = dto.largadaEm;
        }

        return prazos;
      });
}
