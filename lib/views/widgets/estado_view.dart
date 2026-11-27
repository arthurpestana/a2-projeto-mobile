import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/core/ui_state.dart';

// RN-043: toda tela com API mostra carregando, sucesso, vazio (com o motivo) e erro com retry.
class EstadoView<T> extends StatelessWidget {
  const EstadoView({
    super.key,
    required this.estado,
    required this.builder,
    this.onRetry,
    this.emptyAction,
  });

  final UiState<T> estado;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final Widget? emptyAction;

  @override
  Widget build(BuildContext context) {
    return switch (estado) {
      Loading() => const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(child: CircularProgressIndicator()),
        ),
      Success(:final data) => builder(data),
      Empty(:final reason) =>
        _MensagemEstado(icone: Icons.flag_outlined, mensagem: reason, acao: emptyAction),
      Error(:final message) => _MensagemEstado(
          icone: Icons.cloud_off_outlined,
          mensagem: message,
          acao: onRetry == null
              ? null
              : OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('TENTAR NOVAMENTE'),
                ),
        ),
    };
  }
}

class _MensagemEstado extends StatelessWidget {
  const _MensagemEstado({required this.icone, required this.mensagem, this.acao});

  final IconData icone;
  final String mensagem;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        children: [
          Icon(icone, size: 36, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            mensagem,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (acao != null) ...[const SizedBox(height: 16), acao!],
        ],
      ),
    );
  }
}
