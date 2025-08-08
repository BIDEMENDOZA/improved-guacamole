import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:get/get.dart';

class FirebaseService extends GetxService {
  late final FirebaseRemoteConfig _remoteConfig;

  String get keyRequest => _remoteConfig.getString('key_request');
  String get keyResponse => _remoteConfig.getString('key_response');
  String get username => _remoteConfig.getString('username');
  String get password => _remoteConfig.getString('password');

  Future<void> initialize() async {
    _remoteConfig = FirebaseRemoteConfig.instance;
    
    await _remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(minutes: 1),
      minimumFetchInterval: const Duration(hours: 1),
    ));

    await _remoteConfig.setDefaults({
      'key_request': '8ab8305c9e074ea1283abded33064415',
      'key_response': '44724c66b53e3eae3445ffc941ccabf3',
      'username': 'SoftToken-Strat',
      'password': 'db2aee8dac1fb3ad1fa6ba3dbd7622e0',
    });

    try {
      await _remoteConfig.fetchAndActivate();
    } catch (e) {
      print('Error fetching remote config: $e');
    }
  }
}