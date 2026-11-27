import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/models/pontuacao.dart';
import 'package:bolao_f1/viewmodels/grupo_view_model.dart';
import 'package:bolao_f1/viewmodels/ranking_view_model.dart';
import 'package:bolao_f1/core/formatters.dart';
import 'package:bolao_f1/views/palpites_membro_view.dart';
import 'package:bolao_f1/views/tema.dart';
import 'package:bolao_f1/views/widgets/pessoa_avatar.dart';
import 'package:bolao_f1/views/widgets/podio_siglas.dart';
import 'package:bolao_f1/views/widgets/estado_view.dart';

enum _AcaoGrupo { renomear, excluir, sair }

class GrupoView extends StatefulWidget {
  const GrupoView({super.key, required this.grupo});

  final Grupo grupo;

  @override
  State<GrupoView> createState() => _GrupoViewState();
}

class _GrupoViewState extends State<GrupoView> {
  late final _grupoViewModel = GrupoViewModel(widget.grupo);
  late final _rankingViewModel = RankingViewModel(widget.grupo);

  @override
  void initState() {
    super.initState();
    _grupoViewModel.carregarMembros();
    _rankingViewModel.carregar();
  }

  @override
  void dispose() {
    _grupoViewModel.dispose();
    _rankingViewModel.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String mensagem) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagem)));

  Future<void> _copiarCodigoConvite() async {
    await Clipboard.setData(ClipboardData(text: _grupoViewModel.grupo.codigoConvite));
    if (mounted) _mostrarMensagem('Código copiado. Mande para os amigos.');
  }

  Future<bool> _confirmar({
    required String titulo,
    required String mensagem,
    required String acao,
  }) async {
    final foiConfirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensagem),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCELAR'),
          ),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(acao)),
        ],
      ),
    );

    return foiConfirmado ?? false;
  }

  Future<void> _tratarAcao(_AcaoGrupo acao) async {
    switch (acao) {
      case _AcaoGrupo.renomear:
        final nome = await showDialog<String>(
          context: context,
          builder: (context) => _RenomearDialog(
            nomeInicial: _grupoViewModel.grupo.nome,
            validador: _grupoViewModel.validarNome,
          ),
        );
        if (nome == null) return;

        final foiRenomeado = await _grupoViewModel.renomear(nome);
        if (mounted) {
          _mostrarMensagem(foiRenomeado ? 'Grupo renomeado.' : _grupoViewModel.mensagemErroAcao!);
        }
      case _AcaoGrupo.excluir:
        final foiConfirmado = await _confirmar(
          titulo: 'Excluir o grupo?',
          mensagem: 'Todos os membros e palpites deste grupo serão apagados. Não dá para desfazer.',
          acao: 'EXCLUIR',
        );
        if (!foiConfirmado) return;

        await _fecharDepoisDe(_grupoViewModel.excluirGrupo(), 'Grupo excluído.');
      case _AcaoGrupo.sair:
        final foiConfirmado = await _confirmar(
          titulo: 'Sair do grupo?',
          mensagem: 'Seus palpites neste grupo serão apagados. Para voltar, use o código de novo.',
          acao: 'SAIR',
        );
        if (!foiConfirmado) return;

        await _fecharDepoisDe(_grupoViewModel.sairDoGrupo(), 'Você saiu do grupo.');
    }
  }

  Future<void> _fecharDepoisDe(Future<bool> acao, String mensagemSucesso) async {
    final foiConcluido = await acao;
    if (!mounted) return;

    _mostrarMensagem(foiConcluido ? mensagemSucesso : _grupoViewModel.mensagemErroAcao!);
    if (foiConcluido) Navigator.of(context).pop();
  }

  Future<void> _abrirMembro(Membro membro) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => PalpitesMembroView(grupo: _grupoViewModel.grupo, membro: membro),
    ));
  }

  Future<void> _removerMembro(Membro membro) async {
    final foiConfirmado = await _confirmar(
      titulo: 'Remover ${membro.nome}?',
      mensagem: 'Os palpites dessa pessoa neste grupo serão apagados.',
      acao: 'REMOVER',
    );
    if (!foiConfirmado) return;

    final foiRemovido = await _grupoViewModel.removerMembro(membro);
    if (!mounted) return;

    _mostrarMensagem(
        foiRemovido ? '${membro.nome} saiu do grupo.' : _grupoViewModel.mensagemErroAcao!);
    if (foiRemovido) await _rankingViewModel.carregar();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: ListenableBuilder(
        listenable: _grupoViewModel,
        builder: (context, _) => Scaffold(
          appBar: AppBar(
            title: Text(_grupoViewModel.grupo.nome),
            actions: [
              PopupMenuButton<_AcaoGrupo>(
                tooltip: 'Opções do grupo',
                enabled: !_grupoViewModel.isBusy,
                onSelected: _tratarAcao,
                itemBuilder: (context) => _grupoViewModel.souDono
                    ? const [
                        PopupMenuItem(value: _AcaoGrupo.renomear, child: Text('Renomear')),
                        PopupMenuItem(value: _AcaoGrupo.excluir, child: Text('Excluir grupo')),
                      ]
                    : const [
                        PopupMenuItem(value: _AcaoGrupo.sair, child: Text('Sair do grupo')),
                      ],
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: _CodigoConviteCard(
                  codigoConvite: _grupoViewModel.grupo.codigoConvite,
                  aoCopiar: _copiarCodigoConvite,
                ),
              ),
              const TabBar(tabs: [Tab(text: 'RANKING'), Tab(text: 'MEMBROS')]),
              Expanded(
                child: TabBarView(
                  children: [
                    _AbaRanking(viewModel: _rankingViewModel, aoAbrirMembro: _abrirMembro),
                    _AbaMembros(
                      viewModel: _grupoViewModel,
                      aoAbrirMembro: _abrirMembro,
                      aoRemover: _removerMembro,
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

class _CodigoConviteCard extends StatelessWidget {
  const _CodigoConviteCard({required this.codigoConvite, required this.aoCopiar});

  final String codigoConvite;
  final VoidCallback aoCopiar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CÓDIGO DE CONVITE',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    codigoConvite,
                    style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 4),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Copiar código',
              onPressed: aoCopiar,
              icon: const Icon(Icons.copy_outlined),
            ),
          ],
        ),
      ),
    );
  }
}

class _AbaRanking extends StatelessWidget {
  const _AbaRanking({required this.viewModel, required this.aoAbrirMembro});

  final RankingViewModel viewModel;
  final ValueChanged<Membro> aoAbrirMembro;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => RefreshIndicator(
        onRefresh: viewModel.carregar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            EstadoView(
              estado: viewModel.estadoRanking,
              onRetry: viewModel.carregar,
              builder: (linhas) => Column(
                children: [
                  for (final linha in linhas)
                    _LinhaRankingTile(
                      linha: linha,
                      souEu: linha.membro.usuarioId == viewModel.idUsuarioAtual,
                      onTap: () => aoAbrirMembro(linha.membro),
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

class _LinhaRankingTile extends StatelessWidget {
  const _LinhaRankingTile({required this.linha, required this.souEu, required this.onTap});

  final LinhaRanking linha;
  final bool souEu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final corSecundaria = theme.colorScheme.onSurfaceVariant;
    final textoAcertosExatos =
        linha.acertosExatos == 1 ? '1 acerto exato' : '${linha.acertosExatos} acertos exatos';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: souEu
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: Cores.vermelho),
              )
            : null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SeloPosicao(posicao: linha.posicao, tamanho: 28),
                const SizedBox(width: 12),
                PessoaAvatar(nome: linha.membro.nome, fotoUrl: linha.membro.fotoUrl, tamanho: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(souEu ? '${linha.membro.nome} (você)' : linha.membro.nome,
                          style: theme.textTheme.titleSmall),
                      Text(
                        textoAcertosExatos,
                        style: theme.textTheme.bodySmall?.copyWith(color: corSecundaria),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text('${linha.pontos}', style: theme.textTheme.headlineSmall),
                    Text('PTS', style: theme.textTheme.labelSmall),
                  ],
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, color: corSecundaria),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AbaMembros extends StatelessWidget {
  const _AbaMembros({
    required this.viewModel,
    required this.aoAbrirMembro,
    required this.aoRemover,
  });

  final GrupoViewModel viewModel;
  final ValueChanged<Membro> aoAbrirMembro;
  final ValueChanged<Membro> aoRemover;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: viewModel.carregarMembros,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          EstadoView(
            estado: viewModel.estadoMembros,
            onRetry: viewModel.carregarMembros,
            builder: (membros) => Column(
              children: [
                for (final membro in membros)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () => aoAbrirMembro(membro),
                    leading: PessoaAvatar(nome: membro.nome, fotoUrl: membro.fotoUrl),
                    title: Text(
                      membro.usuarioId == viewModel.idUsuarioAtual
                          ? '${membro.nome} (você)'
                          : membro.nome,
                    ),
                    subtitle: Text(
                      membro.usuarioId == viewModel.grupo.donoId
                          ? 'Dono do grupo'
                          : 'Entrou em ${formatShortDate(membro.entrouEm)}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (viewModel.souDono && membro.usuarioId != viewModel.idUsuarioAtual)
                          IconButton(
                            tooltip: 'Remover do grupo',
                            onPressed: viewModel.isBusy ? null : () => aoRemover(membro),
                            icon: const Icon(Icons.person_remove_outlined),
                          ),
                        Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RenomearDialog extends StatefulWidget {
  const _RenomearDialog({required this.nomeInicial, required this.validador});

  final String nomeInicial;
  final FormFieldValidator<String> validador;

  @override
  State<_RenomearDialog> createState() => _RenomearDialogState();
}

class _RenomearDialogState extends State<_RenomearDialog> {
  final _chaveFormulario = GlobalKey<FormState>();
  late final _nomeController = TextEditingController(text: widget.nomeInicial);

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  void _enviar() {
    if (_chaveFormulario.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_nomeController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Renomear grupo'),
      content: Form(
        key: _chaveFormulario,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: TextFormField(
          controller: _nomeController,
          autofocus: true,
          maxLength: 40,
          decoration: const InputDecoration(labelText: 'Nome do grupo'),
          validator: widget.validador,
          onFieldSubmitted: (_) => _enviar(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('CANCELAR')),
        FilledButton(onPressed: _enviar, child: const Text('SALVAR')),
      ],
    );
  }
}
