import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bolao_f1/dtos/grupo_dto.dart';
import 'package:bolao_f1/dtos/membro_dto.dart';
import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/core/supabase_error_handler.dart';

class GrupoRepository {
  GrupoRepository({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  static final instance = GrupoRepository();

  final SupabaseClient _supabaseClient;

  // A RLS já devolve só os grupos de que o usuário é membro (RN-012).
  Future<List<Grupo>> buscarMeusGrupos() => handleSupabaseErrors(() async {
        final rows =
            await _supabaseClient.from('grupos').select('*, membros(count)').order('nome');

        return [for (final row in rows) GrupoDto.fromMap(row).toModel()];
      });

  Future<Grupo> criarGrupo({required String nome, required int temporada}) =>
      handleSupabaseErrors(
        () async {
          final row = await _supabaseClient
              .rpc('criar_grupo', params: {'p_nome': nome.trim(), 'p_temporada': temporada});

          return GrupoDto.fromMap(row as Map<String, dynamic>).toModel();
        },
        messagesByCode: {'23514': 'O nome precisa ter entre 3 e 40 caracteres.'},
      );

  Future<Grupo> entrarNoGrupo(String codigo) => handleSupabaseErrors(
        () async {
          final row = await _supabaseClient
              .rpc('entrar_no_grupo', params: {'p_codigo': codigo.trim().toUpperCase()});

          return GrupoDto.fromMap(row as Map<String, dynamic>).toModel();
        },
        messagesByCode: {'P0002': 'Código de convite inválido.'},
      );

  Future<List<Membro>> buscarMembros(String grupoId) => handleSupabaseErrors(() async {
        final rows = await _supabaseClient
            .from('membros')
            .select('entrou_em, perfis(id, nome, foto_url)')
            .eq('grupo_id', grupoId)
            .order('entrou_em');

        return [for (final row in rows) MembroDto.fromMap(row).toModel()];
      });

  // `update` e `delete` barrados pela RLS não dão erro, voltam vazios: por isso o `.select()` no fim.
  Future<void> renomearGrupo(String grupoId, String nome) => handleSupabaseErrors(
        () async {
          final rows = await _supabaseClient
              .from('grupos')
              .update({'nome': nome.trim()})
              .eq('id', grupoId)
              .select('id');

          if (rows.isEmpty) throw const DataException('Só o dono pode renomear o grupo.');
        },
        messagesByCode: {'23514': 'O nome precisa ter entre 3 e 40 caracteres.'},
      );

  Future<void> excluirGrupo(String grupoId) => handleSupabaseErrors(() async {
        final rows =
            await _supabaseClient.from('grupos').delete().eq('id', grupoId).select('id');
        if (rows.isEmpty) throw const DataException('Só o dono pode excluir o grupo.');
      });

  Future<void> sairDoGrupo(String grupoId, String usuarioId) => handleSupabaseErrors(() async {
        final rows = await _supabaseClient
            .from('membros')
            .delete()
            .eq('grupo_id', grupoId)
            .eq('user_id', usuarioId)
            .select('user_id');

        if (rows.isEmpty) throw const DataException('O dono não pode sair. Exclua o grupo.');
      });

  Future<void> removerMembro(String grupoId, String usuarioId) => handleSupabaseErrors(() async {
        final rows = await _supabaseClient
            .from('membros')
            .delete()
            .eq('grupo_id', grupoId)
            .eq('user_id', usuarioId)
            .select('user_id');

        if (rows.isEmpty) throw const DataException('Só o dono pode remover membros.');
      });
}
