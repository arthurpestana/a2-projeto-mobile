-- Calendário 2026 gerado da Jolpica em 14/11/2026 (horários em UTC). Pode rodar de novo: atualiza.
insert into corridas (temporada, rodada, nome, largada_em) values
  (2026, 1, 'Australian Grand Prix', '2026-03-08T04:00:00Z'),
  (2026, 2, 'Chinese Grand Prix', '2026-03-15T07:00:00Z'),
  (2026, 3, 'Japanese Grand Prix', '2026-03-29T05:00:00Z'),
  (2026, 4, 'Miami Grand Prix', '2026-05-03T20:00:00Z'),
  (2026, 5, 'Canadian Grand Prix', '2026-05-24T20:00:00Z'),
  (2026, 6, 'Monaco Grand Prix', '2026-06-07T13:00:00Z'),
  (2026, 7, 'Barcelona Grand Prix', '2026-06-14T13:00:00Z'),
  (2026, 8, 'Austrian Grand Prix', '2026-06-28T13:00:00Z'),
  (2026, 9, 'British Grand Prix', '2026-07-05T14:00:00Z'),
  (2026, 10, 'Belgian Grand Prix', '2026-07-19T13:00:00Z'),
  (2026, 11, 'Hungarian Grand Prix', '2026-07-26T13:00:00Z'),
  (2026, 12, 'Dutch Grand Prix', '2026-08-23T13:00:00Z'),
  (2026, 13, 'Italian Grand Prix', '2026-09-06T13:00:00Z'),
  (2026, 14, 'Spanish Grand Prix', '2026-09-13T13:00:00Z'),
  (2026, 15, 'Azerbaijan Grand Prix', '2026-09-26T11:00:00Z'),
  (2026, 16, 'Bahrain Grand Prix in Malaysia', '2026-10-04T07:00:00Z'),
  (2026, 17, 'Singapore Grand Prix', '2026-10-11T12:00:00Z'),
  (2026, 18, 'United States Grand Prix', '2026-10-25T20:00:00Z'),
  (2026, 19, 'Mexico City Grand Prix', '2026-11-01T20:00:00Z'),
  (2026, 20, 'Brazilian Grand Prix', '2026-11-08T17:00:00Z'),
  (2026, 21, 'Las Vegas Grand Prix', '2026-11-22T04:00:00Z'),
  (2026, 22, 'Qatar Grand Prix', '2026-11-29T16:00:00Z'),
  (2026, 23, 'Abu Dhabi Grand Prix', '2026-12-06T13:00:00Z')
on conflict (temporada, rodada) do update
  set nome = excluded.nome, largada_em = excluded.largada_em;
