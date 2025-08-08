import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../models/digimon.dart';
import 'firebase_service.dart';
import 'crypto_service.dart';

class ApiService extends GetxService {
  late final Dio _dio;
  final FirebaseService _firebaseService = Get.find();

  @override
  void onInit() {
    super.onInit();
    _dio = Dio();
    _dio.options.baseUrl = 'http://34.160.137.130/v1';
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final credentials = '${_firebaseService.username}:${_firebaseService.password}';
        final encoded = base64Encode(utf8.encode(credentials));
        options.headers['Authorization'] = 'Basic $encoded';
        options.headers['Content-Type'] = 'application/json';
        handler.next(options);
      },
    ));
  }

  Future<String> getSoftToken() async {
    try {
      final response = await _dio.get('/softtoken');
      if (response.data['Success'] == true) {
        return response.data['Response'] ?? '';
      } else {
        throw Exception(response.data['Message'] ?? 'Failed to get soft token');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Invalid credentials');
      }
      throw Exception('Failed to get soft token: ${e.message}');
    }
  }

  Future<Digimon?> getDigimon({
    required String otp,
    required String encryptedKey,
    required String nickname,
  }) async {
    try {
      final encryptedKeyForRequest = await CryptoService.encrypt(
        encryptedKey,
        _firebaseService.keyRequest,
      );

      final response = await _dio.post('/digimon', data: {
        'username': nickname,  // API expects 'username' parameter
        'otp': otp,
        'encryptedKey': encryptedKeyForRequest,
      });

      if (response.data['Success'] == true) {
        return Digimon.fromJson(response.data['Response']);
      } else {
        final message = response.data['Response'] ?? response.data['Message'] ?? 'Unknown error';
        throw Exception(message);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        final errorData = e.response?.data;
        if (errorData != null && errorData['Response'] != null) {
          throw Exception(errorData['Response']);
        } else if (errorData != null && errorData['Message'] != null) {
          throw Exception(errorData['Message']);
        }
        throw Exception('Invalid OTP or request');
      } else if (e.response?.statusCode == 401) {
        throw Exception('Invalid credentials');
      }
      throw Exception('Failed to get Digimon: ${e.message}');
    }
  }
}