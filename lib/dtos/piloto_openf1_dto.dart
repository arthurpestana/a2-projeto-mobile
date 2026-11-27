class PilotoOpenF1Dto {
  const PilotoOpenF1Dto({
    required this.sigla,
    this.corEquipeHex,
    this.fotoUrl,
  });

  factory PilotoOpenF1Dto.fromJson(Map<String, dynamic> json) => PilotoOpenF1Dto(
        sigla: json['name_acronym'] as String,
        corEquipeHex: json['team_colour'] as String?,
        fotoUrl: json['headshot_url'] as String?,
      );

  final String sigla;
  final String? corEquipeHex;
  final String? fotoUrl;
}
