import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/viewmodels/login_view_model.dart';
import 'package:bolao_f1/views/widgets/logotipo.dart';
import 'package:bolao_f1/views/widgets/podio_ilustracao.dart';

// Login e cadastro são a mesma ação: o Google cria a conta no primeiro acesso.
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  late final _viewModel = LoginViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final corSecundaria = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            // Ocupa a tela toda e só rola quando o conteúdo não cabe (celular pequeno, fonte grande).
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: ListenableBuilder(
                      listenable: _viewModel,
                      builder: (context, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Logotipo.horizontal(altura: 24),
                          ),
                          const Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(child: PodioIlustracao()),
                            ),
                          ),

                          Text(
                            'APOSTE O PÓDIO COM OS AMIGOS',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Palpite em quem chega em 1º, 2º e 3º em cada GP. Os palpites aparecem '
                            'na largada e o ranking soma os pontos sozinho.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(color: corSecundaria),
                          ),

                          const SizedBox(height: 32),
                          FilledButton.icon(
                            onPressed: _viewModel.isLoading ? null : _viewModel.entrarComGoogle,
                            icon: _viewModel.isLoading
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.login),
                            label: const Text('CONTINUAR COM GOOGLE'),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Primeira vez? Sua conta é criada no primeiro acesso.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(color: corSecundaria),
                          ),

                          if (_viewModel.mensagemErro != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              _viewModel.mensagemErro!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: theme.colorScheme.error),
                            ),
                          ],

                          const SizedBox(height: 24),
                          Text(
                            'Do Google, o Box Box usa só o seu nome, e-mail e foto.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(color: corSecundaria),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
