import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/digimon.dart';
import '../services/firebase_service.dart';
import '../services/api_service.dart';
import '../services/crypto_service.dart';
import '../services/otp_service.dart';

class AppController extends GetxController {
  final FirebaseService _firebaseService = Get.find();
  late final ApiService _apiService;
  static const _storage = FlutterSecureStorage();

  final Rx<Digimon?> currentDigimon = Rx<Digimon?>(null);
  final RxString currentOTP = ''.obs;
  final RxInt remainingSeconds = 30.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString nickname = 'DigimonTrainer'.obs;

  String? _decryptedKey;
  Timer? _otpTimer;
  Timer? _digimonTimer;

  @override
  void onInit() {
    super.onInit();
    _apiService = Get.put(ApiService());
    _initializeApp();
  }

  @override
  void onClose() {
    _otpTimer?.cancel();
    _digimonTimer?.cancel();
    super.onClose();
  }

  Future<void> _initializeApp() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _loadDecryptedKey();
      if (_decryptedKey != null) {
        await _startOTPGeneration();
        // Wait a bit to ensure OTP is generated before first Digimon fetch
        await Future.delayed(const Duration(milliseconds: 500));
        _startDigimonFetching();
      }
    } catch (e) {
      errorMessage.value = 'Initialization error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadDecryptedKey() async {
    try {
      String? storedKey = await _storage.read(key: 'decrypted_key');
      
      if (storedKey == null) {
        final encryptedKey = await _apiService.getSoftToken();
        if (encryptedKey.isNotEmpty) {
          storedKey = await CryptoService.decryptFromBase64(
            encryptedKey,
            _firebaseService.keyResponse,
          );
          await _storage.write(key: 'decrypted_key', value: storedKey);
        }
      }
      
      _decryptedKey = storedKey;
    } catch (e) {
      throw Exception('Failed to load decrypted key: $e');
    }
  }

  Future<void> _startOTPGeneration() async {
    if (_decryptedKey == null) return;

    await _generateNewOTP();
    
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      remainingSeconds.value = await OTPService.getRemainingSeconds();
      
      if (remainingSeconds.value <= 1) {
        await _generateNewOTP();
        // Fetch Digimon immediately after OTP refresh to stay in sync
        _fetchDigimon();
      }
    });
  }

  Future<void> _generateNewOTP() async {
    if (_decryptedKey == null) return;
    
    try {
      currentOTP.value = await OTPService.generateTOTP(_decryptedKey!);
      remainingSeconds.value = await OTPService.getRemainingSeconds();
    } catch (e) {
      errorMessage.value = 'Failed to generate OTP: $e';
    }
  }

  void _startDigimonFetching() {
    // Initial fetch - cancel separate timer since Digimon fetching is now synced with OTP refresh
    _digimonTimer?.cancel();
    _fetchDigimon();
  }

  Future<void> _fetchDigimon() async {
    if (_decryptedKey == null) return;

    try {
      errorMessage.value = '';
      
      // Always generate fresh OTP for each request to avoid "OTP used previously" error
      final freshOTP = await OTPService.generateTOTP(_decryptedKey!);
      
      final digimon = await _apiService.getDigimon(
        otp: freshOTP,
        encryptedKey: _decryptedKey!,  // Use decrypted key directly
        nickname: nickname.value,
      );
      
      if (digimon != null) {
        currentDigimon.value = digimon;
      }
    } catch (e) {
      errorMessage.value = 'Failed to fetch Digimon: $e';
    }
  }

  void updateNickname(String newNickname) {
    nickname.value = newNickname;
  }

  Future<void> refreshDigimon() async {
    await _fetchDigimon();
  }

  Future<void> resetApp() async {
    await _storage.delete(key: 'decrypted_key');
    _decryptedKey = null;
    currentDigimon.value = null;
    currentOTP.value = '';
    _otpTimer?.cancel();
    _digimonTimer?.cancel();
    await _initializeApp();
  }
}