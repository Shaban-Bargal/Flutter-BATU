import 'package:dio/dio.dart';

/// The signed-in session for the store API.
///
/// The backend authenticates with an httpOnly JWT cookie (`token`) that it
/// sets on /api/user/login and /api/user/register. A Flutter client has to
/// carry that cookie itself, so the session keeps the token from the
/// `set-cookie` header and replays it on every later request.
class ApiSession {
  ApiSession._();

  static final ApiSession instance = ApiSession._();

  String? _cookie;
  String? userName;
  String? userEmail;

  bool get isSignedIn => _cookie != null;

  String? get cookieHeader => _cookie;

  /// Reads the token out of a login or register response and remembers who
  /// signed in.
  void capture(Response<dynamic> response) {
    final Object? raw = response.headers.map['set-cookie'];
    if (raw is List) {
      for (final Object? value in raw) {
        final String cookie = value.toString().split(';').first.trim();
        if (cookie.startsWith('token=')) _cookie = cookie;
      }
    }

    final Object? data = response.data;
    if (data is Map && data['user'] is Map) {
      final Map<dynamic, dynamic> user = data['user'] as Map<dynamic, dynamic>;
      userName = user['name']?.toString();
      userEmail = user['email']?.toString();
    }
  }

  void clear() {
    _cookie = null;
    userName = null;
    userEmail = null;
  }
}

/// One Dio setup for the whole app: JSON in, JSON out, and the session cookie
/// attached when there is one.
Dio buildDio() {
  final Dio dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: <String, dynamic>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        final String? cookie = ApiSession.instance.cookieHeader;
        if (cookie != null) options.headers['Cookie'] = cookie;
        handler.next(options);
      },
    ),
  );

  return dio;
}
