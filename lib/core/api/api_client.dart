import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/core/storage/token_storage.dart';

class ApiClient {
  ApiClient({
    required this.host,
    http.Client? client,
    this._tokens,
    this._onUnauthorized,
  }) : _client = client ?? http.Client();

  final String host;
  final http.Client _client;
  final TokenStorage? _tokens;
  final VoidCallback? _onUnauthorized;

  static const _jsonHeaders = {'Content-Type': 'application/json'};

  Future<dynamic> getJson(String path, {Map<String, String>? query}) {
    final uri = Uri.https(host, path, query);
    return _run('GET', uri, (h) => _client.get(uri, headers: h));
  }

  Future<dynamic> postJson(String path, Map<String, dynamic> body) {
    final uri = Uri.https(host, path);
    return _run(
      'POST',
      uri,
      (h) => _client.post(
        uri,
        headers: {...h, ..._jsonHeaders},
        body: jsonEncode(body),
      ),
    );
  }

  Future<dynamic> putJson(String path, Map<String, dynamic> body) {
    final uri = Uri.https(host, path);
    return _run(
      'PUT',
      uri,
      (h) => _client.put(
        uri,
        headers: {...h, ..._jsonHeaders},
        body: jsonEncode(body),
      ),
    );
  }

  Future<void> delete(String path) async {
    final uri = Uri.https(host, path);
    await _run('DELETE', uri, (h) => _client.delete(uri, headers: h));
  }

  Future<dynamic> _run(
    String method,
    Uri uri,
    Future<http.Response> Function(Map<String, String> headers) request,
  ) async {
    final response = await _send(method, uri, request);
    _check(response);
    return _decode(response);
  }

  Future<http.Response> _send(
    String method,
    Uri uri,
    Future<http.Response> Function(Map<String, String> headers) request,
  ) async {
    final token = await _tokens?.read();
    final headers = <String, String>{
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final stopwatch = Stopwatch()..start();
    try {
      final response =
          await request(headers).timeout(const Duration(seconds: 10));
      _logRequest(method, uri, response.statusCode, stopwatch);
      return response;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException('The server did not answer in time');
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  // Токен в лог не попадает: пишем только метод, путь и статус.
  void _logRequest(String method, Uri uri, int status, Stopwatch stopwatch) {
    if (!kDebugMode) return;
    log(
      '$method ${uri.path} -> $status in ${stopwatch.elapsedMilliseconds} ms',
      name: 'api',
    );
  }

  void _check(http.Response response) {
    final code = response.statusCode;
    if (code == 401) {
      _onUnauthorized?.call();
      throw const UnauthorizedException();
    }
    if (code == 404) throw const NotFoundException();
    if (code >= 400 && code < 500) throw BadRequestException('Error $code');
    if (code >= 500) throw ServerException('Error $code');
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const BadResponseException('The answer is not valid JSON');
    }
  }
}