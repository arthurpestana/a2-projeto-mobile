import 'package:flutter/services.dart' show FilteringTextInputFormatter, TextInputFormatter;
import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/viewmodels/grupo_form_view_model.dart';

// Fecha devolvendo o grupo criado ou encontrado.
class GrupoFormView extends StatefulWidget {
  const GrupoFormView({super.key, required this.modo});

  final ModoFormGrupo modo;

  @override
  State<GrupoFormView> createState() => _GrupoFormViewState();
}

class _GrupoFormViewState extends State<GrupoFormView> {
  late final _viewModel = GrupoFormViewModel(widget.modo);
  final _formKey = GlobalKey<FormState>();
  final _controladorTexto = TextEditingController();

  bool get _estaCriando => widget.modo == ModoFormGrupo.criar;

  @override
  void dispose() {
    _viewModel.dispose();
    _controladorTexto.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await _viewModel.enviar(_controladorTexto.text);
    final grupo = _viewModel.grupoSalvo;
    if (!mounted || grupo == null) return;

    Navigator.of(context).pop(grupo);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_estaCriando ? 'CRIAR GRUPO' : 'ENTRAR NUM GRUPO')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                _estaCriando
                    ? 'Dê um nome ao bolão. Depois é só mandar o código de convite para os amigos.'
                    : 'Digite o código de 6 caracteres que o dono do grupo mandou.',
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: TextFormField(
                  controller: _controladorTexto,
                  autofocus: true,
                  enabled: !_viewModel.isSaving,
                  maxLength: _estaCriando ? 40 : 6,
                  textCapitalization:
                      _estaCriando ? TextCapitalization.sentences : TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  inputFormatters: _estaCriando
                      ? null
                      : [
                          FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
                          TextInputFormatter.withFunction((valorAntigo, valorNovo) =>
                              valorNovo.copyWith(text: valorNovo.text.toUpperCase())),
                        ],
                  decoration: InputDecoration(
                    labelText: _estaCriando ? 'Nome do grupo' : 'Código de convite',
                    hintText: _estaCriando ? 'Ex.: Bolão da Turma' : 'Ex.: 7F3A9C',
                  ),
                  validator: _viewModel.validar,
                  onFieldSubmitted: (_) => _enviar(),
                ),
              ),
              if (_viewModel.mensagemErro != null) ...[
                const SizedBox(height: 8),
                Text(
                  _viewModel.mensagemErro!,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _viewModel.isSaving ? null : _enviar,
                child: _viewModel.isSaving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_estaCriando ? 'CRIAR GRUPO' : 'ENTRAR NO GRUPO'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
