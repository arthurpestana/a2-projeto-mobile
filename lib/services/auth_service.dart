import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bolao_f1/core/data_exception.dart';
import 'package:bolao_f1/models/usuario.dart';

class AuthService {
  AuthService([this._authClient]);

  static final instance = AuthService();

  final GoTrueClient? _authClient;

  GoTrueClient get _auth => _authClient ?? Supabase.instance.client.auth;

  // Mantenha igual ao AndroidManifest.xml e às Redirect URLs do Supabase.
  static const _deepLinkAndroid = 'br.edu.unitins.bolaof1://login-callback/';

  static String get _redirectUrl => kIsWeb ? Uri.base.origin : _deepLinkAndroid;

  Stream<Usuario?> get mudancasDeUsuario =>
      _auth.onAuthStateChange.map((authState) => _paraUsuario(authState.session?.user));

  Usuario? get usuarioAtual => _paraUsuario(_auth.currentUser);

  String get idUsuarioAtual => _auth.currentUser!.id;

  Future<void> entrarComGoogle() async {
    try {
      await _auth.signInWithOAuth(OAuthProvider.google, redirectTo: _redirectUrl);
    } on AuthException catch (error) {
      throw DataException(error.message);
    } catch (_) {
      throw const DataException('Não foi possível abrir o login do Google.');
    }
  }

  Future<void> sair() => _auth.signOut();

  Usuario? _paraUsuario(User? user) {
    if (user == null) return null;

    final metadata = user.userMetadata ?? const {};
    final nomeCompleto = metadata['full_name'] as String?;

    return Usuario(
      id: user.id,
      nome: (nomeCompleto == null || nomeCompleto.isEmpty) ? (user.email ?? 'Piloto') : nomeCompleto,
      email: user.email,
      fotoUrl: metadata['avatar_url'] as String?,
    );
  }
}
