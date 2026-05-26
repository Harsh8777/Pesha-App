import 'dart:async';

/// Base API service with interceptor pattern, authentication,
/// and error handling. Ready for backend integration.
///
/// Establishes patterns for:
/// - Base URL configuration
/// - Request/response interceptors
/// - Auth token injection
/// - Standard HTTP methods (GET, POST, PUT, DELETE)
/// - Unified error handling
class ApiService {
  ApiService({
    required this.baseUrl,
    this.timeout = const Duration(seconds: 30),
  });

  /// Base URL for all API requests.
  final String baseUrl;

  /// Request timeout duration.
  final Duration timeout;

  /// Auth token for authenticated requests.
  String? _authToken;

  /// Request interceptors run before each request.
  final List<RequestInterceptor> _requestInterceptors = [];

  /// Response interceptors run after each response.
  final List<ResponseInterceptor> _responseInterceptors = [];

  /// Set the authentication token.
  void setAuthToken(String? token) {
    _authToken = token;
  }

  /// Add a request interceptor.
  void addRequestInterceptor(RequestInterceptor interceptor) {
    _requestInterceptors.add(interceptor);
  }

  /// Add a response interceptor.
  void addResponseInterceptor(ResponseInterceptor interceptor) {
    _responseInterceptors.add(interceptor);
  }

  /// Make a GET request.
  ///
  /// [path] - API endpoint path (appended to baseUrl).
  /// [queryParameters] - Optional URL query parameters.
  /// [headers] - Optional additional headers.
  Future<ApiResponse> get(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final request = ApiRequest(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      headers: _buildHeaders(headers),
    );
    return _executeRequest(request);
  }

  /// Make a POST request.
  ///
  /// [path] - API endpoint path.
  /// [body] - Request body (will be JSON-encoded).
  /// [headers] - Optional additional headers.
  Future<ApiResponse> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final request = ApiRequest(
      method: 'POST',
      path: path,
      body: body,
      headers: _buildHeaders(headers),
    );
    return _executeRequest(request);
  }

  /// Make a PUT request.
  ///
  /// [path] - API endpoint path.
  /// [body] - Request body (will be JSON-encoded).
  /// [headers] - Optional additional headers.
  Future<ApiResponse> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final request = ApiRequest(
      method: 'PUT',
      path: path,
      body: body,
      headers: _buildHeaders(headers),
    );
    return _executeRequest(request);
  }

  /// Make a DELETE request.
  ///
  /// [path] - API endpoint path.
  /// [headers] - Optional additional headers.
  Future<ApiResponse> delete(
    String path, {
    Map<String, String>? headers,
  }) async {
    final request = ApiRequest(
      method: 'DELETE',
      path: path,
      headers: _buildHeaders(headers),
    );
    return _executeRequest(request);
  }

  /// Build headers with auth token injection.
  Map<String, String> _buildHeaders(Map<String, String>? additional) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }

    if (additional != null) {
      headers.addAll(additional);
    }

    return headers;
  }

  /// Execute the request with interceptors and error handling.
  Future<ApiResponse> _executeRequest(ApiRequest request) async {
    // Run request interceptors
    var processedRequest = request;
    for (final interceptor in _requestInterceptors) {
      processedRequest = await interceptor.onRequest(processedRequest);
    }

    try {
      // TODO: Replace with actual HTTP client (http, dio, etc.)
      // This is a stub that simulates network behavior
      await Future.delayed(const Duration(milliseconds: 200));

      final response = ApiResponse(
        statusCode: 200,
        body: {},
        headers: {},
      );

      // Run response interceptors
      var processedResponse = response;
      for (final interceptor in _responseInterceptors) {
        processedResponse =
            await interceptor.onResponse(processedResponse);
      }

      return processedResponse;
    } on TimeoutException {
      throw ApiException(
        statusCode: 408,
        message: 'Request timed out',
        endpoint: '${request.method} ${request.path}',
      );
    } catch (e) {
      throw ApiException(
        statusCode: 0,
        message: 'Network error: $e',
        endpoint: '${request.method} ${request.path}',
      );
    }
  }
}

/// Represents an API request.
class ApiRequest {
  const ApiRequest({
    required this.method,
    required this.path,
    this.body,
    this.queryParameters,
    this.headers = const {},
  });

  final String method;
  final String path;
  final Map<String, dynamic>? body;
  final Map<String, String>? queryParameters;
  final Map<String, String> headers;

  /// Create a copy with modified fields.
  ApiRequest copyWith({
    String? method,
    String? path,
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) {
    return ApiRequest(
      method: method ?? this.method,
      path: path ?? this.path,
      body: body ?? this.body,
      queryParameters: queryParameters ?? this.queryParameters,
      headers: headers ?? this.headers,
    );
  }
}

/// Represents an API response.
class ApiResponse {
  const ApiResponse({
    required this.statusCode,
    required this.body,
    this.headers = const {},
  });

  final int statusCode;
  final dynamic body;
  final Map<String, String> headers;

  /// Whether the response indicates success (2xx).
  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  /// Decode body as typed map.
  Map<String, dynamic> get bodyAsMap => body as Map<String, dynamic>;

  /// Decode body as typed list.
  List<dynamic> get bodyAsList => body as List<dynamic>;
}

/// API exception with status code and context.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.endpoint,
    this.responseBody,
  });

  final int statusCode;
  final String message;
  final String? endpoint;
  final dynamic responseBody;

  /// Whether this is an authentication error.
  bool get isAuthError => statusCode == 401;

  /// Whether this is a forbidden error.
  bool get isForbidden => statusCode == 403;

  /// Whether this is a not found error.
  bool get isNotFound => statusCode == 404;

  /// Whether this is a server error.
  bool get isServerError => statusCode >= 500;

  /// Whether this is a network/timeout error.
  bool get isNetworkError => statusCode == 0 || statusCode == 408;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Request interceptor interface.
abstract class RequestInterceptor {
  /// Process the request before sending.
  Future<ApiRequest> onRequest(ApiRequest request);
}

/// Response interceptor interface.
abstract class ResponseInterceptor {
  /// Process the response after receiving.
  Future<ApiResponse> onResponse(ApiResponse response);
}

/// Logging interceptor for debugging API calls.
class LoggingInterceptor implements RequestInterceptor, ResponseInterceptor {
  @override
  Future<ApiRequest> onRequest(ApiRequest request) async {
    // TODO: Log request details in debug mode
    return request;
  }

  @override
  Future<ApiResponse> onResponse(ApiResponse response) async {
    // TODO: Log response details in debug mode
    return response;
  }
}

/// Token refresh interceptor for handling expired tokens.
class TokenRefreshInterceptor implements ResponseInterceptor {
  TokenRefreshInterceptor({required this.onTokenExpired});

  final Future<String?> Function() onTokenExpired;

  @override
  Future<ApiResponse> onResponse(ApiResponse response) async {
    if (response.statusCode == 401) {
      // TODO: Attempt token refresh and retry request
      await onTokenExpired();
    }
    return response;
  }
}
