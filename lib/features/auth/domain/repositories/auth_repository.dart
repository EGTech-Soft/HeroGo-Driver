import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tayer_delivery/api/api_client.dart';
import 'package:tayer_delivery/features/auth/domain/models/delivery_man_body_model.dart';
import 'package:tayer_delivery/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:tayer_delivery/util/app_constants.dart';
import '../models/car_type_model.dart';
import '../models/region_cities_model.dart';
import '../models/regions_model.dart';

class AuthRepository implements AuthRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  AuthRepository({required this.apiClient, required this.sharedPreferences});

  @override
  Future<Response> login(String phone, String password) async {
    try {
      return await apiClient.postData(AppConstants.loginUri, {
        "phone": phone,
        "password": password,
      }, handleError: false);
    } catch (e) {
      log('Error logging in: $e');
      return Response(statusCode: 500, body: {'message': e.toString()});
    }
  }

  @override
  Future<bool> registerDeliveryMan(
    DeliveryManBodyModel deliveryManBody,
    List<MultipartBody> multiParts,
  ) async {
    Response response = await apiClient.postMultipartData(
      AppConstants.dmRegisterUri,
      deliveryManBody.toJson(),
      multiParts,
    );
    return (response.statusCode == 200);
  }

  @override
  Future<List<CarTypeModel>?> getList() async {
    List<CarTypeModel>? vehicles;
    Response response = await apiClient.getData(
      AppConstants.getCarType,
    ); //vehiclesUri
    if (response.statusCode == 200) {
      vehicles = [];
      response.body.forEach(
        (nameAr) => vehicles!.add(CarTypeModel.fromJson(nameAr)),
      );
    }
    return vehicles;
  }

  @override
  Future<Response> updateToken() async {
    String? deviceToken;
    if (GetPlatform.isIOS) {
      FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      NotificationSettings settings = await FirebaseMessaging.instance
          .requestPermission(
            alert: true,
            announcement: false,
            badge: true,
            carPlay: false,
            criticalAlert: false,
            provisional: false,
            sound: true,
          );
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        deviceToken = await _saveDeviceToken();
      }
    } else {
      deviceToken = await _saveDeviceToken();
    }
    if (!GetPlatform.isWeb) {
      FirebaseMessaging.instance.subscribeToTopic(AppConstants.topic);
      FirebaseMessaging.instance.subscribeToTopic(
        sharedPreferences.getString(AppConstants.zoneTopic)!,
      );
    }
    String token = await getUserToken();
    return await apiClient.postData(AppConstants.tokenUri, {
      "_method": "put",
      "token": token,
      "fcm_token": deviceToken,
    }, handleError: false);
  }

  Future<String?> _saveDeviceToken() async {
    String? deviceToken = '';
    if (!GetPlatform.isWeb) {
      deviceToken = (await FirebaseMessaging.instance.getToken())!;
    }
    debugPrint('----Device Token----- $deviceToken');
    return deviceToken;
  }

  @override
  Future<bool> saveUserToken(String token, String zoneTopic) async {
    apiClient.token = token;
    apiClient.updateHeader(
      token,
      sharedPreferences.getString(AppConstants.languageCode),
    );
    await sharedPreferences.setString(AppConstants.zoneTopic, zoneTopic);

    return await sharedPreferences.setString(AppConstants.token, token);
  }

  @override
  Future<String> getUserToken() async {
    final String? token = sharedPreferences.getString(AppConstants.token);
    if (!_isValidAccessToken(token)) {
      await sharedPreferences.remove(AppConstants.token);
      apiClient.updateHeader(
        null,
        sharedPreferences.getString(AppConstants.languageCode),
      );
      return '';
    }
    return token!.trim();
  }

  @override
  bool isLoggedIn() {
    final String? token = sharedPreferences.getString(AppConstants.token);
    if (_isValidAccessToken(token)) return true;

    sharedPreferences.remove(AppConstants.token);
    apiClient.updateHeader(
      null,
      sharedPreferences.getString(AppConstants.languageCode),
    );
    return false;
  }

  bool _isValidAccessToken(String? token) {
    // The delivery API intentionally issues an opaque 120-character token,
    // not a three-part JWT. Treat every non-empty server token as valid and
    // let authenticated API responses decide whether it has expired.
    return token != null && token.trim().isNotEmpty;
  }

  @override
  Future<bool> clearSharedData() async {
    if (!GetPlatform.isWeb) {
      await FirebaseMessaging.instance.unsubscribeFromTopic(AppConstants.topic);
      final String? zoneTopic = sharedPreferences.getString(
        AppConstants.zoneTopic,
      );
      if (zoneTopic != null && zoneTopic.trim().isNotEmpty) {
        await FirebaseMessaging.instance.unsubscribeFromTopic(zoneTopic);
      }
      String token = await getUserToken();
      final String? deviceToken = await FirebaseMessaging.instance.getToken();
      apiClient.postData(AppConstants.tokenUri, {
        "_method": "put",
        "token": token,
        "fcm_token": deviceToken ?? '',
      }, handleError: false);
    }
    await sharedPreferences.remove(AppConstants.token);
    await sharedPreferences.setStringList(AppConstants.ignoreList, []);
    await sharedPreferences.remove(AppConstants.userAddress);
    apiClient.token = null;
    apiClient.updateHeader(null, null);
    return true;
  }

  @override
  Future<void> saveUserNumberAndPassword(
    String number,
    String password,
    String countryCode,
  ) async {
    try {
      await sharedPreferences.setString(AppConstants.userPassword, password);
      await sharedPreferences.setString(AppConstants.userNumber, number);
      await sharedPreferences.setString(
        AppConstants.userCountryCode,
        countryCode,
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  String getUserNumber() {
    return sharedPreferences.getString(AppConstants.userNumber) ?? "";
  }

  @override
  String getUserCountryCode() {
    return sharedPreferences.getString(AppConstants.userCountryCode) ?? "";
  }

  @override
  String getUserPassword() {
    return sharedPreferences.getString(AppConstants.userPassword) ?? "";
  }

  @override
  bool isNotificationActive() {
    return sharedPreferences.getBool(AppConstants.notification) ?? true;
  }

  @override
  void setNotificationActive(bool isActive) {
    if (isActive) {
      updateToken();
    } else {
      if (!GetPlatform.isWeb) {
        FirebaseMessaging.instance.unsubscribeFromTopic(AppConstants.topic);
        FirebaseMessaging.instance.unsubscribeFromTopic(
          sharedPreferences.getString(AppConstants.zoneTopic)!,
        );
      }
    }
    sharedPreferences.setBool(AppConstants.notification, isActive);
  }

  @override
  Future<bool> clearUserNumberAndPassword() async {
    await sharedPreferences.remove(AppConstants.userPassword);
    await sharedPreferences.remove(AppConstants.userCountryCode);
    return await sharedPreferences.remove(AppConstants.userNumber);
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
  Future update(Map<String, dynamic> body) {
    throw UnimplementedError();
  }

  Future<List<RegionsModel>?> _getRegionsList() async {
    List<RegionsModel>? regionsList;
    Response response = await apiClient.getData(AppConstants.getRegions);
    if (response.statusCode == 200) {
      regionsList = [];
      response.body.forEach(
        (nameAr) => regionsList?.add(RegionsModel.fromJson(nameAr)),
      );
    }
    return regionsList;
  }

  Future<List<RegionCitiesModel>?> _getRegionCities(String? regionId) async {
    List<RegionCitiesModel>? regionsList;
    Response response = await apiClient.getData(
      '${AppConstants.getRegionCities}/$regionId',
    );
    if (response.statusCode == 200) {
      regionsList = [];
      response.body.forEach(
        (nameAr) => regionsList?.add(RegionCitiesModel.fromJson(nameAr)),
      );
    }
    return regionsList;
  }

  @override
  Future getRegionsList() {
    return _getRegionsList();
  }

  @override
  Future getRegionCities(String? id) {
    return _getRegionCities(id);
  }
}
