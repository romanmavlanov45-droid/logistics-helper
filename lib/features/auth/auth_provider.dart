import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/config/app_config.dart';
import '../../core/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  String? _token;
  UserModel? _user;
  String? _lastOtpDebugCode;
  String? _lastRequestDebug;

  bool get isLoading => _isLoading;
  String? get error => _error;
  UserModel? get user => _user;
  String? get lastOtpDebugCode => _lastOtpDebugCode;
  String? get lastRequestDebug => _lastRequestDebug;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  AuthProvider() {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    _token = await ApiClient.instance.getToken();
    if (_token != null) {
      await fetchProfile();
    }
    notifyListeners();
  }

  Future<bool> requestOtp(String phone, {BuildContext? context}) async {
    _setLoading(true);
    try {
      const path = '/auth/request-otp';
      final baseUrl = ApiClient.instance.dio.options.baseUrl;
      final debugLine = '📤 Отправка: POST $baseUrl$path';
      _lastRequestDebug = debugLine;
      // ignore: avoid_print
      print(debugLine);
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(debugLine),
            duration: const Duration(seconds: 8),
          ),
        );
      }
      final response = await ApiClient.instance.post(
        path,
        data: {'phone': phone},
      );
      final data = response.data;
      if (data is Map) {
        final code = data['debugCode']?.toString();
        _lastOtpDebugCode =
            (code != null && code.isNotEmpty) ? code : null;
      } else {
        _lastOtpDebugCode = null;
      }
      _error = null;
      return true;
    } catch (e) {
      _lastOtpDebugCode = null;
      final details = _formatError(e);
      _error = _lastRequestDebug != null
          ? '$_lastRequestDebug\n$details'
          : details;
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_error!),
            duration: const Duration(seconds: 10),
            action: SnackBarAction(label: 'OK', onPressed: () {}),
          ),
        );
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  String _formatError(Object e) {
    if (e is DioException) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      String? serverMessage;
      if (data is Map && data['message'] != null) {
        final msg = data['message'];
        serverMessage = msg is List ? msg.join('; ') : msg.toString();
      }
      serverMessage ??= e.message;
      final base = AppConfig.apiBaseUrl;
      if (status != null) {
        return 'Ошибка $status: ${serverMessage ?? e.type.name}\nAPI: $base';
      }
      return 'Сеть: ${serverMessage ?? e.type.name}\nAPI: $base';
    }
    return e.toString();
  }

  Future<bool> verifyOtp(String phone, String code) async {
    _setLoading(true);
    try {
      final response = await ApiClient.instance.post(
        '/auth/verify-otp',
        data: {
          'phone': phone,
          'code': code,
          'role': 'driver',
          'agreedToTerms': true,
        },
      );
      final data = response.data as Map<String, dynamic>;
      _token = data['accessToken'] as String? ??
          data['access_token'] as String?;
      await ApiClient.instance.setToken(_token);
      if (data['user'] != null) {
        _user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      } else {
        await fetchProfile();
      }
      _error = null;
      return true;
    } catch (e) {
      _error = _formatError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchProfile() async {
    try {
      final response = await ApiClient.instance.get('/users/me');
      _user = UserModel.fromJson(response.data as Map<String, dynamic>);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    await ApiClient.instance.setToken(null);
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
