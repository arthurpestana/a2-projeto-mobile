import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bolao_f1/views/abertura_view.dart';
import 'package:bolao_f1/views/tema.dart';

const _urlDoSupabase = String.fromEnvironment('SUPABASE_URL');
const _chavePublicaDoSupabase = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

// Para testar: com --dart-define=IGNORE_REDUCED_MOTION=true o app anima mesmo com "remover animações" ligado.
const _ignorarMovimentoReduzido = bool.fromEnvironment('IGNORE_REDUCED_MOTION');

Future<void> main() async {
  if (_urlDoSupabase.isEmpty || _chavePublicaDoSupabase.isEmpty) {
    throw StateError('Faltou --dart-define-from-file=env.json (veja o README).');
  }

  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: _urlDoSupabase, publishableKey: _chavePublicaDoSupabase);

  runApp(const BoxBoxApp());
}

class BoxBoxApp extends StatelessWidget {
  const BoxBoxApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Box Box',
        theme: criarTema(),
        builder: _ignorarMovimentoReduzido
            ? (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(disableAnimations: false),
                  child: child!,
                )
            : null,
        home: const AberturaView(),
      );
}
