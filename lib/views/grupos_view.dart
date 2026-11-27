import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/viewmodels/grupo_form_view_model.dart';
import 'package:bolao_f1/viewmodels/grupos_view_model.dart';
import 'package:bolao_f1/views/grupo_form_view.dart';
import 'package:bolao_f1/views/grupo_view.dart';
import 'package:bolao_f1/views/tema.dart';
import 'package:bolao_f1/views/widgets/estado_view.dart';
import 'package:bolao_f1/views/widgets/titulo_secao.dart';

class GruposView extends StatefulWidget {
  const GruposView({super.key});

  @override
  State<GruposView> createState() => _GruposViewState();
}

class _GruposViewState extends State<GruposView> {
  late final _viewModel = GruposViewModel();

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

  Future<void> _mostrarOpcoesNovoGrupo() async {
    final modo = await showModalBottomSheet<ModoFormGrupo>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Criar grupo'),
              subtitle: const Text('Você vira o dono e recebe um código para convidar os amigos.'),
              onTap: () => Navigator.of(context).pop(ModoFormGrupo.criar),
            ),
            ListTile(
              leading: const Icon(Icons.vpn_key_outlined),
              title: const Text('Entrar com código'),
              subtitle: const Text('Use o código de 6 caracteres que um amigo mandou.'),
              onTap: () => Navigator.of(context).pop(ModoFormGrupo.entrar),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (modo == null || !mounted) return;

    final grupo = await Navigator.of(context).push<Grupo>(
      MaterialPageRoute(builder: (context) => GrupoFormView(modo: modo)),
    );
    if (grupo == null || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(modo == ModoFormGrupo.criar
          ? 'Grupo criado. Mande o código ${grupo.codigoConvite} para os amigos.'
          : 'Você entrou no grupo ${grupo.nome}.'),
    ));
    await _viewModel.carregar();
  }

  Future<void> _abrirGrupo(Grupo grupo) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => GrupoView(grupo: grupo)),
    );
    await _viewModel.carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarOpcoesNovoGrupo,
        icon: const Icon(Icons.add),
        label: const Text('NOVO GRUPO'),
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => RefreshIndicator(
          onRefresh: _viewModel.carregar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            // Espaço no fim para o último card não ficar escondido atrás do botão flutuante.
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              const TituloSecao('MEUS GRUPOS'),
              EstadoView(
                estado: _viewModel.estadoGrupos,
                onRetry: _viewModel.carregar,
                builder: (grupos) => Column(
                  children: [
                    for (final grupo in grupos)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _GrupoItem(
                          grupo: grupo,
                          isOwner: grupo.donoId == _viewModel.idUsuarioAtual,
                          onTap: () => _abrirGrupo(grupo),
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

class _GrupoItem extends StatelessWidget {
  const _GrupoItem({required this.grupo, required this.isOwner, required this.onTap});

  final Grupo grupo;
  final bool isOwner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rotuloMembros = grupo.totalMembros == 1 ? '1 membro' : '${grupo.totalMembros} membros';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Cores.superficieAlta,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.emoji_events_outlined, color: Cores.ouro),
        ),
        title: Text(grupo.nome, style: theme.textTheme.titleMedium),
        subtitle: Text('$rotuloMembros · temporada ${grupo.temporada}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isOwner)
              Text('DONO', style: theme.textTheme.labelSmall?.copyWith(color: Cores.ouro)),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
