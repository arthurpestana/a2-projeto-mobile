class PrazoCorridaDto {
  const PrazoCorridaDto({required this.rodada, required this.largadaEm});

  factory PrazoCorridaDto.fromMap(Map<String, dynamic> map) => PrazoCorridaDto(
        rodada: map['rodada'] as int,
        largadaEm: DateTime.parse(map['largada_em'] as String).toUtc(),
      );

  final int rodada;
  final DateTime largadaEm;
}
