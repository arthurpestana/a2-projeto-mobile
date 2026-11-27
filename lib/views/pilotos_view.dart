import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/models/corrida.dart';
import 'package:bolao_f1/models/piloto.dart';
import 'package:bolao_f1/viewmodels/pilotos_view_model.dart';
import 'package:bolao_f1/views/widgets/cartao_destaque.dart';
import 'package:bolao_f1/views/widgets/estado_view.dart';
import 'package:bolao_f1/views/widgets/piloto_avatar.dart';
import 'package:bolao_f1/views/widgets/titulo_secao.dart';

class PilotosView extends StatefulWidget {
  const PilotosView({super.key});

  @override
  State<PilotosView> createState() => _PilotosViewState();
}

class _PilotosViewState extends State<PilotosView> {
  late final _viewModel = PilotosViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.carregar();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => RefreshIndicator(
        onRefresh: () => _viewModel.carregar(forceRefresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TituloSecao('GRID ${Corrida.temporadaAtual}'),
            EstadoView(
              estado: _viewModel.estadoPilotos,
              onRetry: _viewModel.carregar,
              builder: (pilotos) => Column(
                children: [
                  for (final piloto in pilotos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _PilotoCard(piloto: piloto),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PilotoCard extends StatelessWidget {
  const _PilotoCard({required this.piloto});

  final Piloto piloto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final corSecundaria = theme.colorScheme.onSurfaceVariant;

    return CartaoDestaque(
      corDestaque: corDaEquipe(piloto),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          PilotoAvatar(piloto: piloto, tamanho: 52),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(piloto.nomeCompleto, style: theme.textTheme.titleMedium),
                Text(
                  piloto.equipe,
                  style: theme.textTheme.bodyMedium?.copyWith(color: corSecundaria),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(piloto.sigla, style: theme.textTheme.labelLarge),
              if (piloto.numero != null)
                Text(
                  '#${piloto.numero}',
                  style: theme.textTheme.bodySmall?.copyWith(color: corSecundaria),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
