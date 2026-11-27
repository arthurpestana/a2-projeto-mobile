import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/models/corrida.dart';
import 'package:bolao_f1/core/ui_state.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/models/resultado_corrida.dart';
import 'package:bolao_f1/viewmodels/corrida_view_model.dart';
import 'package:bolao_f1/core/formatters.dart';
import 'package:bolao_f1/views/palpite_form_view.dart';
import 'package:bolao_f1/views/tema.dart';
import 'package:bolao_f1/views/widgets/pessoa_avatar.dart';
import 'package:bolao_f1/views/widgets/podio_siglas.dart';
import 'package:bolao_f1/views/widgets/situacao_corrida_chip.dart';
import 'package:bolao_f1/views/widgets/titulo_secao.dart';
import 'package:bolao_f1/views/widgets/estado_view.dart';

class CorridaView extends StatefulWidget {
  const CorridaView({super.key, required this.corrida});

  final Corrida corrida;

  @override
  State<CorridaView> createState() => _CorridaViewState();
}

class _CorridaViewState extends State<CorridaView> {
  late final _viewModel = CorridaViewModel(widget.corrida);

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

  Future<void> _abrirFormPalpite() async {
    final grupo = _viewModel.grupoEscolhido;
    if (grupo == null) return;

    final foiAlterado = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (context) => PalpiteFormView(
        corrida: widget.corrida,
        grupo: grupo,
        palpiteExistente: _viewModel.meuPalpite,
      ),
    ));

    if (foiAlterado ?? false) await _viewModel.carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('RODADA ${widget.corrida.rodada}')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => RefreshIndicator(
          onRefresh: _viewModel.carregar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _CabecalhoCorrida(corrida: widget.corrida, estaAberta: _viewModel.estaAberta),

              const SizedBox(height: 32),
              const TituloSecao('RESULTADO'),
              EstadoView(
                estado: _viewModel.estadoResultado,
                onRetry: _viewModel.carregar,
                builder: (resultado) => _PodioOficial(resultado: resultado),
              ),

              const SizedBox(height: 32),
              const TituloSecao('PALPITES'),
              EstadoView(
                estado: _viewModel.estadoGrupos,
                onRetry: _viewModel.carregar,
                builder: (_) => _PalpitesDoGrupo(
                  viewModel: _viewModel,
                  aoAbrirFormPalpite: _abrirFormPalpite,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CabecalhoCorrida extends StatelessWidget {
  const _CabecalhoCorrida({required this.corrida, required this.estaAberta});

  final Corrida corrida;
  final bool estaAberta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final estiloSecundario =
        theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SituacaoCorridaChip(estaAberta: estaAberta),
        const SizedBox(height: 12),
        Text(corrida.nome, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('${corrida.circuito} · ${corrida.cidade}, ${corrida.pais}', style: estiloSecundario),
        Text('Largada: ${formatRaceDate(corrida.largadaEm)}', style: estiloSecundario),
      ],
    );
  }
}

class _PodioOficial extends StatelessWidget {
  const _PodioOficial({required this.resultado});

  final ResultadoCorrida resultado;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Column(
        children: [
          for (final colocado in resultado.podio)
            ListTile(
              leading: SeloPosicao(posicao: colocado.posicao, tamanho: 32),
              title: Text(colocado.nomePiloto, style: theme.textTheme.titleMedium),
              subtitle: Text(colocado.equipe),
              trailing: Text(colocado.siglaPiloto, style: theme.textTheme.labelLarge),
            ),
        ],
      ),
    );
  }
}

class _PalpitesDoGrupo extends StatelessWidget {
  const _PalpitesDoGrupo({required this.viewModel, required this.aoAbrirFormPalpite});

  final CorridaViewModel viewModel;
  final VoidCallback aoAbrirFormPalpite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final estadoGrupos = viewModel.estadoGrupos;
    final estiloSecundario =
        theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (estadoGrupos is Success<List<Grupo>> && estadoGrupos.data.length > 1) ...[
          // Uma linha só, rolando para o lado: a altura não cresce com o número de grupos.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final grupo in estadoGrupos.data)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(grupo.nome),
                      selected: grupo.id == viewModel.grupoEscolhido?.id,
                      onSelected: (_) => viewModel.escolherGrupo(grupo),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (viewModel.estaAberta) ...[
          FilledButton.icon(
            onPressed: aoAbrirFormPalpite,
            icon: Icon(viewModel.meuPalpite == null ? Icons.add : Icons.edit_outlined),
            label: Text(viewModel.meuPalpite == null ? 'PALPITAR' : 'EDITAR MEU PALPITE'),
          ),
          const SizedBox(height: 8),
          Text(
            'Os palpites dos outros membros aparecem na largada.',
            textAlign: TextAlign.center,
            style: estiloSecundario,
          ),
          const SizedBox(height: 16),
        ] else
          _FiltrosPalpite(viewModel: viewModel),
        EstadoView(
          estado: viewModel.estadoPalpites,
          onRetry: viewModel.carregar,
          builder: (palpitesPontuados) => Column(
            children: [
              for (final palpitePontuado in palpitesPontuados)
                _PalpiteTile(
                  palpitePontuado: palpitePontuado,
                  ehMeu: palpitePontuado.palpite.usuarioId == viewModel.idUsuarioAtual,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// RN-050: participante e piloto; a consulta ao Supabase é refeita a cada troca.
class _FiltrosPalpite extends StatelessWidget {
  const _FiltrosPalpite({required this.viewModel});

  final CorridaViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String?>(
              key: ValueKey('membro-${viewModel.grupoEscolhido?.id}'),
              initialValue: viewModel.filtroMembro,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Participante'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todos')),
                for (final membro in viewModel.membros)
                  DropdownMenuItem(
                    value: membro.usuarioId,
                    child: Text(membro.nome, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: viewModel.filtrarPorMembro,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<String?>(
              key: ValueKey('piloto-${viewModel.grupoEscolhido?.id}'),
              initialValue: viewModel.filtroPiloto,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Piloto'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todos')),
                for (final piloto in viewModel.pilotos)
                  DropdownMenuItem(
                    value: piloto.sigla,
                    child: Text('${piloto.sigla} · ${piloto.sobrenome}',
                        overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: viewModel.pilotos.isEmpty ? null : viewModel.filtrarPorPiloto,
            ),
          ),
        ],
      ),
    );
  }
}

class _PalpiteTile extends StatelessWidget {
  const _PalpiteTile({required this.palpitePontuado, required this.ehMeu});

  final PalpitePontuado palpitePontuado;
  final bool ehMeu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palpite = palpitePontuado.palpite;
    final pontuacao = palpitePontuado.pontuacao;
    final nomeAutor = palpite.nomeAutor ?? 'Participante';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              PessoaAvatar(nome: nomeAutor, fotoUrl: palpite.fotoAutorUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ehMeu ? '$nomeAutor (você)' : nomeAutor,
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 6),
                    PodioSiglas(siglas: palpite.podio),
                  ],
                ),
              ),
              if (pontuacao != null) ...[
                const SizedBox(width: 8),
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
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
