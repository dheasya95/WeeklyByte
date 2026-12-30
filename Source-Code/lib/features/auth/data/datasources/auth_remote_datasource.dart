import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/user_entity.dart';

class AuthSession {
  const AuthSession({required this.accessToken, required this.user});

  final String accessToken;
  final UserEntity user;
}

/// Integrates with FastAPI `/api/v1/auth/register`, `/login`, and `/me`.
class AuthRemoteDataSource {
  AuthRemoteDataSource({
    ApiClient? apiClient,
    http.Client? httpClient,
  })  : _apiClient = apiClient ?? const ApiClient(),
        _httpClient = httpClient ?? http.Client();

  final ApiClient _apiClient;
  final http.Client _httpClient;

  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    return _postForSession(
      '/auth/login',
      body: {
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );
  }

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
    String role = 'customer',
  }) async {
    return _postForSession(
      '/auth/register',
      body: {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'role': role,
      },
    );
  }

  Future<UserEntity> fetchCurrentUser(String accessToken) async {
    try {
      final response = await _httpClient
          .get(
            _apiClient.resolve('/auth/me'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return UserEntity.fromJson(decoded);
      }
      throw AuthFailure(_extractDetail(response.body, 'Session expired.'));
    } on TimeoutException {
      throw const NetworkFailure('Request timed out. Check your backend server.');
    } on http.ClientException {
      throw const NetworkFailure(
        'Cannot reach the WeeklyByte API. Ensure FastAPI is running.',
      );
    }
  }

  Future<AuthSession> _postForSession(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _httpClient
          .post(
            _apiClient.resolve(path),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final token = decoded['access_token'] as String;
        final userMap = decoded['user'] as Map<String, dynamic>;
        return AuthSession(
          accessToken: token,
          user: UserEntity.fromJson(userMap),
        );
      }
      throw AuthFailure(
        _extractDetail(response.body, 'Authentication failed (${response.statusCode}).'),
      );
    } on TimeoutException {
      throw const NetworkFailure('Request timed out. Check your backend server.');
    } on http.ClientException {
      throw const NetworkFailure(
        'Cannot reach the WeeklyByte API. Ensure FastAPI is running.',
      );
    }
  }

  String _extractDetail(String body, String fallback) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
        final detail = decoded['detail'];
        if (detail is String) return detail;
        if (detail is List && detail.isNotEmpty) {
          final first = detail.first;
          if (first is Map<String, dynamic> && first['msg'] is String) {
            return first['msg'] as String;
          }
        }
      }
    } catch (_) {
      // Ignore JSON parsing errors and return fallback.
    }
    return fallback;
  }
}
