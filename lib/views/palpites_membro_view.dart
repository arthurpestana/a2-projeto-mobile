import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/models/corrida.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/viewmodels/palpites_membro_view_model.dart';
import 'package:bolao_f1/views/corrida_view.dart';
import 'package:bolao_f1/core/formatters.dart';
import 'package:bolao_f1/views/tema.dart';
import 'package:bolao_f1/views/widgets/pessoa_avatar.dart';
import 'package:bolao_f1/views/widgets/podio_siglas.dart';
import 'package:bolao_f1/views/widgets/titulo_secao.dart';
import 'package:bolao_f1/views/widgets/estado_view.dart';

class PalpitesMembroView extends StatefulWidget {
  const PalpitesMembroView({super.key, required this.grupo, required this.membro});

  final Grupo grupo;
  final Membro membro;

  @override
  State<PalpitesMembroView> createState() => _PalpitesMembroViewState();
}

class _PalpitesMembroViewState extends State<PalpitesMembroView> {
  late final _viewModel = PalpitesMembroViewModel(grupo: widget.grupo, membro: widget.membro);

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

  Future<void> _abrirCorrida(Corrida corrida) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (context) => CorridaView(corrida: corrida)));
    await _viewModel.carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PALPITES')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => RefreshIndicator(
          onRefresh: _viewModel.carregar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _CabecalhoMembro(viewModel: _viewModel),
              const SizedBox(height: 32),
              TituloSecao('TEMPORADA ${widget.grupo.temporada}'),
              EstadoView(
                estado: _viewModel.estadoPalpites,
                onRetry: _viewModel.carregar,
                builder: (palpitesNasCorridas) => Column(
                  children: [
                    for (final palpiteNaCorrida in palpitesNasCorridas)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _PalpiteNaCorridaCard(
                          palpiteNaCorrida: palpiteNaCorrida,
                          onTap: () => _abrirCorrida(palpiteNaCorrida.corrida),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CabecalhoMembro extends StatelessWidget {
  const _CabecalhoMembro({required this.viewModel});

  final PalpitesMembroViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final membro = viewModel.membro;
    final estiloSecundario =
        theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final textoAcertosExatos = viewModel.totalAcertosExatos == 1
        ? '1 acerto exato'
        : '${viewModel.totalAcertosExatos} acertos exatos';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            PessoaAvatar(nome: membro.nome, fotoUrl: membro.fotoUrl, tamanho: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(viewModel.souEu ? '${membro.nome} (você)' : membro.nome,
                      style: theme.textTheme.titleLarge),
                  Text(viewModel.grupo.nome, style: estiloSecundario),
                  Text(textoAcertosExatos, style: estiloSecundario),
                ],
              ),
            ),
            Column(
              children: [
                Text('${viewModel.totalPontos}', style: theme.textTheme.headlineSmall),
                Text('PTS', style: theme.textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PalpiteNaCorridaCard extends StatelessWidget {
  const _PalpiteNaCorridaCard({required this.palpiteNaCorrida, required this.onTap});

  final PalpiteNaCorrida palpiteNaCorrida;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final corSecundaria = theme.colorScheme.onSurfaceVariant;
    final corrida = palpiteNaCorrida.corrida;
    final pontuacao = palpiteNaCorrida.pontuacao;
    final estaAberta = corrida.estaAbertaEm(DateTime.now());

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RODADA ${corrida.rodada} · ${formatShortDate(corrida.largadaEm).toUpperCase()}',
                      style: theme.textTheme.labelSmall?.copyWith(color: corSecundaria),
                    ),
                    const SizedBox(height: 2),
                    Text(corrida.nome, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    PodioSiglas(siglas: palpiteNaCorrida.palpite.podio),
                    if (estaAberta) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Só você vê até a largada.',
                        style: theme.textTheme.bodySmall?.copyWith(color: corSecundaria),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (pontuacao != null)
                Column(
                  children: [
                    Text(
                      '${pontuacao.pontos}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: pontuacao.pontos > 0 ? Cores.texto : Cores.textoSecundario,
                      ),
                    ),
                    Text('PTS', style: theme.textTheme.labelSmall),
                  ],
                )
              else
                Text(
                  estaAberta ? 'ABERTO' : 'SEM\nRESULTADO',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: estaAberta ? Cores.aberto : corSecundaria),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
