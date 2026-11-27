import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/models/corrida.dart';
import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/models/palpite.dart';
import 'package:bolao_f1/models/piloto.dart';
import 'package:bolao_f1/viewmodels/palpite_form_view_model.dart';
import 'package:bolao_f1/core/formatters.dart';
import 'package:bolao_f1/views/widgets/estado_view.dart';
import 'package:bolao_f1/views/widgets/piloto_avatar.dart';
import 'package:bolao_f1/views/widgets/podio_siglas.dart';

// Fecha com `true` quando o palpite foi salvo ou excluído, para a tela de origem recarregar.
class PalpiteFormView extends StatefulWidget {
  const PalpiteFormView({
    super.key,
    required this.corrida,
    required this.grupo,
    this.palpiteExistente,
  });

  final Corrida corrida;
  final Grupo grupo;
  final Palpite? palpiteExistente;

  @override
  State<PalpiteFormView> createState() => _PalpiteFormViewState();
}

class _PalpiteFormViewState extends State<PalpiteFormView> {
  late final _viewModel = PalpiteFormViewModel(
    corrida: widget.corrida,
    grupo: widget.grupo,
    palpiteExistente: widget.palpiteExistente,
  );
  final _formKey = GlobalKey<FormState>();
  bool _jaTentouSalvar = false;

  @override
  void initState() {
    super.initState();
    _viewModel.carregarPilotos();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    setState(() => _jaTentouSalvar = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await _viewModel.salvar();
    if (!mounted || !_viewModel.foiSalvo) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Palpite registrado. Box, box!')));
    Navigator.of(context).pop(true);
  }

  Future<void> _confirmarExclusao() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir o palpite?'),
        content: const Text('Você pode palpitar de novo até a largada.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCELAR'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('EXCLUIR'),
          ),
        ],
      ),
    );
    if (!(confirmou ?? false)) return;

    await _viewModel.excluir();
    if (!mounted || !_viewModel.foiExcluido) return;

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Palpite excluído.')));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final estiloSecundario =
        theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Scaffold(
      appBar: AppBar(title: Text(_viewModel.isEditing ? 'EDITAR PALPITE' : 'NOVO PALPITE')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(widget.corrida.nome, style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('Grupo ${widget.grupo.nome}', style: estiloSecundario),
              Text('Prazo: até a largada, ${formatRaceDate(widget.corrida.largadaEm)}',
                  style: estiloSecundario),

              const SizedBox(height: 24),
              if (!_viewModel.estaAberta)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Os palpites desta corrida estão encerrados.',
                        style: theme.textTheme.bodyLarge),
                  ),
                )
              else
                EstadoView(
                  estado: _viewModel.estadoPilotos,
                  onRetry: _viewModel.carregarPilotos,
                  builder: _montarFormulario,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _montarFormulario(List<Piloto> pilotos) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      // A regra de piloto repetido cruza os três campos: depois da primeira tentativa, todos
      // revalidam a cada troca.
      autovalidateMode: _jaTentouSalvar ? AutovalidateMode.always : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Quem sobe no pódio?', style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          for (var posicao = 0; posicao < 3; posicao++)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _CampoPiloto(
                posicao: posicao,
                pilotos: pilotos,
                siglaInicial: _viewModel.siglasEscolhidas[posicao],
                isEnabled: !_viewModel.isSaving,
                onChanged: (sigla) => _viewModel.escolherPiloto(posicao, sigla),
                validator: (_) => _viewModel.validarPosicao(posicao),
              ),
            ),

          if (_viewModel.mensagemErro != null) ...[
            Text(
              _viewModel.mensagemErro!,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
            ),
            const SizedBox(height: 16),
          ],
          FilledButton(
            onPressed: _viewModel.isSaving ? null : _salvar,
            child: _viewModel.isSaving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('SALVAR PALPITE'),
          ),
          if (_viewModel.isEditing) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _viewModel.isSaving ? null : _confirmarExclusao,
              style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
              icon: const Icon(Icons.delete_outline),
              label: const Text('EXCLUIR PALPITE'),
            ),
          ],
        ],
      ),
    );
  }
}

class _CampoPiloto extends StatelessWidget {
  const _CampoPiloto({
    required this.posicao,
    required this.pilotos,
    required this.siglaInicial,
    required this.isEnabled,
    required this.onChanged,
    required this.validator,
  });

  final int posicao;
  final List<Piloto> pilotos;
  final String? siglaInicial;
  final bool isEnabled;
  final ValueChanged<String?> onChanged;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: siglaInicial,
      isExpanded: true,
      itemHeight: 56,
      decoration: InputDecoration(
        labelText: '${posicao + 1}º lugar',
        prefixIcon: Padding(
          padding: const EdgeInsets.all(12),
          child: SeloPosicao(posicao: posicao + 1),
        ),
      ),
      items: [
        for (final piloto in pilotos)
          DropdownMenuItem(
            value: piloto.sigla,
            child: Row(
              children: [
                PilotoAvatar(piloto: piloto, tamanho: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${piloto.nomeCompleto} · ${piloto.equipe}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
      onChanged: isEnabled ? onChanged : null,
      validator: validator,
    );
  }
}
