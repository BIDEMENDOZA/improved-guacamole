import 'package:auth_totp/auth_totp.dart';
import 'package:ntp/ntp.dart';

class OTPService {
  static Future<String> generateTOTP(String secret) async {
    // Use auth_totp library for TOTP generation (handles time internally)
    return AuthTOTP.generateTOTPCode(
      secretKey: secret,
      interval: 30,
    );
  }

  static Future<int> getRemainingSeconds() async {
    try {
      final DateTime networkTime = await _getNTPTime();
      final int timestamp = networkTime.millisecondsSinceEpoch ~/ 1000;
      return 30 - (timestamp % 30);
    } catch (e) {
      final int timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return 30 - (timestamp % 30);
    }
  }
  
  static Future<DateTime> _getNTPTime() async {
    try {
      return await NTP.now();
    } catch (e) {
      return DateTime.now();
    }
  }
}