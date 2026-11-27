class Usuario {
  const Usuario({
    required this.id,
    required this.nome,
    this.email,
    this.fotoUrl,
  });

  final String id;
  final String nome;
  final String? email;
  final String? fotoUrl;
}
