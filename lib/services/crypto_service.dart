import 'package:flutter/services.dart';
import 'dart:convert';

class CryptoService {
  static const MethodChannel _channel = MethodChannel('crypto_channel');

  static Future<String> decryptNative(String encryptedData, String key) async {
    try {
      final result = await _channel.invokeMethod('decrypt', {
        'data': encryptedData,
        'key': key,
      });
      return result;
    } on PlatformException catch (e) {
      throw Exception('Failed to decrypt: ${e.message}');
    }
  }

  static Future<String> encryptNative(String plaintext, String key) async {
    try {
      final result = await _channel.invokeMethod('encrypt', {
        'data': plaintext,
        'key': key,
      });
      return result;
    } on PlatformException catch (e) {
      throw Exception('Failed to encrypt: ${e.message}');
    }
  }

  static Future<String> encrypt(String plaintext, String key) async {
    final result = await encryptNative(plaintext, key);
    // Convert hex format to Base64 format for API compatibility
    return _convertHexToBase64(result);
  }

  static Future<String> decryptFromBase64(String base64Data, String key) async {
    try {
      // Convert Base64 format to hex format for native processing
      String hexData = _convertBase64ToHex(base64Data);
      return await decryptNative(hexData, key);
    } catch (e) {
      throw Exception('Failed to decrypt from base64: $e');
    }
  }

  static String _convertBase64ToHex(String base64Data) {
    try {
      if (base64Data.contains(':')) {
        final parts = base64Data.split(':');
        if (parts.length == 2) {
          // Convert each Base64 part to hex
          final ivBytes = base64Decode(parts[0]);
          final encryptedBytes = base64Decode(parts[1]);
          
          final ivHex = ivBytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
          final encryptedHex = encryptedBytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
          
          return '$ivHex:$encryptedHex';
        }
      }
      return base64Data; // Return as-is if not in expected format
    } catch (e) {
      return base64Data; // Return original on error
    }
  }

  static String _convertHexToBase64(String hexData) {
    try {
      if (hexData.contains(':')) {
        final parts = hexData.split(':');
        if (parts.length == 2) {
          // Convert each hex part to Base64
          final ivBytes = <int>[];
          final encryptedBytes = <int>[];
          
          // Convert IV hex to bytes
          for (int i = 0; i < parts[0].length; i += 2) {
            ivBytes.add(int.parse(parts[0].substring(i, i + 2), radix: 16));
          }
          
          // Convert encrypted hex to bytes
          for (int i = 0; i < parts[1].length; i += 2) {
            encryptedBytes.add(int.parse(parts[1].substring(i, i + 2), radix: 16));
          }
          
          final ivBase64 = base64Encode(ivBytes);
          final encryptedBase64 = base64Encode(encryptedBytes);
          
          return '$ivBase64:$encryptedBase64';
        }
      }
      return hexData; // Return as-is if not in expected format
    } catch (e) {
      return hexData; // Return original on error
    }
  }
}