// import 'package:disable_battery_optimization/disable_battery_optimization.dart';
import 'dart:async';

import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:tayer_delivery/features/address/controllers/address_controller.dart';
import 'package:tayer_delivery/features/notification/controllers/notification_controller.dart';
import 'package:tayer_delivery/features/order/controllers/order_controller.dart';
import 'package:tayer_delivery/features/order/widgets/order_requset_widget.dart';
import 'package:tayer_delivery/features/profile/controllers/profile_controller.dart';
import 'package:tayer_delivery/helper/price_converter_helper.dart';
import 'package:tayer_delivery/helper/route_helper.dart';
import 'package:tayer_delivery/util/app_constants.dart';
import 'package:tayer_delivery/util/dimensions.dart';
import 'package:tayer_delivery/util/images.dart';
import 'package:tayer_delivery/util/styles.dart';
import 'package:tayer_delivery/common/widgets/confirmation_dialog_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_alert_dialog_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:tayer_delivery/common/widgets/title_widget.dart';
import 'package:tayer_delivery/features/home/widgets/earning_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    await Get.find<AddressController>().loadCurrentLocation();
    Get.find<OrderController>().getIgnoreList();
    Get.find<OrderController>().removeFromIgnoreList();
    await Get.find<ProfileController>().getProfile();
    await Get.find<NotificationController>().getNotificationList();

    await Get.find<OrderController>().getLatestOrders();
    Get.find<OrderController>().initializeFilteredList();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) async {
      await Get.find<OrderController>().getLatestOrders();
      Get.find<OrderController>().initializeFilteredList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).cardColor.withOpacity(0.05),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        leading: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: Image.asset(Images.logo, height: 30, width: 30),
        ),
        titleSpacing: 0,
        elevation: 0,
        title: Text(
          AppConstants.appName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: robotoMedium.copyWith(
            color: Theme.of(context).textTheme.bodyLarge!.color,
            fontSize: Dimensions.fontSizeDefault,
          ),
        ),
        actions: [
          IconButton(
            icon: GetBuilder<NotificationController>(
              builder: (notificationController) {
                return Stack(
                  children: [
                    Icon(
                      Icons.notifications,
                      size: 25,
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                    ),
                    notificationController.hasNotification
                        ? Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              height: 10,
                              width: 10,
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  width: 1,
                                  color: Theme.of(context).cardColor,
                                ),
                              ),
                            ),
                          )
                        : const SizedBox(),
                  ],
                );
              },
            ),
            onPressed: () => Get.toNamed(RouteHelper.getNotificationRoute()),
          ),
          GetBuilder<ProfileController>(
            builder: (profileController) {
              return GetBuilder<OrderController>(
                builder: (orderController) {
                  return (profileController.profileModel != null &&
                          orderController.currentOrderList != null)
                      ? FlutterSwitch(
                          width: 75,
                          height: 30,
                          valueFontSize: Dimensions.fontSizeExtraSmall,
                          showOnOff: true,
                          activeText: 'online'.tr,
                          inactiveText: 'offline'.tr,
                          activeColor: Theme.of(context).primaryColor,
                          value: profileController.profileModel!.active == 1,
                          onToggle: (bool isActive) async {
                            if (!isActive &&
                                orderController.currentOrderList!.isNotEmpty) {
                              showCustomSnackBar(
                                'you_can_not_go_offline_now'.tr,
                              );
                            } else {
                              if (!isActive) {
                                Get.dialog(
                                  ConfirmationDialogWidget(
                                    icon: Images.warning,
                                    description: 'are_you_sure_to_offline'.tr,
                                    onYesPressed: () {
                                      Get.back();
                                      profileController.updateActiveStatus();
                                    },
                                  ),
                                );
                              } else {
                                _checkPermission(
                                  () => profileController.updateActiveStatus(),
                                );
                              }
                            }
                          },
                        )
                      : const SizedBox();
                },
              );
            },
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          return await _loadData();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: GetBuilder<ProfileController>(
            builder: (profileController) {
              return Column(
                children: [
                  // Earnings Card (Original)
                  // (profileController.profileModel != null && profileController.profileModel!.earnings == 1)
                  //     ? Column(children: [
                  //         TitleWidget(title: 'earnings'.tr),
                  //         const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  //         Container(
                  //           padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                  //           decoration: BoxDecoration(
                  //             borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                  //             color: Theme.of(context).primaryColor,
                  //           ),
                  //           child: Column(children: [
                  //             Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                  //               const SizedBox(width: Dimensions.paddingSizeSmall),
                  //               Image.asset(Images.wallet, width: 60, height: 60),
                  //               const SizedBox(width: Dimensions.paddingSizeLarge),
                  //               Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  //                 Text(
                  //                   'balance'.tr,
                  //                   style: robotoMedium.copyWith(
                  //                       fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).cardColor),
                  //                 ),
                  //                 const SizedBox(height: Dimensions.paddingSizeSmall),
                  //                 profileController.profileModel != null
                  //                     ? Text(
                  //                         PriceConverterHelper.convertPrice(profileController.profileModel!.balance),
                  //                         style: robotoBold.copyWith(fontSize: 24, color: Theme.of(context).cardColor),
                  //                         maxLines: 1,
                  //                         overflow: TextOverflow.ellipsis,
                  //                       )
                  //                     : Container(height: 30, width: 60, color: Colors.white),
                  //               ]),
                  //             ]),
                  //             const SizedBox(height: 30),
                  //             Row(children: [
                  //               EarningWidget(
                  //                 title: 'today'.tr,
                  //                 amount: profileController.profileModel?.todaysEarning,
                  //               ),
                  //               Container(height: 30, width: 1, color: Theme.of(context).cardColor),
                  //               EarningWidget(
                  //                 title: 'this_week'.tr,
                  //                 amount: profileController.profileModel?.thisWeekEarning,
                  //               ),
                  //               Container(height: 30, width: 1, color: Theme.of(context).cardColor),
                  //               EarningWidget(
                  //                 title: 'this_month'.tr,
                  //                 amount: profileController.profileModel?.thisMonthEarning,
                  //               ),
                  //             ]),
                  //           ]),
                  //         ),
                  //         const SizedBox(height: Dimensions.paddingSizeDefault),
                  //       ])
                  //     : const SizedBox(),

                  // Orders Stats Card (Green Gradient)
                  TitleWidget(title: 'earnings'.tr),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                  profileController.profileModel != null
                      ? InkWell(
                          onTap: () {
                            Get.toNamed(RouteHelper.getCashInHandRoute());
                          },
                          child: Container(
                            padding: const EdgeInsets.all(
                              Dimensions.paddingSizeDefault,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                Dimensions.radiusDefault,
                              ),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Column(
                              children: [
                                // Top Row
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Balance
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            'balance'.tr,
                                            style: robotoRegular.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeSmall,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            profileController
                                                    .profileModel
                                                    ?.balance
                                                    .toString() ??
                                                '0',
                                            // 'EG 0',
                                            style: robotoBold.copyWith(
                                              fontSize: 24,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Wallet Icon
                                    GestureDetector(
                                      onTap: () {
                                        if (profileController
                                                    .profileModel!
                                                    .cashInHands! >
                                                0 &&
                                            profileController
                                                    .profileModel!
                                                    .earnings ==
                                                1) {
                                          Get.toNamed(
                                            RouteHelper.getCashInHandRoute(),
                                          );
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.account_balance_wallet,
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                      ),
                                    ),
                                    // Earnings
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            'my_earnings'.tr,
                                            style: robotoRegular.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeSmall,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            PriceConverterHelper.convertPrice(
                                              profileController
                                                  .profileModel!
                                                  .cashInHands,
                                            ),
                                            style: robotoBold.copyWith(
                                              fontSize: 24,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Percent Icon
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.percent,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: Dimensions.paddingSizeDefault,
                                ),
                                // Divider
                                Container(
                                  height: 1,
                                  color: Colors.white.withOpacity(0.3),
                                ),
                                const SizedBox(
                                  height: Dimensions.paddingSizeDefault,
                                ),
                                // Bottom Stats Row
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatItem(
                                        context,
                                        label: 'total_orders'.tr,
                                        value:
                                            profileController
                                                .profileModel
                                                ?.orderCount
                                                .toString() ??
                                            '0',
                                      ),
                                    ),
                                    Container(
                                      height: 60,
                                      width: 1,
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                    Expanded(
                                      child: _buildStatItem(
                                        context,
                                        label: 'this_week_orders'.tr,
                                        value:
                                            profileController
                                                .profileModel
                                                ?.thisWeekOrderCount
                                                .toString() ??
                                            '0',
                                      ),
                                    ),
                                    Container(
                                      height: 60,
                                      width: 1,
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                    Expanded(
                                      child: _buildStatItem(
                                        context,
                                        label: 'todays_orders'.tr,
                                        value:
                                            profileController
                                                .profileModel
                                                ?.todaysOrderCount
                                                .toString() ??
                                            '0',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        )
                      : const SizedBox(
                          height: 180,
                          child: Center(child: CircularProgressIndicator()),
                        ),

                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                  GetBuilder<OrderController>(
                    builder: (orderController) {
                      return Column(
                        children: [
                          // Order Requests Section with Tabs and Search
                          TitleWidget(
                            title:
                                "${'order_requests'.tr}  ${orderController.filteredOrderList?.length ?? 0}",
                          ),
                          // Search Bar
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Dimensions.paddingSizeSmall,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(
                                Dimensions.radiusDefault,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.search,
                                  color: Colors.grey.shade600,
                                  size: 24,
                                ),
                                const SizedBox(
                                  width: Dimensions.paddingSizeExtraSmall,
                                ),

                                // Order Count
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '${orderController.filteredOrderList?.length ?? 0}',
                                    style: robotoBold.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  width: Dimensions.paddingSizeExtraSmall,
                                ),

                                // Search TextField
                                Expanded(
                                  child: TextField(
                                    onChanged: (value) =>
                                        orderController.setSearchText(value),
                                    decoration: InputDecoration(
                                      hintText: 'search'.tr,
                                      hintStyle: robotoRegular.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        color: Colors.grey.shade600,
                                      ),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                      isDense: true,
                                    ),
                                    style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                    ),
                                  ),
                                ),

                                // Filter Dropdown
                                PopupMenuButton<String>(
                                  initialValue:
                                      orderController.searchFilterType,
                                  icon: Icon(
                                    Icons.filter_list,
                                    color: Theme.of(context).primaryColor,
                                    size: 24,
                                  ),
                                  onSelected: (String value) {
                                    orderController.setSearchFilterType(value);
                                  },
                                  itemBuilder: (BuildContext context) => [
                                    PopupMenuItem<String>(
                                      value: 'deliver_from',
                                      child: Row(
                                        children: [
                                          Icon(
                                            orderController.searchFilterType ==
                                                    'deliver_from'
                                                ? Icons.radio_button_checked
                                                : Icons.radio_button_unchecked,
                                            color: Theme.of(
                                              context,
                                            ).primaryColor,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Text('deliver_from'.tr),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem<String>(
                                      value: 'deliver_to',
                                      child: Row(
                                        children: [
                                          Icon(
                                            orderController.searchFilterType ==
                                                    'deliver_to'
                                                ? Icons.radio_button_checked
                                                : Icons.radio_button_unchecked,
                                            color: Theme.of(
                                              context,
                                            ).primaryColor,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Text('deliver_to'.tr),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: Dimensions.paddingSizeSmall),

                          // Order List
                          orderController.filteredOrderList != null
                              ? orderController.filteredOrderList!.isNotEmpty
                                    ? ListView.builder(
                                        itemCount: orderController
                                            .filteredOrderList!
                                            .length,
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        padding: EdgeInsets.zero,
                                        itemBuilder: (context, index) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              bottom:
                                                  Dimensions.paddingSizeSmall,
                                            ),
                                            child: OrderRequestWidget(
                                              orderModel: orderController
                                                  .filteredOrderList![index],
                                              index: index,
                                              onTap: () {},
                                            ),
                                          );
                                        },
                                      )
                                    : Padding(
                                        padding: const EdgeInsets.all(
                                          Dimensions.paddingSizeLarge,
                                        ),
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.search_off,
                                              size: 60,
                                              color: Colors.grey.shade400,
                                            ),
                                            const SizedBox(
                                              height:
                                                  Dimensions.paddingSizeSmall,
                                            ),
                                            Text(
                                              'no_orders_found'.tr,
                                              style: robotoMedium.copyWith(
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                              : const Padding(
                                  padding: EdgeInsets.all(
                                    Dimensions.paddingSizeLarge,
                                  ),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _checkPermission(Function callback) async {
    LocationPermission permission = await Geolocator.requestPermission();
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        (GetPlatform.isIOS
            ? false
            : permission == LocationPermission.whileInUse)) {
      Get.dialog(
        CustomAlertDialogWidget(
          description: 'you_denied'.tr,
          onOkPressed: () async {
            Get.back();
            await Geolocator.requestPermission();
            _checkPermission(callback);
          },
        ),
        barrierDismissible: false,
      );
    } else if (permission == LocationPermission.deniedForever) {
      Get.dialog(
        CustomAlertDialogWidget(
          description: 'you_denied_forever'.tr,
          onOkPressed: () async {
            Get.back();
            await Geolocator.openAppSettings();
            _checkPermission(callback);
          },
        ),
        barrierDismissible: false,
      );
    } else {
      callback();
    }
  }

  Widget _buildStatItem(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: Dimensions.paddingSizeSmall,
        horizontal: 4,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: robotoBold.copyWith(
              fontSize: 32,
              color: Colors.white,
              height: 1.0,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required BuildContext context,
    required String title,
    required int index,
    required int selectedIndex,
    required VoidCallback onTap,
  }) {
    bool isSelected = index == selectedIndex;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor
              : Colors.transparent,
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        ),
        child: Center(
          child: Text(
            title,
            style: robotoMedium.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: isSelected ? Colors.white : Colors.black87,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class CashInHandCardShimmer extends StatelessWidget {
  const CashInHandCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      duration: const Duration(seconds: 2),
      enabled: true,
      child: Container(
        height: 120,
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          color: Colors.grey[300],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(height: 20, width: 150, color: Colors.white),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Container(height: 40, width: 100, color: Colors.white),
              ],
            ),
            Row(
              children: [
                Container(height: 15, width: 200, color: Colors.white),
              ],
            ),
          ],
        ),
      ),
    );
  }
}






// // import 'package:disable_battery_optimization/disable_battery_optimization.dart';
// import 'dart:async';

// import 'package:shimmer_animation/shimmer_animation.dart';
// import 'package:tayer_delivery/features/notification/controllers/notification_controller.dart';
// import 'package:tayer_delivery/features/order/controllers/order_controller.dart';
// import 'package:tayer_delivery/features/order/widgets/order_requset_widget.dart';
// import 'package:tayer_delivery/features/profile/controllers/profile_controller.dart';
// import 'package:tayer_delivery/helper/price_converter_helper.dart';
// import 'package:tayer_delivery/helper/route_helper.dart';
// import 'package:tayer_delivery/util/app_constants.dart';
// import 'package:tayer_delivery/util/dimensions.dart';
// import 'package:tayer_delivery/util/images.dart';
// import 'package:tayer_delivery/util/styles.dart';
// import 'package:tayer_delivery/common/widgets/confirmation_dialog_widget.dart';
// import 'package:tayer_delivery/common/widgets/custom_alert_dialog_widget.dart';
// import 'package:tayer_delivery/common/widgets/custom_button_widget.dart';
// import 'package:tayer_delivery/common/widgets/custom_snackbar_widget.dart';
// import 'package:tayer_delivery/common/widgets/order_shimmer_widget.dart';
// import 'package:tayer_delivery/common/widgets/order_widget.dart';
// import 'package:tayer_delivery/common/widgets/title_widget.dart';
// import 'package:tayer_delivery/features/home/widgets/count_card_widget.dart';
// import 'package:tayer_delivery/features/home/widgets/earning_widget.dart';
// import 'package:tayer_delivery/features/order/screens/running_order_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_switch/flutter_switch.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:get/get.dart';
//   Timer? _timer;

// class HomeScreen extends StatelessWidget {
//   const HomeScreen({super.key});

//   Future<void> _loadData() async {
//     Get.find<OrderController>().getIgnoreList();
//     Get.find<OrderController>().removeFromIgnoreList();
//     await Get.find<ProfileController>().getProfile();
//    // await Get.find<OrderController>().getCurrentOrders();
//     await Get.find<NotificationController>().getNotificationList();
//     // bool isBatteryOptimizationDisabled = GetPlatform.isAndroid ? (await DisableBatteryOptimization.isBatteryOptimizationDisabled)! : true;
//     // if(!isBatteryOptimizationDisabled && GetPlatform.isAndroid) {
//     //   DisableBatteryOptimization.showDisableBatteryOptimizationSettings();
//     // }

//        Get.find<OrderController>().getLatestOrders();
//     _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
//       Get.find<OrderController>().getLatestOrders();
//     });
//   }
  

//   @override
//   Widget build(BuildContext context) {
//     _loadData();

//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Theme.of(context).cardColor,
//         leading: Padding(
//           padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
//           child: Image.asset(Images.logo, height: 30, width: 30),
//         ),
//         titleSpacing: 0, elevation: 0,
//         title: Text(AppConstants.appName, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(
//           color: Theme.of(context).textTheme.bodyLarge!.color, fontSize: Dimensions.fontSizeDefault,
//         )),
//         actions: [
//           IconButton(
//             icon: GetBuilder<NotificationController>(builder: (notificationController) {
//               return Stack(children: [

//                 Icon(Icons.notifications, size: 25, color: Theme.of(context).textTheme.bodyLarge!.color),

//                 notificationController.hasNotification ? Positioned(top: 0, right: 0, child: Container(
//                   height: 10, width: 10, decoration: BoxDecoration(
//                   color: Theme.of(context).primaryColor, shape: BoxShape.circle,
//                   border: Border.all(width: 1, color: Theme.of(context).cardColor),
//                 ),
//                 )) : const SizedBox(),

//               ]);
//             }),
//             onPressed: () => Get.toNamed(RouteHelper.getNotificationRoute()),
//           ),
//           GetBuilder<ProfileController>(builder: (profileController) {
//             return GetBuilder<OrderController>(builder: (orderController) {
//               return (profileController.profileModel != null && orderController.currentOrderList != null) ? FlutterSwitch(
//                 width: 75, height: 30, valueFontSize: Dimensions.fontSizeExtraSmall, showOnOff: true,
//                 activeText: 'online'.tr, inactiveText: 'offline'.tr, activeColor: Theme.of(context).primaryColor,
//                 value: profileController.profileModel!.active == 1, onToggle: (bool isActive) async {
//                   if(!isActive && orderController.currentOrderList!.isNotEmpty) {
//                     showCustomSnackBar('you_can_not_go_offline_now'.tr);
//                   }else {
//                     if(!isActive) {
//                       Get.dialog(ConfirmationDialogWidget(
//                         icon: Images.warning, description: 'are_you_sure_to_offline'.tr,
//                         onYesPressed: () {
//                           Get.back();
//                           profileController.updateActiveStatus();
//                         },
//                       ));
//                     }else {
//                       LocationPermission permission = await Geolocator.checkPermission();
//                        _checkPermission(() => profileController.updateActiveStatus());
//                       // if(permission == LocationPermission.denied || permission == LocationPermission.deniedForever
//                       //     || (GetPlatform.isIOS ? false : permission == LocationPermission.whileInUse)) {
//                       //   if(GetPlatform.isAndroid) {
//                       //     Get.dialog(ConfirmationDialogWidget(
//                       //       icon: Images.locationPermission,
//                       //       iconSize: 200,
//                       //       hasCancel: false,
//                       //       description: 'this_app_collects_location_data'.tr,
//                       //       onYesPressed: () {
//                       //         Get.back();
//                       //         _checkPermission(() => profileController.updateActiveStatus());
//                       //       },
//                       //     ), barrierDismissible: false);
//                       //   }else {
//                       //     _checkPermission(() => profileController.updateActiveStatus());
//                       //   }
//                       // }else {
//                       //   profileController.updateActiveStatus();
//                       // }
//                     }
//                   }
//                 },
//               ) : const SizedBox();
//             });
//           }),
//           const SizedBox(width: Dimensions.paddingSizeSmall),
//         ],
//       ),

//       body: RefreshIndicator(
//         onRefresh: () async {
//           return await _loadData();
//         },
//         child: SingleChildScrollView(
//           physics: const AlwaysScrollableScrollPhysics(),
//           padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
//           child: GetBuilder<ProfileController>(builder: (profileController) {

//             return Column(children: [

//               // GetBuilder<OrderController>(builder: (orderController) {
//               //   bool hasActiveOrder = orderController.currentOrderList == null || orderController.currentOrderList!.isNotEmpty;
//               //   bool hasMoreOrder = orderController.currentOrderList != null && orderController.currentOrderList!.length > 1;
//               //   return Column(children: [
//               //     hasActiveOrder ? TitleWidget(
//               //       title: 'active_order'.tr, onTap: hasMoreOrder ? () {
//               //         Get.toNamed(RouteHelper.getRunningOrderRoute(), arguments: const RunningOrderScreen());
//               //       } : null,
//               //     ) : const SizedBox(),
//               //     SizedBox(height: hasActiveOrder ? Dimensions.paddingSizeExtraSmall : 0),
//               //     orderController.currentOrderList == null ? OrderShimmerWidget(
//               //       isEnabled: orderController.currentOrderList == null,
//               //     ) : orderController.currentOrderList!.isNotEmpty ? OrderWidget(
//               //       orderModel: orderController.currentOrderList![0], isRunningOrder: true, orderIndex: 0,
//               //     ) : const SizedBox(),
//               //     SizedBox(height: hasActiveOrder ? Dimensions.paddingSizeDefault : 0),
//               //   ]);
//               // }),

//               (profileController.profileModel != null && profileController.profileModel!.earnings == 1) ? Column(children: [

//                 TitleWidget(title: 'earnings'.tr),
//                 const SizedBox(height: Dimensions.paddingSizeExtraSmall),

//                 Container(
//                   padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
//                     color: Theme.of(context).primaryColor,
//                   ),
//                   child: Column(children: [

//                     Row(mainAxisAlignment: MainAxisAlignment.start, children: [

//                       const SizedBox(width: Dimensions.paddingSizeSmall),
//                       Image.asset(Images.wallet, width: 60, height: 60),
//                       const SizedBox(width: Dimensions.paddingSizeLarge),

//                       Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

//                         Text(
//                           'balance'.tr,
//                           style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).cardColor),
//                         ),
//                         const SizedBox(height: Dimensions.paddingSizeSmall),

//                         profileController.profileModel != null ? Text(
//                           PriceConverterHelper.convertPrice(profileController.profileModel!.balance),
//                           style: robotoBold.copyWith(fontSize: 24, color: Theme.of(context).cardColor),
//                           maxLines: 1, overflow: TextOverflow.ellipsis,
//                         ) : Container(height: 30, width: 60, color: Colors.white),

//                       ]),
//                     ]),
//                     const SizedBox(height: 30),
//                     Row(children: [

//                       EarningWidget(
//                         title: 'today'.tr,
//                         amount: profileController.profileModel?.todaysEarning,
//                       ),
//                       Container(height: 30, width: 1, color: Theme.of(context).cardColor),

//                       EarningWidget(
//                         title: 'this_week'.tr,
//                         amount: profileController.profileModel?.thisWeekEarning,
//                       ),
//                       Container(height: 30, width: 1, color: Theme.of(context).cardColor),

//                       EarningWidget(
//                         title: 'this_month'.tr,
//                         amount: profileController.profileModel?.thisMonthEarning,
//                       ),

//                     ]),

//                   ]),
//                 ),
//                 const SizedBox(height: Dimensions.paddingSizeDefault),
//               ]) : const SizedBox(),

// TitleWidget(title: 'earnings'.tr),
// const SizedBox(height: Dimensions.paddingSizeExtraSmall),

// // Main Container with green gradient background
// profileController.profileModel != null ? Container(
//   padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
//   decoration: BoxDecoration(
//     borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
//     gradient: const LinearGradient(
//       colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)], // Dark to medium green
//       begin: Alignment.topLeft,
//       end: Alignment.bottomRight,
//     ),
//   ),
//   child: Column(
//     children: [
//       // Top Row - Two values with icons and wallet
//       Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [

//               // Right - Balance/Reward
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Text(
//                   'balance'.tr, // "الرصيد"
//                   style: robotoRegular.copyWith(
//                     fontSize: Dimensions.fontSizeSmall,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   'EG 0',
//                   style: robotoBold.copyWith(
//                     fontSize: 24,
//                     color: Colors.white,
//                   ),
//                 ),
//               ],
//             ),
//           ),
          
//           const SizedBox(width: 8),
          
//           // Far Right - Wallet Icon
//           GestureDetector(
//             onTap: () {
//               if (profileController.profileModel!.cashInHands! > 0 && 
//                   profileController.profileModel!.earnings == 1) {
//                 Get.toNamed(RouteHelper.getCashInHandRoute());
//               }
//             },
//             child: Container(
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: const Icon(
//                 Icons.account_balance_wallet,
//                 color: Colors.white,
//                 size: 28,
//               ),
//             ),
//           ),
       
//           // Left - Commission/Available Balance
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Text(
//                   'my_earnings'.tr, // 
//                   style: robotoRegular.copyWith(
//                     fontSize: Dimensions.fontSizeSmall,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                  '${PriceConverterHelper.convertPrice(profileController.profileModel!.cashInHands)}',
//                   style: robotoBold.copyWith(
//                     fontSize: 24,
//                     color: Colors.white,
//                   ),
//                 ),
//               ],
//             ),
//           ),
          
//           // Center - Icon with circle badge
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.2),
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white, width: 2),
//             ),
//             child: const Icon(
//               Icons.percent,
//               color: Colors.white,
//               size: 24,
//             ),
//           ),
          
//        ],
//       ),
      
//       const SizedBox(height: Dimensions.paddingSizeDefault),
      
//       // Divider line
//       Container(
//         height: 1,
//         color: Colors.white.withOpacity(0.3),
//       ),
      
//       const SizedBox(height: Dimensions.paddingSizeDefault),
      
//       // Bottom Section - Three stats in a row
//       Row(
//         children: [

//            Expanded(
//             child: _buildStatItem(
//               context,
//               label: 'total_orders'.tr,
//               value: profileController.profileModel?.orderCount.toString() ?? '0',
//             ),
//           ),
        
          
//           // Vertical divider
//           Container(
//             height: 60,
//             width: 1,
//             color: Colors.white.withOpacity(0.3),
//           ),
          
//           Expanded(
//             child: _buildStatItem(
//               context,
//               label: 'this_week_orders'.tr,
//               value: profileController.profileModel?.thisWeekOrderCount.toString() ?? '0',
//             ),
//           ),
          
//           // Vertical divider
//           Container(
//             height: 60,
//             width: 1,
//             color: Colors.white.withOpacity(0.3),
//           ),
//             Expanded(
//             child: _buildStatItem(
//               context,
//               label: 'todays_orders'.tr,
//               value: profileController.profileModel?.todaysOrderCount.toString() ?? '0',
//             ),
//           ),
         
//         ],
//       ),
//     ],
//   ),
// ) : const SizedBox(
//   height: 180,
//   child: Center(child: CircularProgressIndicator()),
// ),

// const SizedBox(height: Dimensions.paddingSizeDefault),

// TitleWidget(title: 'order_requests'.tr), // Add a title
// const SizedBox(height: Dimensions.paddingSizeExtraSmall),

// GetBuilder<OrderController>(builder: (orderController) {
//   return orderController.latestOrderList != null 
//     ? orderController.latestOrderList!.isNotEmpty 
//       ? ListView.builder(
//           itemCount: orderController.latestOrderList!.length,
//           shrinkWrap: true, // Add this - allows ListView to size itself
//           physics: const NeverScrollableScrollPhysics(), // Change this - parent ScrollView handles scrolling
//           padding: EdgeInsets.zero, // Remove padding since parent has padding
//           itemBuilder: (context, index) {
//             return Padding(
//               padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
//               child: OrderRequestWidget(
//                 orderModel: orderController.latestOrderList![index], 
//                 index: index, 
//                 onTap: () {},
//               ),
//             );
//           },
//         ) 
//       : Padding(
//           padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
//           child: Center(child: Text('no_order_request_available'.tr)),
//         )
//     : const Padding(
//         padding: EdgeInsets.all(Dimensions.paddingSizeLarge),
//         child: Center(child: CircularProgressIndicator()),
//       );
// }),

//             ]);
//           }),
//         ),
//       ),
//     );
//   }

//   void _checkPermission(Function callback) async {
//     LocationPermission permission = await Geolocator.requestPermission();
//     permission = await Geolocator.checkPermission();
//     if(permission == LocationPermission.denied
//         || (GetPlatform.isIOS ? false : permission == LocationPermission.whileInUse)) {
//       Get.dialog(CustomAlertDialogWidget(description: 'you_denied'.tr, onOkPressed: () async {
//         Get.back();
//         await Geolocator.requestPermission();
//         _checkPermission(callback);
//       }), barrierDismissible: false);
//     }else if(permission == LocationPermission.deniedForever) {
//       Get.dialog(CustomAlertDialogWidget(description: 'you_denied_forever'.tr, onOkPressed: () async {
//         Get.back();
//         await Geolocator.openAppSettings();
//         _checkPermission(callback);
//       }), barrierDismissible: false);
//     }else {
//       callback();
//     }
//   }

//  Widget _buildStatItem(BuildContext context, {
//   required String label,
//   required String value,
// }) {
//   return Container(
//     padding: const EdgeInsets.symmetric(
//       vertical: Dimensions.paddingSizeSmall,
//       horizontal: 4,
//     ),
//     child: Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           label,
//           style: robotoRegular.copyWith(
//             fontSize: Dimensions.fontSizeSmall,
//             color: Colors.white,
//             fontWeight: FontWeight.bold
//           ),
//           textAlign: TextAlign.center,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: robotoBold.copyWith(
//             fontSize: 32,
//             color: Colors.white,
//             height: 1.0,
//           ),
//           textAlign: TextAlign.center,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
        
//       ],
//     ),
//   );
// }

// }

// class CashInHandCardShimmer extends StatelessWidget {
//   const CashInHandCardShimmer({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Shimmer(
//       duration: const Duration(seconds: 2),
//       enabled: true,
//       child: Container(
//         height: 120, width: MediaQuery.of(context).size.width,
//         padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
//           color: Colors.grey[300],
//         ),
//         child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

//           Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//             Container(height: 20, width: 150, color: Colors.white),
//             const SizedBox(width: Dimensions.paddingSizeSmall),
    
//             Container(height: 40, width: 100, color: Colors.white),
//           ]),
    
//           Row(children: [
//             Container(height: 15, width: 200, color: Colors.white),
//           ]),
    
//         ]),
//       ),
//     );
//   }
// }
