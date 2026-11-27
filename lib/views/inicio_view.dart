import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/models/corrida.dart';
import 'package:bolao_f1/core/ui_state.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/models/palpite.dart';
import 'package:bolao_f1/viewmodels/inicio_view_model.dart';
import 'package:bolao_f1/views/corrida_view.dart';
import 'package:bolao_f1/core/formatters.dart';
import 'package:bolao_f1/views/palpite_form_view.dart';
import 'package:bolao_f1/views/tema.dart';
import 'package:bolao_f1/views/widgets/cartao_destaque.dart';
import 'package:bolao_f1/views/widgets/contagem_regressiva.dart';
import 'package:bolao_f1/views/widgets/estado_view.dart';
import 'package:bolao_f1/views/widgets/podio_siglas.dart';
import 'package:bolao_f1/views/widgets/situacao_corrida_chip.dart';
import 'package:bolao_f1/views/widgets/titulo_secao.dart';

class InicioView extends StatefulWidget {
  const InicioView({super.key, required this.aoAbrirGrupos});

  final VoidCallback aoAbrirGrupos;

  @override
  State<InicioView> createState() => _InicioViewState();
}

class _InicioViewState extends State<InicioView> {
  late final _viewModel = InicioViewModel();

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

  Future<void> _abrirFormPalpite(Corrida corrida, Grupo grupo, Palpite? palpite) async {
    final mudou = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (context) =>
          PalpiteFormView(corrida: corrida, grupo: grupo, palpiteExistente: palpite),
    ));

    if (mudou ?? false) await _viewModel.carregarPalpites();
  }

  Future<void> _abrirCorrida(Corrida corrida) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (context) => CorridaView(corrida: corrida)));
    await _viewModel.carregarPalpites();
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
            EstadoView(
              estado: _viewModel.estadoCalendario,
              onRetry: _viewModel.carregar,
              builder: (corridas) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const TituloSecao('PRÓXIMA CORRIDA'),
                  _viewModel.proximaCorrida == null
                      ? _TemporadaEncerradaCard(temporada: _viewModel.temporada)
                      : _ProximaCorridaCard(
                          corrida: _viewModel.proximaCorrida!,
                          estadoPalpites: _viewModel.estadoPalpites,
                          onRetry: _viewModel.carregarPalpites,
                          aoAbrirGrupos: widget.aoAbrirGrupos,
                          aoAbrirCorrida: () => _abrirCorrida(_viewModel.proximaCorrida!),
                          aoPalpitar: (grupo, palpite) =>
                              _abrirFormPalpite(_viewModel.proximaCorrida!, grupo, palpite),
                        ),
                  const SizedBox(height: 32),
                  TituloSecao('CALENDÁRIO ${_viewModel.temporada}'),
                  // Da última rodada para a primeira: as que ainda vão acontecer ficam no topo.
                  for (final corrida in corridas.reversed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _CorridaItem(
                        corrida: corrida,
                        isProxima: corrida.rodada == _viewModel.proximaCorrida?.rodada,
                        onTap: () => _abrirCorrida(corrida),
                      ),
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

class _ProximaCorridaCard extends StatelessWidget {
  const _ProximaCorridaCard({
    required this.corrida,
    required this.estadoPalpites,
    required this.onRetry,
    required this.aoAbrirGrupos,
    required this.aoAbrirCorrida,
    required this.aoPalpitar,
  });

  final Corrida corrida;
  final UiState<List<PalpiteDoGrupo>> estadoPalpites;
  final VoidCallback onRetry;
  final VoidCallback aoAbrirGrupos;
  final VoidCallback aoAbrirCorrida;
  final void Function(Grupo grupo, Palpite? palpite) aoPalpitar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final estiloSecundario =
        theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final estaAberta = corrida.estaAbertaEm(DateTime.now());

    return CartaoDestaque(
      onTap: aoAbrirCorrida,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'RODADA ${corrida.rodada} · ${corrida.cidade.toUpperCase()}',
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              SituacaoCorridaChip(estaAberta: estaAberta),
            ],
          ),
          const SizedBox(height: 8),
          Text(corrida.nome, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(formatRaceDate(corrida.largadaEm), style: estiloSecundario),

          if (estaAberta) ...[
            const SizedBox(height: 16),
            Text(
              'LARGADA EM',
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            ContagemRegressiva(
              alvo: corrida.largadaEm,
              style: theme.textTheme.headlineSmall?.copyWith(color: Cores.texto),
            ),
          ],

          const Divider(height: 32),
          Text('SEUS PALPITES', style: theme.textTheme.labelSmall),
          const SizedBox(height: 8),
          EstadoView(
            estado: estadoPalpites,
            onRetry: onRetry,
            emptyAction:
                OutlinedButton(onPressed: aoAbrirGrupos, child: const Text('VER GRUPOS')),
            builder: (palpitesDosGrupos) => _ListaPalpitesDosGrupos(
              palpitesDosGrupos: palpitesDosGrupos,
              estaAberta: estaAberta,
              aoPalpitar: aoPalpitar,
            ),
          ),
        ],
      ),
    );
  }
}

class _ListaPalpitesDosGrupos extends StatefulWidget {
  const _ListaPalpitesDosGrupos({
    required this.palpitesDosGrupos,
    required this.estaAberta,
    required this.aoPalpitar,
  });

  final List<PalpiteDoGrupo> palpitesDosGrupos;
  final bool estaAberta;
  final void Function(Grupo grupo, Palpite? palpite) aoPalpitar;

  @override
  State<_ListaPalpitesDosGrupos> createState() => _ListaPalpitesDosGruposState();
}

class _ListaPalpitesDosGruposState extends State<_ListaPalpitesDosGrupos> {
  static const _quantidadeRecolhida = 3;

  bool _estaExpandida = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pendentes = [
      for (final palpiteDoGrupo in widget.palpitesDosGrupos)
        if (palpiteDoGrupo.palpite == null) palpiteDoGrupo,
    ];
    final feitos = [
      for (final palpiteDoGrupo in widget.palpitesDosGrupos)
        if (palpiteDoGrupo.palpite != null) palpiteDoGrupo,
    ];

    // Sem palpite primeiro: é onde a pessoa ainda tem o que fazer.
    final ordenados = [...pendentes, ...feitos];
    final total = ordenados.length;
    final visiveis = _estaExpandida ? ordenados : ordenados.take(_quantidadeRecolhida).toList();
    final estaCompleta = feitos.length == total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (total > 1) ...[
          Text(
            '${feitos.length} de $total grupos com palpite',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: feitos.length / total,
              minHeight: 4,
              backgroundColor: Cores.superficieAlta,
              color: estaCompleta ? Cores.aberto : Cores.vermelho,
            ),
          ),
          const SizedBox(height: 8),
        ],
        for (final palpiteDoGrupo in visiveis)
          _PalpiteDoGrupoLinha(
            palpiteDoGrupo: palpiteDoGrupo,
            estaAberta: widget.estaAberta,
            aoPalpitar: () => widget.aoPalpitar(palpiteDoGrupo.grupo, palpiteDoGrupo.palpite),
          ),
        if (total > _quantidadeRecolhida)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _estaExpandida = !_estaExpandida),
              icon: Icon(_estaExpandida ? Icons.expand_less : Icons.expand_more),
              label: Text(_estaExpandida ? 'MOSTRAR MENOS' : 'VER TODOS ($total)'),
            ),
          ),
      ],
    );
  }
}

class _PalpiteDoGrupoLinha extends StatelessWidget {
  const _PalpiteDoGrupoLinha({
    required this.palpiteDoGrupo,
    required this.estaAberta,
    required this.aoPalpitar,
  });

  final PalpiteDoGrupo palpiteDoGrupo;
  final bool estaAberta;
  final VoidCallback aoPalpitar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palpite = palpiteDoGrupo.palpite;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(palpiteDoGrupo.grupo.nome, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                palpite == null
                    ? Text(
                        estaAberta ? 'Você ainda não palpitou.' : 'Sem palpite nesta corrida.',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      )
                    : PodioSiglas(siglas: palpite.podio),
              ],
            ),
          ),
          // Secundários de propósito: com vários grupos, uma pilha de botões cheios não destaca nada.
          if (estaAberta)
            palpite == null
                ? OutlinedButton(onPressed: aoPalpitar, child: const Text('PALPITAR'))
                : TextButton(onPressed: aoPalpitar, child: const Text('EDITAR')),
        ],
      ),
    );
  }
}

class _TemporadaEncerradaCard extends StatelessWidget {
  const _TemporadaEncerradaCard({required this.temporada});

  final int temporada;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CartaoDestaque(
      corDestaque: Cores.borda,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Temporada $temporada encerrada', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Não há mais corridas abertas para palpite. Confira o ranking final nos seus grupos.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _CorridaItem extends StatelessWidget {
  const _CorridaItem({required this.corrida, required this.isProxima, required this.onTap});

  final Corrida corrida;
  final bool isProxima;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final jaComecou = !corrida.estaAbertaEm(DateTime.now());
    final corSecundaria = theme.colorScheme.onSurfaceVariant;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isProxima ? Cores.vermelho : Cores.superficieAlta,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${corrida.rodada}',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      corrida.nome,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: jaComecou ? corSecundaria : Cores.texto,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatShortDate(corrida.largadaEm)} · ${corrida.cidade}',
                      style: theme.textTheme.bodySmall?.copyWith(color: corSecundaria),
                    ),
                  ],
                ),
              ),
              if (isProxima)
                Text('PRÓXIMA', style: theme.textTheme.labelSmall?.copyWith(color: Cores.aberto))
              else if (jaComecou)
                Text('ENCERRADA', style: theme.textTheme.labelSmall?.copyWith(color: corSecundaria))
              else
                Icon(Icons.chevron_right, color: corSecundaria),
            ],
          ),
        ),
      ),
    );
  }
}
