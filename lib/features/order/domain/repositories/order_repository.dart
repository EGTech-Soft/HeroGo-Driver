import 'dart:convert';
import 'dart:developer';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tayer_delivery/api/api_client.dart';
import 'package:tayer_delivery/common/models/response_model.dart';
import 'package:tayer_delivery/features/order/domain/models/ignore_model.dart';
import 'package:tayer_delivery/features/order/domain/models/order_cancellation_body.dart';
import 'package:tayer_delivery/features/order/domain/models/order_details_model.dart';
import 'package:tayer_delivery/features/order/domain/models/order_model.dart';
import 'package:tayer_delivery/features/order/domain/models/update_status_body_model.dart';
import 'package:tayer_delivery/features/order/domain/models/review_body_model.dart';
import 'package:tayer_delivery/features/order/domain/repositories/order_repository_interface.dart';
import 'package:tayer_delivery/features/address/controllers/address_controller.dart';
import 'package:tayer_delivery/util/app_constants.dart';

class OrderRepository implements OrderRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  OrderRepository({required this.apiClient, required this.sharedPreferences});

  @override
  Future<Response> submitReview(ReviewBodyModel reviewBody) async {
    reviewBody.token = _getUserToken();

    try {
      Response response = await apiClient.postData(
        AppConstants.submitReviewUri,
        reviewBody.toJson(),
      );
      log("=================submitReview2: ${response.body}");
      return response;
    } catch (e) {
      log("=================submitReview : ${e.toString()}");
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<List<CancellationData>?> getCancelReasons() async {
    List<CancellationData>? orderCancelReasons;
    Response response = await apiClient.getData(
      '${AppConstants.orderCancellationUri}?offset=1&limit=30&type=deliveryman',
    );
    if (response.statusCode == 200) {
      OrderCancellationBody orderCancellationBody =
          OrderCancellationBody.fromJson(response.body);
      orderCancelReasons = [];
      for (var element in orderCancellationBody.reasons!) {
        orderCancelReasons.add(element);
      }
    }
    return orderCancelReasons;
  }

  @override
  Future<Response> get(int? id) async {
    Response response = await apiClient.getData(
      '${AppConstants.currentOrderUri}${_getUserToken()}&order_id=$id',
    );
    // log("=================order : ${response.body}");
    return response;
  }

  @override
  Future<PaginatedOrderModel?> getCompletedOrderList(int offset) async {
    PaginatedOrderModel? paginatedOrderModel;
    Response response = await apiClient.getData(
      '${AppConstants.allOrdersUri}?token=${_getUserToken()}&offset=$offset&limit=10',
    );
    if (response.statusCode == 200) {
      paginatedOrderModel = PaginatedOrderModel.fromJson(response.body);
    }
    return paginatedOrderModel;
  }

  @override
  Future<List<OrderModel>?> getList() async {
    List<OrderModel>? currentOrderList;
    final coordinates = await _resolveCoordinates();
    Response response = await apiClient.getData(
      '${AppConstants.currentOrdersUri}${_getUserToken()}'
      '&latitude=${coordinates.$1}&longitude=${coordinates.$2}',
    );
    if (response.statusCode == 200) {
      currentOrderList = [];
      response.body.forEach(
        (order) => currentOrderList!.add(OrderModel.fromJson(order)),
      );
    }
    log("=================order : ${response.body}");

    return currentOrderList;
  }

  @override
  Future<List<OrderModel>?> getLatestOrders() async {
    List<OrderModel>? latestOrderList;

    final coordinates = await _resolveCoordinates();

    Response response = await apiClient.getData(
      '${AppConstants.latestOrdersUri}${_getUserToken()}'
      '&latitude=${coordinates.$1}'
      '&longitude=${coordinates.$2}',
    );

    if (response.statusCode == 200) {
      latestOrderList = [];
      response.body.forEach(
        (order) => latestOrderList!.add(OrderModel.fromJson(order)),
      );
    }
    log("=================latestOrderList : ${response.body}");
    return latestOrderList;
  }

  Future<(double, double)> _resolveCoordinates() async {
    if (Get.isRegistered<AddressController>()) {
      final cached = Get.find<AddressController>().currentLatLng;
      if (cached != null) {
        return (cached.latitude, cached.longitude);
      }
    }

    try {
      // Reading a last-known position is immediate. Waiting here for a fresh
      // GPS fix blocked every order request for up to seven seconds and made
      // the dashboard look broken indoors or when location was disabled.
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        return (lastKnown.latitude, lastKnown.longitude);
      }
    } catch (_) {
      // The API still needs to be queried even when location is unavailable.
    }
    return (0.0, 0.0);
  }

  @override
  Future<ResponseModel> updateOrderStatus(
    UpdateStatusBodyModel updateStatusBody,
    List<MultipartBody> proofAttachment,
  ) async {
    updateStatusBody.token = _getUserToken();
    ResponseModel responseModel;
    Response response = await apiClient.postMultipartData(
      AppConstants.updateOrderStatusUri,
      updateStatusBody.toJson(),
      proofAttachment,
      handleError: false,
    );
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, response.body['message']);
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    return responseModel;
  }

  @override
  Future<List<OrderDetailsModel>?> getOrderDetails(int? orderID) async {
    log(
      "================ orderDetailsModel: ${AppConstants.orderDetailsUri}${_getUserToken()}&order_id=$orderID",
    );
    List<OrderDetailsModel>? orderDetailsModel;
    Response response = await apiClient.getData(
      '${AppConstants.orderDetailsUri}${_getUserToken()}&order_id=$orderID',
    );
    if (response.statusCode == 200) {
      orderDetailsModel = [];
      response.body.forEach(
        (orderDetails) =>
            orderDetailsModel!.add(OrderDetailsModel.fromJson(orderDetails)),
      );
    }
    log("================ orderDetailsModel: ${response.body}");
    return orderDetailsModel;
  }

  @override
  Future<ResponseModel> acceptOrder(int? orderID) async {
    ResponseModel responseModel;
    Response response = await apiClient.postData(AppConstants.acceptOrderUri, {
      "_method": "put",
      'token': _getUserToken(),
      'order_id': orderID,
    }, handleError: false);
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, response.body['message']);
    } else {
      log("  statusText: ${response.statusText}");
      responseModel = ResponseModel(false, response.statusText);
    }
    log(" responseModel: ${response.body}");
    return responseModel;
  }

  @override
  List<IgnoreModel> getIgnoreList() {
    List<IgnoreModel> ignoreList = [];
    List<String> stringList =
        sharedPreferences.getStringList(AppConstants.ignoreList) ?? [];
    for (var ignore in stringList) {
      ignoreList.add(IgnoreModel.fromJson(jsonDecode(ignore)));
    }
    return ignoreList;
  }

  @override
  void setIgnoreList(List<IgnoreModel> ignoreList) {
    List<String> stringList = [];
    for (var ignore in ignoreList) {
      stringList.add(jsonEncode(ignore.toJson()));
    }
    sharedPreferences.setStringList(AppConstants.ignoreList, stringList);
  }

  String _getUserToken() {
    return sharedPreferences.getString(AppConstants.token) ?? "";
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
  Future update(Map<String, dynamic> body) {
    throw UnimplementedError();
  }
}
