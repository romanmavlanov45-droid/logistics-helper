import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';
import '../models/cargo_order.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const _tokenKey = 'auth_token';
  final _storage = const FlutterSecureStorage();

  late final Dio dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    ),
  )..interceptors.addAll([
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Always use current .env / dart-define base URL.
          options.baseUrl = AppConfig.apiBaseUrl;

          final token = await _storage.read(key: _tokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          final method = options.method.toUpperCase();
          final fullUrl = options.uri.toString();
          // ignore: avoid_print
          print('🌐 API $method $fullUrl');
          // ignore: avoid_print
          print('🌐 body: ${options.data}');

          handler.next(options);
        },
      ),
      InterceptorsWrapper(
        onResponse: (response, handler) {
          final body = response.data;
          if (body is Map<String, dynamic> && body.containsKey('success')) {
            if (body['success'] != true) {
              handler.reject(
                DioException(
                  requestOptions: response.requestOptions,
                  message: body['message']?.toString() ?? 'API error',
                ),
              );
              return;
            }
            response.data = body['data'];
          }
          handler.next(response);
        },
        onError: (error, handler) {
          final data = error.response?.data;
          if (data is Map && data['message'] != null) {
            error = DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              message: data['message'].toString(),
            );
          }
          handler.next(error);
        },
      ),
    ]);

  Future<void> setToken(String? token) async {
    if (token == null || token.isEmpty) {
      await _storage.delete(key: _tokenKey);
    } else {
      await _storage.write(key: _tokenKey, value: token);
    }
  }

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? queryParameters}) =>
      dio.get<T>(path, queryParameters: queryParameters);

  Future<Response<T>> post<T>(String path, {dynamic data}) =>
      dio.post<T>(path, data: data);

  Future<Response<T>> patch<T>(String path, {dynamic data}) =>
      dio.patch<T>(path, data: data);

  Future<Response<T>> put<T>(String path, {dynamic data}) =>
      dio.put<T>(path, data: data);

  Future<Response<T>> delete<T>(String path) => dio.delete<T>(path);

  // ——— Orders (прокси /orders) ———

  Future<CargoOrder> createOrder(Map<String, dynamic> data) async {
    final response = await post<Map<String, dynamic>>('/orders', data: data);
    return CargoOrder.fromJson(response.data!);
  }

  Future<List<CargoOrder>> getOrders({
    String? from,
    String? to,
    num? minPrice,
    num? maxPrice,
  }) async {
    final hasFilters = (from?.isNotEmpty ?? false) ||
        (to?.isNotEmpty ?? false) ||
        minPrice != null ||
        maxPrice != null;

    if (hasFilters) {
      try {
        final response = await get<dynamic>(
          '/orders/filter',
          queryParameters: {
            if (from != null && from.isNotEmpty) 'from': from,
            if (to != null && to.isNotEmpty) 'to': to,
            if (minPrice != null) 'minPrice': minPrice,
            if (maxPrice != null) 'maxPrice': maxPrice,
          },
        );
        return _parseOrderList(response.data);
      } on DioException catch (e) {
        if (e.response?.statusCode != 404) rethrow;
      }
    }

    final response = await get<dynamic>('/orders');
    return _parseOrderList(response.data);
  }

  Future<CargoOrder> getOrder(String id) async {
    final response = await get<Map<String, dynamic>>('/orders/$id');
    return CargoOrder.fromJson(response.data!);
  }

  Future<CargoOrder> updateDriverLocation(
    String orderId,
    double lat,
    double lng,
  ) async {
    final response = await patch<Map<String, dynamic>>(
      '/orders/$orderId/driver-location',
      data: {'lat': lat, 'lng': lng},
    );
    return CargoOrder.fromJson(response.data!);
  }

  Future<CargoOrder> updateMovementStatus(String orderId, String status) async {
    final response = await patch<Map<String, dynamic>>(
      '/orders/$orderId/movement-status',
      data: {'status': status},
    );
    return CargoOrder.fromJson(response.data!);
  }

  Future<CargoOrder> releaseOrder(String orderId) async {
    final response = await patch<Map<String, dynamic>>('/orders/$orderId/release');
    return CargoOrder.fromJson(response.data!);
  }

  Future<CargoOrder> refundOrder(String orderId) async {
    final response = await patch<Map<String, dynamic>>('/orders/$orderId/refund');
    return CargoOrder.fromJson(response.data!);
  }

  List<CargoOrder> _parseOrderList(dynamic data) {
    if (data is List) {
      return data
          .map((e) => CargoOrder.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
