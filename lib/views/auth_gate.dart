import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/models/usuario.dart';
import 'package:bolao_f1/viewmodels/auth_view_model.dart';
import 'package:bolao_f1/views/login_view.dart';
import 'package:bolao_f1/views/principal_view.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, this.authViewModel});

  final AuthViewModel? authViewModel;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final _viewModel = widget.authViewModel ?? AuthViewModel();

  @override
  Widget build(BuildContext context) => StreamBuilder<Usuario?>(
        stream: _viewModel.mudancasDeUsuario,
        initialData: _viewModel.usuarioAtual,
        builder: (context, snapshot) =>
            snapshot.data == null ? const LoginView() : const PrincipalView(),
      );
}
