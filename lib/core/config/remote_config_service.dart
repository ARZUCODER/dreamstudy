import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RemoteConfigService {
  final FirebaseRemoteConfig _remoteConfig;

  RemoteConfigService(this._remoteConfig);

  Future<void> init() async {
    await _remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(minutes: 1),
      minimumFetchInterval: const Duration(hours: 1),
    ));

    await _remoteConfig.setDefaults({
      'gemini_api_key': '',
      'show_ugc_ads': false,
      'ai_daily_limit': 3,
    });

    try {
      await _remoteConfig.fetchAndActivate();
    } catch (e) {
      // Ignore fetch errors, use defaults
    }
  }

  String get geminiApiKey => _remoteConfig.getString('gemini_api_key');
  bool get showUgcAds => _remoteConfig.getBool('show_ugc_ads');
  int get aiDailyLimit => _remoteConfig.getInt('ai_daily_limit');
}

final remoteConfigProvider = Provider<RemoteConfigService>((ref) {
  return RemoteConfigService(FirebaseRemoteConfig.instance);
});