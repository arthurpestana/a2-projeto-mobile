import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bolao_f1/dtos/palpite_dto.dart';
import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/models/palpite.dart';
import 'package:bolao_f1/core/supabase_error_handler.dart';

const _mensagemEncerrado = 'Os palpites desta corrida estão encerrados.';

class PalpiteRepository {
  PalpiteRepository({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  static final instance = PalpiteRepository();

  final SupabaseClient _supabaseClient;

  static const _comAutor = '*, perfis(nome, foto_url)';

  // RN-022, RN-020 e RN-021 garantidos pelo banco; aqui só a mensagem de cada recusa.
  static const _errosDeGravacao = {
    '42501': _mensagemEncerrado,
    '23505': 'Você já tem um palpite nesta corrida neste grupo.',
    '23514': 'Cada piloto só pode aparecer uma vez.',
    '23503': 'Esta corrida ainda não está liberada para palpites.',
  };

  Future<List<Palpite>> buscarPalpitesDoUsuario({
    required String usuarioId,
    required int temporada,
    required int rodada,
  }) =>
      handleSupabaseErrors(() async {
        final rows = await _supabaseClient
            .from('palpites')
            .select(_comAutor)
            .eq('user_id', usuarioId)
            .eq('temporada', temporada)
            .eq('rodada', rodada);

        return [for (final row in rows) PalpiteDto.fromMap(row).toModel()];
      });

  // RN-050: os filtros vão na query ao supabaseClient, não na lista já carregada. Antes da largada a
  // RLS só devolve o palpite do próprio usuário (RN-023).
  Future<List<Palpite>> buscarPalpitesDaCorrida({
    required String grupoId,
    required int temporada,
    required int rodada,
    String? usuarioId,
    String? siglaPiloto,
  }) =>
      handleSupabaseErrors(() async {
        var query = _supabaseClient
            .from('palpites')
            .select(_comAutor)
            .eq('grupo_id', grupoId)
            .eq('temporada', temporada)
            .eq('rodada', rodada);

        if (usuarioId != null) query = query.eq('user_id', usuarioId);
        if (siglaPiloto != null) {
          query = query.or('p1.eq.$siglaPiloto,p2.eq.$siglaPiloto,p3.eq.$siglaPiloto');
        }

        final rows = await query.order('criado_em');
        return [for (final row in rows) PalpiteDto.fromMap(row).toModel()];
      });

  // Com `usuarioId`, só os palpites daquele membro; a RLS continua escondendo os ainda não revelados.
  Future<List<Palpite>> buscarPalpitesDaTemporada({
    required String grupoId,
    required int temporada,
    String? usuarioId,
  }) =>
      handleSupabaseErrors(() async {
        var query = _supabaseClient
            .from('palpites')
            .select('id, grupo_id, user_id, temporada, rodada, p1, p2, p3')
            .eq('grupo_id', grupoId)
            .eq('temporada', temporada);

        if (usuarioId != null) query = query.eq('user_id', usuarioId);

        final rows = await query;
        return [for (final row in rows) PalpiteDto.fromMap(row).toModel()];
      });

  Future<Palpite> criarPalpite(SalvarPalpiteDto payload) => handleSupabaseErrors(
        () async {
          final row = await _supabaseClient
              .from('palpites')
              .insert(payload.toMap())
              .select(_comAutor)
              .single();

          return PalpiteDto.fromMap(row).toModel();
        },
        messagesByCode: _errosDeGravacao,
      );

  // `update` e `delete` barrados pela RLS voltam vazios em vez de dar erro.
  Future<Palpite> editarPalpite(String palpiteId, SalvarPalpiteDto payload) =>
      handleSupabaseErrors(
        () async {
          final rows = await _supabaseClient
              .from('palpites')
              .update(payload.toUpdateMap())
              .eq('id', palpiteId)
              .select(_comAutor);

          if (rows.isEmpty) throw const DataException(_mensagemEncerrado);
          return PalpiteDto.fromMap(rows.first).toModel();
        },
        messagesByCode: _errosDeGravacao,
      );

  Future<void> excluirPalpite(String palpiteId) => handleSupabaseErrors(() async {
        final rows =
            await _supabaseClient.from('palpites').delete().eq('id', palpiteId).select('id');
        if (rows.isEmpty) throw const DataException(_mensagemEncerrado);
      });
}
