import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bolao_f1/dtos/corrida_jolpica_dto.dart';
import 'package:bolao_f1/dtos/grupo_dto.dart';
import 'package:bolao_f1/dtos/palpite_dto.dart';
import 'package:bolao_f1/repositories/grupo_repository.dart';
import 'package:bolao_f1/repositories/palpite_repository.dart';
import 'package:bolao_f1/services/auth_service.dart';
import 'package:bolao_f1/services/grupo_service.dart';
import 'package:bolao_f1/services/palpite_service.dart';

void main() {
  group('DTOs (fromMap / fromJson / toModel / toMap)', () {
    test('GrupoDto converte contagem de membros e gera Grupo limpo', () {
      final dto = GrupoDto.fromMap({
        'id': 'g1',
        'nome': 'Bolão da Turma',
        'codigo_convite': '7F3A9C',
        'dono_id': 'u1',
        'temporada': 2026,
        'membros': [
          {'count': 5},
        ],
      });

      final grupo = dto.toModel();
      expect(grupo.id, 'g1');
      expect(grupo.totalMembros, 5);
      expect(grupo.copyWith(nome: 'Novo').nome, 'Novo');
    });

    test('CorridaJolpicaDto converte JSON da Jolpica para Corrida UTC', () {
      final dto = CorridaJolpicaDto.fromJson({
        'season': '2026',
        'round': '21',
        'raceName': 'Las Vegas Grand Prix',
        'date': '2026-11-21',
        'time': '04:00:00Z',
        'Circuit': {
          'circuitName': 'Las Vegas Strip Street Circuit',
          'Location': {'locality': 'Las Vegas', 'country': 'USA'},
        },
      });

      final corrida = dto.toModel();
      expect(corrida.temporada, 2026);
      expect(corrida.rodada, 21);
      expect(corrida.largadaEm, DateTime.utc(2026, 11, 21, 4, 0));
    });

    test('SalvarPalpiteDto gera mapas de insert e update corretamente', () {
      const payload = SalvarPalpiteDto(
        grupoId: 'g1',
        temporada: 2026,
        rodada: 21,
        p1: 'NOR',
        p2: 'VER',
        p3: 'PIA',
      );

      expect(payload.toMap()['grupo_id'], 'g1');
      expect(payload.toUpdateMap(), {'p1': 'NOR', 'p2': 'VER', 'p3': 'PIA'});
    });
  });

  group('Regras de negócio nos Services', () {
    final supabaseFake = SupabaseClient('http://localhost', 'anon-key');
    final authService = AuthService(GoTrueClient(url: 'http://localhost'));
    final grupoService = GrupoService(
      grupoRepository: GrupoRepository(supabaseClient: supabaseFake),
      authService: authService,
    );
    final palpiteService = PalpiteService(
      palpiteRepository: PalpiteRepository(supabaseClient: supabaseFake),
      authService: authService,
    );

    test('GrupoService valida nome e código de convite (RN-010, RN-011)', () {
      expect(grupoService.validarNome('ab'), isNotNull);
      expect(grupoService.validarNome('Bolão F1'), isNull);
      expect(grupoService.validarCodigoConvite('7f3a9c'), isNull);
      expect(grupoService.validarCodigoConvite('ZZZZZZ'), isNotNull);
    });

    test('PalpiteService valida pódio completo e sem repetição (RN-021)', () {
      expect(palpiteService.validarPosicao(['NOR', null, 'PIA'], 1), 'Escolha o piloto.');
      expect(
        palpiteService.validarPosicao(['NOR', 'NOR', 'PIA'], 0),
        'Cada piloto só pode aparecer uma vez.',
      );
      expect(palpiteService.isValidPodio(['NOR', 'VER', 'PIA']), isTrue);
      expect(palpiteService.isValidPodio(['NOR', 'NOR', 'PIA']), isFalse);
    });
  });
}
