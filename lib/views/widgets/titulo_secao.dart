import 'package:material_ui/material_ui.dart';

class TituloSecao extends StatelessWidget {
  const TituloSecao(this.texto, {super.key, this.trailing});

  final String texto;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(texto, style: Theme.of(context).textTheme.headlineSmall),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
