import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bolao_f1/core/data_exception.dart';

const noConnectionMessage = 'Sem conexão. Verifique a internet.';
const _serverErrorMessage = 'Algo deu errado no servidor. Tente de novo.';

// O Supabase devolve códigos do Postgres (42501 = barrado pela RLS, 23505 = duplicado...); cada
// repository diz o que cada código significa na sua tabela.
Future<T> handleSupabaseErrors<T>(
  Future<T> Function() action, {
  Map<String, String> messagesByCode = const {},
}) async {
  try {
    return await action();
  } on DataException {
    rethrow;
  } on PostgrestException catch (error) {
    throw DataException(messagesByCode[error.code] ?? _serverErrorMessage);
  } on AuthException catch (error) {
    throw DataException(error.message);
  } catch (_) {
    throw const DataException(noConnectionMessage);
  }
}
