import 'package:bolao_f1/dtos/piloto_openf1_dto.dart';
import 'package:bolao_f1/core/api_http_client.dart';

class OpenF1Service {
  OpenF1Service({ApiHttpClient? httpClient}) : _httpClient = httpClient ?? ApiHttpClient();

  final ApiHttpClient _httpClient;

  static const _baseUrl = 'https://api.openf1.org/v1';

  Future<List<PilotoOpenF1Dto>> buscarPilotosAtuais() => handleApiErrors(() async {
        final json = await _httpClient.getJson(Uri.parse('$_baseUrl/drivers?session_key=latest'));
        final list = json as List<dynamic>;

        return [
          for (final item in list) PilotoOpenF1Dto.fromJson(item as Map<String, dynamic>),
        ];
      });
}
