import 'package:dio/dio.dart';

class ApiSession {
  ApiSession._();

  static final ApiSession instance = ApiSession._();

  String? _cookie;
  bool _signedIn = false;
  String? userName;
  String? userEmail;

  bool get isSignedIn => _signedIn;

  String? get cookieHeader => _cookie;

  void capture(Response<dynamic> response) {
    final Object? raw = response.headers.map['set-cookie'];
    if (raw is List) {
      for (final Object? value in raw) {
        final String cookie = value.toString().split(';').first.trim();
        if (cookie.startsWith('token=')) {
          _cookie = cookie;
          _signedIn = true;
        }
      }
    }

    final Object? data = response.data;
    if (data is Map && data['user'] is Map) {
      final Map<dynamic, dynamic> user = data['user'] as Map<dynamic, dynamic>;
      userName = user['name']?.toString();
      userEmail = user['email']?.toString();
      _signedIn = true;
    }
  }

  void clear() {
    _cookie = null;
    _signedIn = false;
    userName = null;
    userEmail = null;
  }
}

Dio buildDio() {
  final Dio dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: <String, dynamic>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      extra: <String, dynamic>{'withCredentials': true},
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
