import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bolao_f1/services/auth_service.dart';
import 'package:bolao_f1/viewmodels/auth_view_model.dart';
import 'package:bolao_f1/views/abertura_view.dart';
import 'package:bolao_f1/views/login_view.dart';
import 'package:bolao_f1/views/tema.dart';

void main() {
  final authService = AuthService(GoTrueClient(url: 'http://localhost'));
  final authViewModel = AuthViewModel(authService: authService);

  for (final escalaTexto in [1.0, 1.3]) {
    testWidgets('login cabe em 360x640 com fonte $escalaTexto', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(
        theme: criarTema(),
        home: MediaQuery(
          data: MediaQueryData(size: const Size(360, 640), textScaler: TextScaler.linear(escalaTexto)),
          child: const LoginView(),
        ),
      ));

      expect(tester.takeException(), isNull);
      expect(find.text('CONTINUAR COM GOOGLE'), findsOneWidget);
    });
  }

  testWidgets('abertura anima e passa para o login', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: criarTema(), home: AberturaView(authViewModel: authViewModel)),
    );
    expect(tester.takeException(), isNull);

    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('CONTINUAR COM GOOGLE'), findsOneWidget);
  });
}
