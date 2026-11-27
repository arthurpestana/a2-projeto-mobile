import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:bolao_f1/core/data_exception.dart';

class NoConnectionException implements Exception {
  const NoConnectionException();
}

class HttpStatusException implements Exception {
  const HttpStatusException(this.statusCode);

  final int statusCode;
}

class ApiHttpClient {
  ApiHttpClient({http.Client? httpClient}) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  static const _timeout = Duration(seconds: 10);

  Future<dynamic> getJson(Uri uri) async {
    final http.Response response;
    try {
      response = await _httpClient.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }

    if (response.statusCode != 200) throw HttpStatusException(response.statusCode);

    // O corpo vem em UTF-8 mesmo quando o cabeçalho não diz; nomes como "Pérez" quebrariam.
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}

const _mensagemSemConexao = 'Sem conexão. Verifique a internet.';
const _mensagemIndisponivel = 'Os dados da F1 estão indisponíveis agora.';
const _mensagemFormatoInesperado = 'Os dados da F1 vieram num formato inesperado.';

// Mensagens da ESPECIFICACAO_TECNICA § 3.3 para a Jolpica e a OpenF1.
Future<T> handleApiErrors<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on NoConnectionException {
    throw const DataException(_mensagemSemConexao);
  } on HttpStatusException {
    throw const DataException(_mensagemIndisponivel);
  } on FormatException {
    throw const DataException(_mensagemFormatoInesperado);
  } on TypeError {
    // JSON com campo faltando ou de outro tipo estoura no cast dos DTOs.
    throw const DataException(_mensagemFormatoInesperado);
  }
}
