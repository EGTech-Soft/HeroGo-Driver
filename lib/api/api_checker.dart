import 'package:flutter/foundation.dart';
import 'package:tayer_delivery/api/api_client.dart';
import 'package:tayer_delivery/features/auth/controllers/auth_controller.dart';
import 'package:tayer_delivery/features/profile/controllers/profile_controller.dart';
import 'package:tayer_delivery/helper/route_helper.dart';
import 'package:tayer_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:get/get.dart';

class ApiChecker {
  static bool _handlingUnauthorized = false;

  static void checkApi(Response response) {
    if (response.statusCode == 401) {
      _handleUnauthorized(response);
    } else {
      showCustomSnackBar(response.statusText);
    }
  }

  static Future<void> _handleUnauthorized(Response response) async {
    final ApiClient apiClient = Get.find<ApiClient>();

    if (!apiClient.isUnauthorizedForCurrentSession(response)) {
      if (kDebugMode) {
        debugPrint('Ignoring a stale or unauthenticated 401 response');
      }
      return;
    }
    if (_handlingUnauthorized) return;

    _handlingUnauthorized = true;
    try {
      if (!apiClient.isUnauthorizedForCurrentSession(response)) return;
      await Get.find<AuthController>().clearSharedData();

      if (apiClient.token != null && apiClient.token!.trim().isNotEmpty) {
        return;
      }
      Get.find<ProfileController>().stopLocationRecord();
      Get.offAllNamed(RouteHelper.getSignInRoute());
    } finally {
      _handlingUnauthorized = false;
    }
  }
}
