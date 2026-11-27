import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/views/tema.dart';

// Card com a faixa de 4 px à esquerda (BRAND_SPEC § 5). Border com só um lado não aceita cantos
// arredondados no Flutter, por isso a faixa é um filho recortado pelo ClipRRect.
class CartaoDestaque extends StatelessWidget {
  const CartaoDestaque({
    super.key,
    required this.child,
    this.corDestaque = Cores.vermelho,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 16, 16),
  });

  final Widget child;
  final Color corDestaque;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Material(
        color: Cores.superficie,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Padding(padding: padding, child: child),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4,
                child: ColoredBox(color: corDestaque),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
