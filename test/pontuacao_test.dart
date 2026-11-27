import 'package:flutter_test/flutter_test.dart';

import 'package:bolao_f1/models/grupo.dart';
import 'package:bolao_f1/models/palpite.dart';
import 'package:bolao_f1/services/ranking_service.dart';

Membro _membro(String usuarioId, String nome) =>
    Membro(usuarioId: usuarioId, nome: nome, entrouEm: DateTime.utc(2026, 11, 1));

Palpite _palpite(String usuarioId, int rodada, List<String> podio) => Palpite(
      id: '$usuarioId-$rodada',
      grupoId: 'grupo',
      usuarioId: usuarioId,
      temporada: 2026,
      rodada: rodada,
      p1: podio[0],
      p2: podio[1],
      p3: podio[2],
    );

void main() {
  const podioOficial = ['NOR', 'VER', 'PIA'];

  group('pontuação do palpite (RN-030, RN-033)', () {
    test('pódio exato vale 15', () {
      final pontuacao = RankingService.pontuarPalpite(['NOR', 'VER', 'PIA'], podioOficial);
      expect(pontuacao.pontos, 15);
      expect(pontuacao.acertosExatos, 3);
    });

    test('1º e 2º trocados valem 9', () {
      final pontuacao = RankingService.pontuarPalpite(['VER', 'NOR', 'PIA'], podioOficial);
      expect(pontuacao.pontos, 9);
      expect(pontuacao.acertosExatos, 1);
    });

    test('nenhum piloto do pódio vale 0', () {
      expect(RankingService.pontuarPalpite(['HAM', 'LEC', 'RUS'], podioOficial).pontos, 0);
    });

    test('sem palpite vale 0', () {
      expect(RankingService.pontuarPalpite(null, podioOficial).pontos, 0);
    });
  });

  group('ranking (RN-031, RN-032)', () {
    test('soma só as rodadas com resultado', () {
      final ranking = RankingService.montarRanking(
        membros: [_membro('ana', 'Ana')],
        palpites: [
          _palpite('ana', 21, ['NOR', 'VER', 'PIA']),
          _palpite('ana', 22, ['NOR', 'VER', 'PIA']),
        ],
        podiosOficiaisPorRodada: {21: podioOficial},
      );

      expect(ranking.single.pontos, 15);
    });

    test('desempata por acertos exatos e divide a posição no empate total', () {
      final ranking = RankingService.montarRanking(
        membros: [_membro('ana', 'Ana'), _membro('bia', 'Bia'), _membro('caio', 'Caio')],
        palpites: [
          _palpite('ana', 21, ['VER', 'NOR', 'PIA']),
          _palpite('bia', 21, ['VER', 'NOR', 'PIA']),
          _palpite('caio', 21, ['NOR', 'HAM', 'LEC']),
        ],
        podiosOficiaisPorRodada: {21: podioOficial},
      );

      expect([for (final linha in ranking) linha.membro.nome], ['Ana', 'Bia', 'Caio']);
      expect([for (final linha in ranking) linha.posicao], [1, 1, 3]);
    });

    test('membro sem palpite aparece com 0', () {
      final ranking = RankingService.montarRanking(
        membros: [_membro('ana', 'Ana'), _membro('bia', 'Bia')],
        palpites: [_palpite('ana', 21, ['NOR', 'VER', 'PIA'])],
        podiosOficiaisPorRodada: {21: podioOficial},
      );

      expect(ranking.last.membro.nome, 'Bia');
      expect(ranking.last.pontos, 0);
    });
  });
}
