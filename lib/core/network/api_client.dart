import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'api_envelope.dart';
import 'api_exception.dart';

/// Fournit le jeton de connexion courant, ou `null` si aucun.
typedef TokenReader = Future<String?> Function();

/// Client HTTP de l'API : enveloppe JSON, jeton, erreurs typées.
///
/// Aucun affichage et aucune déconnexion : il lève [ApiException] ou
/// [NetworkException].
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    String? baseUrl,
    TokenReader? tokenReader,
    Duration? timeout,
  })  : _http = httpClient ?? http.Client(),
        _baseUrl = _cleanBaseUrl(baseUrl ?? AppConfig.apiBaseUrl),
        _readToken = tokenReader,
        _timeout = timeout ?? AppConfig.requestTimeout;

  final http.Client _http;
  final String _baseUrl;
  final TokenReader? _readToken;
  final Duration _timeout;

  Future<Object?> get(String path) => _send('GET', path);

  Future<Object?> post(String path, [Object? body]) =>
      _send('POST', path, body: body);

  Future<Object?> put(String path, [Object? body]) =>
      _send('PUT', path, body: body);

  Future<Object?> patch(String path, [Object? body]) =>
      _send('PATCH', path, body: body);

  Future<Object?> delete(String path) => _send('DELETE', path);

  Future<Object?> _send(String method, String path, {Object? body}) async {
    final request = http.Request(method, _uriFor(path));
    request.headers['Accept'] = 'application/json';

    final token = await _readToken?.call();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      final streamed = await _http.send(request).timeout(_timeout);
      response = await http.Response.fromStream(streamed).timeout(_timeout);
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    } on SocketException {
      throw const NetworkException();
    }

    final decoded = _decode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return extractData(decoded);
    }
    throw ApiException.fromError(response.statusCode, decoded);
  }

  static String _cleanBaseUrl(String baseUrl) =>
      baseUrl.replaceFirst(RegExp(r'/+$'), '');

  Uri _uriFor(String path) =>
      Uri.parse('$_baseUrl/${path.replaceFirst(RegExp(r'^/+'), '')}');

  static Object? _decode(String body) {
    if (body.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }
}
