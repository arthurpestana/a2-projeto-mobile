import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/viewmodels/conta_view_model.dart';
import 'package:bolao_f1/views/grupos_view.dart';
import 'package:bolao_f1/views/inicio_view.dart';
import 'package:bolao_f1/views/pilotos_view.dart';
import 'package:bolao_f1/views/widgets/logotipo.dart';
import 'package:bolao_f1/views/widgets/pessoa_avatar.dart';

class PrincipalView extends StatefulWidget {
  const PrincipalView({super.key});

  @override
  State<PrincipalView> createState() => _PrincipalViewState();
}

class _PrincipalViewState extends State<PrincipalView> {
  late final _contaViewModel = ContaViewModel();

  int _abaAtual = 0;

  void _abrirAba(int indice) => setState(() => _abaAtual = indice);

  @override
  Widget build(BuildContext context) {
    // Cada aba é recriada ao voltar para ela: assim mostra o que mudou nas outras (um grupo novo,
    // um palpite salvo). As APIs externas ficam em cache nos repositories, então volta rápido.
    final telaDaAba = switch (_abaAtual) {
      0 => InicioView(aoAbrirGrupos: () => _abrirAba(1)),
      1 => const GruposView(),
      _ => const PilotosView(),
    };

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        // Abaixo de 120 px de largura o texto da placa some; 24 de altura dá 122.
        title: const Logotipo.horizontal(altura: 24),
        actions: [_MenuConta(viewModel: _contaViewModel), const SizedBox(width: 8)],
      ),
      body: telaDaAba,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _abaAtual,
        onDestinationSelected: _abrirAba,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Grupos',
          ),
          NavigationDestination(
            icon: Icon(Icons.sports_motorsports_outlined),
            selectedIcon: Icon(Icons.sports_motorsports),
            label: 'Pilotos',
          ),
        ],
      ),
    );
  }
}

class _MenuConta extends StatelessWidget {
  const _MenuConta({required this.viewModel});

  final ContaViewModel viewModel;

  Future<void> _confirmarSaida(BuildContext context) async {
    final foiConfirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text('Para voltar, é só entrar com o Google de novo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCELAR'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('SAIR'),
          ),
        ],
      ),
    );

    // O AuthGate troca para o login sozinho quando a sessão acaba.
    if (foiConfirmado ?? false) await viewModel.sair();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopupMenuButton<void>(
      tooltip: 'Conta',
      position: PopupMenuPosition.under,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: PessoaAvatar(nome: viewModel.nome, fotoUrl: viewModel.fotoUrl, tamanho: 32),
      ),
      itemBuilder: (context) => [
        PopupMenuItem<void>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(viewModel.nome, style: theme.textTheme.titleSmall),
              if (viewModel.email != null)
                Text(
                  viewModel.email!,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<void>(
          onTap: () => _confirmarSaida(context),
          child: const Row(
            children: [Icon(Icons.logout), SizedBox(width: 12), Text('Sair')],
          ),
        ),
      ],
    );
  }
}
