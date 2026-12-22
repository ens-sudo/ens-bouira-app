import 'package:dio/dio.dart';
import '../config/app_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode = 0});
  final String message;
  final int statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.ajaxBase,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        responseType: ResponseType.json,
        headers: <String, String>{
          'Accept': 'application/json',
          'X-ENS-App': AppConfig.appVersion,
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio _dio;

  Future<Map<String, dynamic>> data(
    String route, {
    Map<String, dynamic>? query,
    String action = AppConfig.dataAction,
  }) async {
    final Map<String, dynamic> params = <String, dynamic>{
      'action': action,
      'route': route,
      if (query != null) ...query,
    };

    try {
      final Response<dynamic> res = await _dio.get<dynamic>(
        '',
        queryParameters: params,
      );
      return _unwrap(res);
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  Future<Map<String, dynamic>> post(
    String route, {
    Map<String, dynamic>? body,
    String action = AppConfig.pushAction,
  }) async {
    try {
      final Response<dynamic> res = await _dio.post<dynamic>(
        '',
        queryParameters: <String, dynamic>{'action': action, 'route': route},
        data: FormData.fromMap(body ?? <String, dynamic>{}),
      );
      return _unwrap(res);
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  Map<String, dynamic> _unwrap(Response<dynamic> res) {
    final dynamic raw = res.data;
    if (raw is! Map) {
      throw ApiException('استجابة غير صالحة من الخادم.');
    }
    final Map<String, dynamic> map = Map<String, dynamic>.from(raw);
    if (map['ok'] == true) {
      final dynamic payload = map['data'];
      if (payload is Map) {
        return Map<String, dynamic>.from(payload);
      }
      return <String, dynamic>{};
    }
    final dynamic err = map['error'];
    String message = 'حدث خطأ غير معروف.';
    if (err is Map && err['message'] != null) {
      message = err['message'].toString();
    }
    throw ApiException(message, statusCode: res.statusCode ?? 0);
  }

  ApiException _translate(DioException e) {
    final int code = e.response?.statusCode ?? 0;
    final dynamic raw = e.response?.data;

    if (raw is Map && raw['error'] is Map) {
      final Map<dynamic, dynamic> err =
          Map<dynamic, dynamic>.from(raw['error'] as Map);
      if (err['message'] != null) {
        return ApiException(err['message'].toString(), statusCode: code);
      }
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('انتهت مهلة الاتصال. تحقّق من الإنترنت.', statusCode: code);
      case DioExceptionType.connectionError:
        return ApiException('لا يوجد اتصال بالإنترنت.', statusCode: code);
      default:
        return ApiException('تعذّر الوصول إلى الخادم (رمز $code).', statusCode: code);
    }
  }
}
