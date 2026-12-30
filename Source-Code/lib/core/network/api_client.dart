import '../constants/app_constants.dart';

/// Lightweight contract for HTTP communication with the FastAPI backend.
class ApiClient {
  const ApiClient({this.baseUrl = AppConstants.apiBaseUrl});

  final String baseUrl;

  Uri resolve(String path) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$normalized');
  }
}
