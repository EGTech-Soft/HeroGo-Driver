import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tayer_delivery/api/api_client.dart';
import 'package:tayer_delivery/features/splash/domain/repositories/splash_repository_interface.dart';
import 'package:tayer_delivery/util/app_constants.dart';

class SplashRepository implements SplashRepositoryInterface {
  static const String _configCacheKey = 'startup_config_cache_v1';
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  SplashRepository({required this.apiClient, required this.sharedPreferences});

  @override
  Future<Response> getConfigData() async {
    final String? cachedConfig = sharedPreferences.getString(_configCacheKey);
    if (cachedConfig != null && cachedConfig.isNotEmpty) {
      try {
        final dynamic body = jsonDecode(cachedConfig);
        unawaited(_refreshConfigCache());
        return Response(statusCode: 200, body: body);
      } catch (_) {
        await sharedPreferences.remove(_configCacheKey);
      }
    }

    return _fetchAndCacheConfig();
  }

  Future<Response> _fetchAndCacheConfig() async {
    final Response response = await apiClient.getData(
      AppConstants.configUri,
      timeout: 5,
    );
    if (response.statusCode == 200 && response.body != null) {
      await sharedPreferences.setString(
        _configCacheKey,
        jsonEncode(response.body),
      );
    }
    return response;
  }

  Future<void> _refreshConfigCache() async {
    await _fetchAndCacheConfig();
  }

  @override
  Future<bool> initSharedData() async {
    if (!sharedPreferences.containsKey(AppConstants.theme)) {
      await sharedPreferences.setBool(AppConstants.theme, false);
    }
    if (!sharedPreferences.containsKey(AppConstants.countryCode)) {
      await sharedPreferences.setString(
        AppConstants.countryCode,
        AppConstants.languages[0].countryCode!,
      );
    }
    if (!sharedPreferences.containsKey(AppConstants.languageCode)) {
      await sharedPreferences.setString(
        AppConstants.languageCode,
        AppConstants.languages[0].languageCode!,
      );
    }
    if (!sharedPreferences.containsKey(AppConstants.notification)) {
      await sharedPreferences.setBool(AppConstants.notification, true);
    }
    if (!sharedPreferences.containsKey(AppConstants.notificationCount)) {
      await sharedPreferences.setInt(AppConstants.notificationCount, 0);
    }
    if (!sharedPreferences.containsKey(AppConstants.ignoreList)) {
      await sharedPreferences.setStringList(AppConstants.ignoreList, []);
    }
    return true;
  }

  @override
  Future<bool> removeSharedData() {
    return sharedPreferences.clear();
  }

  @override
  Future add(value) {
    throw UnimplementedError();
  }

  @override
  Future delete(int? id) {
    throw UnimplementedError();
  }

  @override
  Future get(int? id) {
    throw UnimplementedError();
  }

  @override
  Future getList() {
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body) {
    throw UnimplementedError();
  }
}
