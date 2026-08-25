import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tayer_delivery/common/models/response_model.dart';
import 'package:tayer_delivery/features/profile/controllers/profile_controller.dart';
import 'package:tayer_delivery/features/splash/controllers/splash_controller.dart';
import 'package:tayer_delivery/api/api_client.dart';
import 'package:tayer_delivery/features/order/domain/models/order_details_model.dart';
import 'package:tayer_delivery/features/order/domain/models/order_model.dart';
import 'package:tayer_delivery/features/order/domain/models/review_body_model.dart';
import 'package:tayer_delivery/features/order/domain/models/update_status_body_model.dart';
import 'package:tayer_delivery/features/order/domain/models/ignore_model.dart';
import 'package:tayer_delivery/features/order/domain/models/order_cancellation_body.dart';
import 'package:tayer_delivery/helper/route_helper.dart';
import 'package:tayer_delivery/util/app_constants.dart';
import 'package:tayer_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:get/get.dart';
import 'package:tayer_delivery/features/order/domain/services/order_service_interface.dart';
import 'package:tayer_delivery/features/order/widgets/rating_dialog_widget.dart';

class OrderController extends GetxController implements GetxService {
  final OrderServiceInterface orderServiceInterface;
  OrderController({required this.orderServiceInterface});

  Future<ResponseModel> submitReview(ReviewBodyModel reviewBody) async {
    _isLoading = true;
    update();
    ResponseModel responseModel = await orderServiceInterface.submitReview(
      reviewBody,
    );
    if (responseModel.isSuccess) {
      showCustomSnackBar(responseModel.message, isError: false);
      Get.back();
    } else {
      showCustomSnackBar(responseModel.message, isError: true);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  List<OrderModel>? _currentOrderList;
  List<OrderModel>? get currentOrderList => _currentOrderList;

  List<OrderModel>? _completedOrderList;
  List<OrderModel>? get completedOrderList => _completedOrderList;

  List<OrderModel>? _latestOrderList;
  List<OrderModel>? get latestOrderList => _latestOrderList;

  List<OrderDetailsModel>? _orderDetailsModel;
  List<OrderDetailsModel>? get orderDetailsModel => _orderDetailsModel;

  List<IgnoreModel> _ignoredRequests = [];
  List<IgnoreModel> get ignoredRequests => _ignoredRequests;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isFetchingOrder = false;

  String _otp = '';
  String get otp => _otp;

  bool _paginate = false;
  bool get paginate => _paginate;

  int? _pageSize;
  int? get pageSize => _pageSize;

  List<int> _offsetList = [];
  List<int> get offsetList => _offsetList;

  int _offset = 1;
  int get offset => _offset;

  OrderModel? _orderModel;
  OrderModel? get orderModel => _orderModel;

  String? _cancelReason = '';
  String? get cancelReason => _cancelReason;

  List<CancellationData>? _orderCancelReasons;
  List<CancellationData>? get orderCancelReasons => _orderCancelReasons;

  bool _showDeliveryImageField = false;
  bool get showDeliveryImageField => _showDeliveryImageField;

  List<XFile> _pickedPrescriptions = [];
  List<XFile> get pickedPrescriptions => _pickedPrescriptions;

  List<OrderModel>? _filteredOrderList;
  List<OrderModel>? get filteredOrderList => _filteredOrderList;

  String _searchText = '';
  String get searchText => _searchText;

  int _selectedTabIndex = 0; // 0 = all, 1 = today, 2 = this week, 3 = total
  int get selectedTabIndex => _selectedTabIndex;

  String _searchFilterType = 'deliver_from'; // 'deliver_from' or 'deliver_to'
  String get searchFilterType => _searchFilterType;

  // Set filtered list initially
  void initializeFilteredList() {
    _filteredOrderList = List<OrderModel>.from(latestOrderList ?? const []);
    update();
  }

  // Set search filter type
  void setSearchFilterType(String type) {
    _searchFilterType = type;
    _filterOrders();
    update();
  }

  // Set search text
  void setSearchText(String text) {
    _searchText = text;
    _filterOrders();
    update();
  }

  // Set selected tab
  void setSelectedTab(int index) {
    _selectedTabIndex = index;
    _filterOrders();
    update();
  }

  // Filter orders based on search and tab
  void _filterOrders() {
    if (latestOrderList == null) return;

    List<OrderModel> filtered = List.from(latestOrderList!);

    // Apply search filter
    if (_searchText.isNotEmpty) {
      filtered = filtered.where((order) {
        if (_searchFilterType == 'deliver_from') {
          return order.areaName?.toLowerCase().contains(
                _searchText.toLowerCase(),
              ) ??
              false;
        } else {
          return order.receiverDetails?.areaName?.toLowerCase().contains(
                _searchText.toLowerCase(),
              ) ??
              false;
        }
      }).toList();
    }

    // Apply tab filter (if needed - based on date)
    // if (_selectedTabIndex == 1) {
    //   // Filter for today
    //   filtered = filtered.where((order) {
    //     // Add your today filter logic
    //   }).toList();
    // }

    _filteredOrderList = filtered;
    update();
  }

  @override
  void onInit() {
    super.onInit();
    initializeFilteredList();
  }

  void changeDeliveryImageStatus({bool isUpdate = true}) {
    _showDeliveryImageField = !_showDeliveryImageField;
    if (isUpdate) {
      update();
    }
  }

  void pickPrescriptionImage({
    required bool isRemove,
    required bool isCamera,
  }) async {
    if (isRemove) {
      _pickedPrescriptions = [];
    } else {
      XFile? xFile = await ImagePicker().pickImage(
        source: isCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 50,
      );
      if (xFile != null) {
        _pickedPrescriptions.add(xFile);
        if (Get.isDialogOpen!) {
          Get.back();
        }
      }
      update();
    }
  }

  void initLoading() {
    _isLoading = false;
    update();
  }

  void setOrderCancelReason(String? reason) {
    _cancelReason = reason;
    update();
  }

  Future<void> getOrderCancelReasons() async {
    List<CancellationData>? orderCancelReasons = await orderServiceInterface
        .getCancelReasons();
    if (orderCancelReasons != null) {
      _orderCancelReasons = [];
      _orderCancelReasons!.addAll(orderCancelReasons);
    }
    update();
  }

  Future<void> getOrderWithId(int? orderId, {bool showLoader = true}) async {
    if (_isFetchingOrder) return;
    _isFetchingOrder = true;

    if (showLoader) {
      _orderModel = null;
      update();
    }

    try {
      Response response = await orderServiceInterface.getOrderWithId(orderId);
      if (response.statusCode == 200) {
        _orderModel = OrderModel.fromJson(response.body);
      } else {
        Navigator.pop(Get.context!);
        await getCurrentOrders();
      }
    } finally {
      _isFetchingOrder = false;
      update();
    }
  }

  Future<void> getCompletedOrders(int offset) async {
    if (offset == 1) {
      _offsetList = [];
      _offset = 1;
      _completedOrderList = null;
      update();
    }
    if (!_offsetList.contains(offset)) {
      _offsetList.add(offset);
      PaginatedOrderModel? paginatedOrderModel = await orderServiceInterface
          .getCompletedOrderList(offset);
      if (paginatedOrderModel != null) {
        if (offset == 1) {
          _completedOrderList = [];
        }
        _completedOrderList!.addAll(paginatedOrderModel.orders!);
        _pageSize = paginatedOrderModel.totalSize;
        _paginate = false;
        update();
      }
    } else {
      if (_paginate) {
        _paginate = false;
        update();
      }
    }
  }

  void showBottomLoader() {
    _paginate = true;
    update();
  }

  void setOffset(int offset) {
    _offset = offset;
  }

  Future<void> getCurrentOrders() async {
    List<OrderModel>? currentOrderList = await orderServiceInterface
        .getCurrentOrders();
    if (currentOrderList != null) {
      _currentOrderList = [];
      _currentOrderList!.addAll(currentOrderList);
    }
    update();
  }

  Future<void> getLatestOrders() async {
    log("///////////////////////////////////");
    // A failed request used to leave both lists null forever, so the UI kept
    // displaying a spinner with no retry/empty state.
    _latestOrderList ??= <OrderModel>[];
    _filteredOrderList ??= <OrderModel>[];
    update();
    final latestOrders = await orderServiceInterface.getLatestOrders();
    if (latestOrders != null) {
      final ignoredIdList = orderServiceInterface.prepareIgnoreIdList(
        _ignoredRequests,
      );
      _latestOrderList = orderServiceInterface.processLatestOrders(
        latestOrders,
        ignoredIdList,
      );
      initializeFilteredList();
      return;
    }
    update();
  }

  Future<bool> updateOrderStatus(
    OrderModel currentOrder,
    String status, {
    bool back = false,
    String? reason,
    bool? parcel = false,
    bool gotoDashboard = false,
  }) async {
    _isLoading = true;
    update();
    List<MultipartBody> multiParts = orderServiceInterface
        .prepareOrderProofImages(_pickedPrescriptions);

    UpdateStatusBodyModel updateStatusBody = UpdateStatusBodyModel(
      orderId: currentOrder.id,
      status: status,
      reason: reason,
      // otp: status == AppConstants.delivered
      //     // ||
      //     //     (parcel! && status == AppConstants.pickedUp)
      //     ? _otp
      //     : null,
    );
    log(
      "--0--status: $status , parcel: $parcel , otp: $_otp,AppConstants.pickedUp: ${AppConstants.pickedUp}",
    );
    log("updateStatusBody: ${updateStatusBody.otp}");
    ResponseModel responseModel = await orderServiceInterface.updateOrderStatus(
      updateStatusBody,
      multiParts,
    );
    if (responseModel.isSuccess) {
      if (back) {
        Get.back();
      }
      if (gotoDashboard && status != AppConstants.delivered) {
        Get.offAllNamed(RouteHelper.getInitialRoute(fromOrderDetails: true));
      }
      Get.find<ProfileController>().getProfile();
      getCurrentOrders();
      currentOrder.orderStatus = status;

      showCustomSnackBar("تم تحديث حالة الطلب بنجاح", isError: false);

      if (status == AppConstants.delivered) {
        Get.dialog(
          RatingDialogWidget(
            orderId: currentOrder.id,
            userId: currentOrder.userId,
            onDone: () {
              Get.offAllNamed(
                RouteHelper.getInitialRoute(fromOrderDetails: true),
              );
            },
          ),
          barrierDismissible: false,
        );
      }
    } else {
      showCustomSnackBar(responseModel.message, isError: true);
    }
    _isLoading = false;
    update();
    return responseModel.isSuccess;
  }

  Future<void> getOrderDetails(int? orderID, bool parcel) async {
    if (parcel) {
      _orderDetailsModel = [];
    } else {
      _orderDetailsModel = null;
      List<OrderDetailsModel>? orderDetailsModel = await orderServiceInterface
          .getOrderDetails(orderID);
      if (orderDetailsModel != null) {
        _orderDetailsModel = [];
        _orderDetailsModel!.addAll(orderDetailsModel);
      }
      update();
    }
  }

  Future<bool> acceptOrder(
    int? orderID,
    int index,
    OrderModel orderModel,
  ) async {
    _isLoading = true;
    update();
    ResponseModel responseModel = await orderServiceInterface.acceptOrder(
      orderID,
    );
    if (responseModel.isSuccess) {
      _latestOrderList!.removeAt(index);
      Get.back(); // Close confirmation dialog
      await getCurrentOrders();
    } else {
      Get.back(); // Close confirmation dialog
      showCustomSnackBar(responseModel.message, isError: true);
    }
    _isLoading = false;
    update();
    return responseModel.isSuccess;
  }

  void getIgnoreList() {
    _ignoredRequests = [];
    _ignoredRequests.addAll(orderServiceInterface.getIgnoreList());
  }

  void ignoreOrder(int index) {
    _ignoredRequests.add(
      IgnoreModel(id: _latestOrderList![index].id, time: DateTime.now()),
    );
    _latestOrderList!.removeAt(index);
    orderServiceInterface.setIgnoreList(_ignoredRequests);
    update();
  }

  void removeFromIgnoreList() {
    List<IgnoreModel> tempList = orderServiceInterface.tempList(
      Get.find<SplashController>().currentTime,
      _ignoredRequests,
    );
    _ignoredRequests = [];
    _ignoredRequests.addAll(tempList);
    orderServiceInterface.setIgnoreList(_ignoredRequests);
  }

  void setOtp(String otp) {
    _otp = otp;
    if (otp != '') {
      update();
    }
  }
}
