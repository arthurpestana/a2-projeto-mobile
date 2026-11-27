import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/core/formatters.dart';

class ContagemRegressiva extends StatefulWidget {
  const ContagemRegressiva({super.key, required this.alvo, this.style});

  final DateTime alvo;
  final TextStyle? style;

  @override
  State<ContagemRegressiva> createState() => _ContagemRegressivaState();
}

class _ContagemRegressivaState extends State<ContagemRegressiva> {
  late final Timer _relogio;

  @override
  void initState() {
    super.initState();
    // A contagem mostra minutos: atualizar a cada 30 s basta para nunca ficar um minuto atrasada.
    _relogio = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _relogio.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      formatCountdown(widget.alvo.difference(DateTime.now())),
      // Algarismos tabulares: a largura não muda quando um dígito troca.
      style: widget.style?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }
}
