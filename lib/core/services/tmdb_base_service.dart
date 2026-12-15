import 'package:moviescout/core/utils/url_constants.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:moviescout/core/services/error_service.dart';
import 'package:moviescout/core/services/network_service.dart';
import 'package:moviescout/features/settings/services/language_service.dart';
import 'package:moviescout/features/settings/services/region_service.dart';
import 'package:moviescout/features/settings/services/app_lifecycle_service.dart';
import 'package:moviescout/core/utils/app_constants.dart';

enum ApiVersion { v3, v4 }

const int _maxRequestsCount = 20;
const int _initialDelayMs = 400;
const int _maxDelayMs = 2000;
const int _maxRetries = 3;
const Duration _requestTimeout = Duration(seconds: 8);

class TmdbBaseService {
  static int _requestCount = 0;
  static DateTime? _rateLimitCooldownUntil;

  dynamic body(http.Response response) {
    return jsonDecode(response.body);
  }

  String getCountryCode() {
    return RegionService().currentRegion ??
        LanguageService().locale.countryCode ??
        "US";
  }

  String getLanguageCode() {
    return LanguageService().locale.languageCode;
  }

  Uri _buildUri(ApiVersion version, String endpoint) {
    final String baseUrl = version == ApiVersion.v3
        ? UrlConstants.tmdbApiV3Url
        : UrlConstants.tmdbApiV4Url;
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    return Uri.parse('$cleanBase$cleanEndpoint');
  }

  Future<Duration> _handleRetry(
      String exceptionName, Duration delay, Duration maxDelay) async {
    debugPrint('$exceptionName: retrying in ${delay.inSeconds} seconds...');
    await AppLifecycleService.instance.waitUntilResumed();
    await Future.delayed(delay);
    return (delay * 2).compareTo(maxDelay) < 0 ? delay * 2 : maxDelay;
  }

  bool _isTerminalOfflineError(Object error) {
    final msg = error.toString().toLowerCase();
    return msg.contains('network is unreachable') ||
        msg.contains('no route to host');
  }

  Future<dynamic> get(
    String query, {
    ApiVersion version = ApiVersion.v3,
    String accessToken = '',
  }) async {
    if (!await NetworkService.hasNetworkInterface()) {
      throw const SocketException('No network connection');
    }

    final token = accessToken.isEmpty || version == ApiVersion.v3
        ? dotenv.env[AppConstants.tmdbApiRat]
        : accessToken;
    final uri = _buildUri(version, query);

    const Duration initialDelay = Duration(milliseconds: _initialDelayMs);
    const Duration maxDelay = Duration(milliseconds: _maxDelayMs);
    Duration delay = initialDelay;

    while (_rateLimitCooldownUntil != null &&
        DateTime.now().isBefore(_rateLimitCooldownUntil!)) {
      final remaining = _rateLimitCooldownUntil!.difference(DateTime.now());
      await Future.delayed(remaining.isNegative ? Duration.zero : remaining);
    }

    while (_requestCount >= _maxRequestsCount) {
      await Future.delayed(initialDelay);
    }

    _requestCount++;

    try {
      int retryCount = 0;

      while (retryCount < _maxRetries) {
        try {
          // Running in a browser http.get doesn't return a response for a non valid (2xx) server response.
          // It sends an exception instead. Use android for debugging.
          final response = await http.get(uri, headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          }).timeout(_requestTimeout);

          if (response.statusCode == 429) {
            final retryAfterHeader = response.headers['retry-after'];
            final retrySeconds = int.tryParse(retryAfterHeader ?? '');
            final waitDuration = retrySeconds != null && retrySeconds > 0
                ? Duration(seconds: retrySeconds)
                : const Duration(seconds: 2);
            _rateLimitCooldownUntil = DateTime.now().add(waitDuration);
            retryCount++;
            if (retryCount >= _maxRetries) break;
            delay = await _handleRetry(
                'TmdbBaseService get status 429', waitDuration, maxDelay);
            continue;
          }

          if (response.statusCode >= 500 && response.statusCode < 600) {
            retryCount++;
            if (retryCount >= _maxRetries) {
              return response;
            }
            delay = await _handleRetry(
                'TmdbBaseService get status ${response.statusCode}',
                delay,
                maxDelay);
            continue;
          }

          return response;
        } catch (error, stackTrace) {
          final isTransient = error is http.ClientException ||
              error is HandshakeException ||
              error is SocketException ||
              error is TimeoutException;

          if (!isTransient) {
            ErrorService.log(error, stackTrace: stackTrace);
            rethrow;
          }

          final hasInterface = await NetworkService.hasNetworkInterface();
          if (!hasInterface || _isTerminalOfflineError(error)) {
            rethrow;
          }

          retryCount++;
          if (retryCount >= _maxRetries) {
            rethrow;
          }

          delay = await _handleRetry(
            error.runtimeType.toString(),
            delay,
            maxDelay,
          );
        }
      }

      throw HttpException(
          'TmdbBaseService get failed after $_maxRetries retries for $uri');
    } finally {
      _requestCount--;
    }
  }

  Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> body, {
    ApiVersion version = ApiVersion.v3,
    String accessToken = '',
  }) async {
    try {
      final token = accessToken.isEmpty || version == ApiVersion.v3
          ? dotenv.env[AppConstants.tmdbApiRat]
          : accessToken;
      final uri = _buildUri(version, endpoint);

      return await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
    } catch (error, stackTrace) {
      final message = 'TmdbBaseService post Error: ${error.toString()}';
      ErrorService.log(
        error,
        stackTrace: stackTrace,
      );
      throw HttpException(message);
    }
  }

  Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> body, {
    ApiVersion version = ApiVersion.v3,
    String accessToken = '',
  }) async {
    try {
      final token = accessToken.isEmpty || version == ApiVersion.v3
          ? dotenv.env[AppConstants.tmdbApiRat]
          : accessToken;
      final uri = _buildUri(version, endpoint);

      return await http
          .put(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
    } catch (error, stackTrace) {
      final message = 'TmdbBaseService put Error: ${error.toString()}';
      ErrorService.log(
        error,
        stackTrace: stackTrace,
      );
      throw HttpException(message);
    }
  }

  Future<dynamic> delete(
    String endpoint, {
    Map<String, dynamic>? body,
    ApiVersion version = ApiVersion.v3,
    String accessToken = '',
  }) async {
    try {
      final token = accessToken.isEmpty || version == ApiVersion.v3
          ? dotenv.env[AppConstants.tmdbApiRat]
          : accessToken;
      final uri = _buildUri(version, endpoint);

      return await http
          .delete(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 10));
    } catch (error, stackTrace) {
      final message = 'TmdbBaseService delete Error: ${error.toString()}';
      ErrorService.log(
        error,
        stackTrace: stackTrace,
      );
      throw HttpException(message);
    }
  }
}
