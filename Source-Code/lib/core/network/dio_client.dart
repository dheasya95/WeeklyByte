import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';

/// Shared Dio HTTP client configured for the WeeklyByte FastAPI backend.
Dio createDioClient({String baseUrl = AppConstants.apiBaseUrl}) {
  return Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: AppConstants.apiTimeout,
      receiveTimeout: AppConstants.apiTimeout,
      headers: const {
        'Accept': 'application/json',
      },
    ),
  );
}

final dioProvider = Provider<Dio>((ref) => createDioClient());
