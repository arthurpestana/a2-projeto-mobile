import 'package:material_ui/material_ui.dart';

import 'package:bolao_f1/views/tema.dart';

// Foto da conta Google; sem foto, ou se ela não carregar, as iniciais.
class PessoaAvatar extends StatelessWidget {
  const PessoaAvatar({
    super.key,
    required this.nome,
    this.fotoUrl,
    this.tamanho = 40,
    this.corBorda,
  });

  final String nome;
  final String? fotoUrl;
  final double tamanho;
  final Color? corBorda;

  String get _iniciais {
    final palavras = nome.trim().split(RegExp(r'\s+')).where((palavra) => palavra.isNotEmpty).toList();
    if (palavras.isEmpty) return '?';

    final primeira = palavras.first[0];
    final ultima = palavras.length > 1 ? palavras.last[0] : '';

    return '$primeira$ultima'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final textoIniciais = Center(
      child: Text(
        _iniciais,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: tamanho * 0.36,
          color: Cores.texto,
        ),
      ),
    );
    final url = fotoUrl;

    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Cores.superficieAlta,
        border: corBorda == null ? null : Border.all(color: corBorda!, width: 2),
      ),
      child: ClipOval(
        child: url == null
            ? textoIniciais
            : Image.network(
                url,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                semanticLabel: nome,
                errorBuilder: (context, erro, pilhaDeChamadas) => textoIniciais,
              ),
      ),
    );
  }
}
