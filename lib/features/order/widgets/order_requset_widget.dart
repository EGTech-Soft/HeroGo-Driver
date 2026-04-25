import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tayer_delivery/features/order/controllers/order_controller.dart';
import 'package:tayer_delivery/features/address/controllers/address_controller.dart';
import 'package:tayer_delivery/features/profile/controllers/profile_controller.dart';
import 'package:tayer_delivery/features/splash/controllers/splash_controller.dart';
import 'package:tayer_delivery/features/order/domain/models/order_model.dart';
import 'package:tayer_delivery/helper/date_converter_helper.dart';
import 'package:tayer_delivery/helper/price_converter_helper.dart';
import 'package:tayer_delivery/helper/route_helper.dart';
import 'package:tayer_delivery/util/dimensions.dart';
import 'package:tayer_delivery/util/images.dart';
import 'package:tayer_delivery/util/styles.dart';
import 'package:tayer_delivery/common/widgets/confirmation_dialog_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_button_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_image_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:tayer_delivery/features/order/screens/order_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tayer_delivery/features/order/screens/order_location_screen.dart';

class OrderRequestWidget extends StatelessWidget {
  final OrderModel orderModel;
  final int index;
  final bool fromDetailsPage;
  final Function onTap;
  const OrderRequestWidget({
    super.key,
    required this.orderModel,
    required this.index,
    required this.onTap,
    this.fromDetailsPage = false,
  });

  @override
  Widget build(BuildContext context) {
    bool parcel = orderModel.orderType == 'parcel';
    double distance = Get.find<AddressController>().getRestaurantDistance(
      LatLng(
        double.parse(
          parcel
              ? orderModel.deliveryAddress?.latitude ?? '0'
              : orderModel.storeLat ?? '0',
        ),
        double.parse(
          parcel
              ? orderModel.deliveryAddress?.longitude ?? '0'
              : orderModel.storeLng ?? '0',
        ),
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.8),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
        ],
      ),
      child: GetBuilder<OrderController>(
        builder: (orderController) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        spacing: 15,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(50),
                                child: Image.asset(
                                  Images.customerMarker,
                                  height: 45,
                                  width: 45,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(
                                width: Dimensions.paddingSizeSmall,
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (orderModel
                                            .customerDeliveredOrdersCount !=
                                        null)
                                      Text(
                                        '(${orderModel.customerDeliveredOrdersCount} ${orderModel.customerDeliveredOrdersCount! > 1 ? 'previous_orders'.tr : 'previous_order'.tr})',
                                        style: robotoRegular.copyWith(
                                          fontSize:
                                              Dimensions.fontSizeExtraSmall,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    Text(
                                      'deliver_from'.tr,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: robotoMedium.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: Dimensions.paddingSizeExtraSmall,
                                    ),
                                    Text(
                                      parcel
                                          ? (orderModel.areaName ??
                                                orderModel
                                                    .deliveryAddress
                                                    ?.address ??
                                                "")
                                          : (orderModel.storeAddress ?? ""),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: robotoRegular.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(50),
                                child: Image.asset(
                                  Images.dmAvatar,
                                  height: 45,
                                  width: 45,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(
                                width: Dimensions.paddingSizeSmall,
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'deliver_to'.tr,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: robotoMedium.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: Dimensions.paddingSizeExtraSmall,
                                    ),
                                    Text(
                                      parcel
                                          ? orderModel
                                                    .receiverDetails
                                                    ?.areaName ??
                                                orderModel
                                                    .receiverDetails
                                                    ?.address ??
                                                ''
                                          : orderModel
                                                    .deliveryAddress
                                                    ?.areaName ??
                                                orderModel
                                                    .deliveryAddress
                                                    ?.address ??
                                                '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: robotoRegular.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${DateConverterHelper.timeDistanceSmart(orderModel.createdAt!)}',
                              style: robotoMedium.copyWith(
                                color: Theme.of(context).primaryColor,
                                fontSize: Dimensions.fontSizeSmall,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: Dimensions.paddingSizeSmall),

                            orderModel.deliveryAddress != null
                                ? Container(
                                    width: 110,
                                    decoration: BoxDecoration(
                                      color: Theme.of(
                                        context,
                                      ).primaryColor.withOpacity(0.8),
                                      borderRadius: BorderRadius.circular(
                                        Dimensions.radiusDefault,
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: Dimensions.paddingSizeSmall,
                                      vertical: Dimensions.paddingSizeSmall,
                                    ),
                                    child: Text(
                                      '${distance > 1000 ? '1000+' : distance.toStringAsFixed(2)} ${'km_away_from_you'.tr}',
                                      style: robotoMedium.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).cardColor,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  )
                                : const SizedBox(),
                          ],
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Row(
                            //   mainAxisAlignment: MainAxisAlignment.start,
                            //   children: [
                            //     // order product
                            //     Container(
                            //       width: MediaQuery.of(context).size.width * 0.45,
                            //       padding: const EdgeInsets.symmetric(
                            //         horizontal: 12,
                            //         vertical: 8,
                            //       ),
                            //       decoration: BoxDecoration(
                            //         color: Theme.of(context).cardColor,
                            //         borderRadius: BorderRadius.circular(12),
                            //         border: Border.all(
                            //           color:
                            //               Theme.of(context).dividerColor ??
                            //               Colors.grey.shade300,
                            //         ),
                            //       ),
                            //       child: Row(
                            //         children: [
                            //           Icon(
                            //             Icons.shopping_bag_outlined,
                            //             size: 18,
                            //             color: Theme.of(context).dividerColor,
                            //           ),
                            //           const SizedBox(width: 6),
                            //           Flexible(
                            //             child: Text(
                            //               '${'product_type'.tr}: ${orderModel.productType ?? ''} ',
                            //               style: robotoRegular.copyWith(
                            //                 fontSize: Dimensions.fontSizeSmall,
                            //                 fontWeight: FontWeight.bold,
                            //                 // color: Theme.of(context).disabledColor,
                            //               ),
                            //             ),
                            //           ),
                            //         ],
                            //       ),
                            //     ),

                            //   ],
                            // ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: 5,
                                margin: const EdgeInsets.only(
                                  left: Dimensions.paddingSizeLarge,
                                ),
                                child: ListView.builder(
                                  itemCount: 4,
                                  shrinkWrap: true,
                                  itemBuilder: (context, index) {
                                    return Container(
                                      margin: const EdgeInsets.only(
                                        bottom:
                                            Dimensions.paddingSizeExtraSmall,
                                      ),
                                      height: 5,
                                      width: 10,
                                      color: Colors.blue,
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),

                        InkWell(
                          onTap: () => Get.to(
                            () => OrderLocationScreen(
                              orderModel: orderModel,
                              orderController: orderController,
                              index: index,
                              onTap: onTap,
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Dimensions.paddingSizeSmall,
                              vertical: Dimensions.paddingSizeSmall,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(
                                Dimensions.radiusDefault,
                              ),
                            ),
                            child: Text(
                              'view_on_map'.tr,
                              style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeExtraSmall,
                                color: Theme.of(context).cardColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(Dimensions.radiusDefault),
                  ),
                ),
                child: Directionality(
                  textDirection: Get.locale?.languageCode == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: Column(
                    children: [
                      IntrinsicHeight(
                        child: Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.shopping_bag_outlined,
                                    size: 18,
                                    color: Theme.of(context).dividerColor,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '${'product_type'.tr}: ${(orderModel.productType == '' || orderModel.productType == null) ? "${orderModel.moduleType}" : orderModel.productType} ',
                                      style: robotoRegular.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            VerticalDivider(
                              width: 20,
                              thickness: 1,
                              color: Theme.of(
                                context,
                              ).disabledColor.withOpacity(0.3),
                            ),
                            Expanded(
                              flex: 6,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.monetization_on_outlined,
                                        size: 20,
                                        color: Theme.of(context).primaryColor,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${'shipping_price'.tr}:',
                                              style: robotoMedium.copyWith(
                                                fontSize: Dimensions
                                                    .fontSizeExtraSmall,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              '${(orderModel.deliveryCharge ?? 0).toInt()} ${'currency_symbol'.tr}',
                                              style: robotoMedium.copyWith(
                                                fontSize:
                                                    Dimensions.fontSizeLarge,
                                                fontWeight: FontWeight.bold,
                                                color: Theme.of(
                                                  context,
                                                ).primaryColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraSmall,
                                  ),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.shopping_bag_outlined,
                                        size: 20,
                                        color: Theme.of(context).dividerColor,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${'order_price'.tr}:',
                                              style: robotoRegular.copyWith(
                                                fontSize: Dimensions
                                                    .fontSizeExtraSmall,
                                                fontWeight: FontWeight.bold,
                                                color: Theme.of(
                                                  context,
                                                ).dividerColor,
                                              ),
                                            ),
                                            Text(
                                              // orderModel.orderType == 'delivery'
                                              //     ? '${(orderModel.orderAmount ?? 0)}  ${'currency_symbol'.tr}'
                                              //     :
                                              '${double.parse(orderModel.productPrice ?? '0').toInt()}  ${'currency_symbol'.tr}',
                                              style: robotoRegular.copyWith(
                                                fontSize:
                                                    Dimensions.fontSizeLarge,
                                                fontWeight: FontWeight.bold,
                                                color: Theme.of(
                                                  context,
                                                ).dividerColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Theme.of(context).disabledColor.withOpacity(0.05),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(Dimensions.radiusDefault),
                  ),
                ),
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                margin: const EdgeInsets.all(0.2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Expanded(
                    //   child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [

                    //     (Get.find<SplashController>().configModel!.showDmEarning! && Get.find<ProfileController>().profileModel != null
                    //         && Get.find<ProfileController>().profileModel!.earnings == 1) ? Text(
                    //       PriceConverterHelper.convertPrice(orderModel.originalDeliveryCharge! + orderModel.dmTips!),
                    //       style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                    //     ) : const SizedBox(),
                    //     const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                    //     Container(
                    //       decoration: BoxDecoration(
                    //         color: Theme.of(context).primaryColor.withOpacity(0.15),
                    //         borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    //       ),
                    //       padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
                    //       child: Text(
                    //         '${'payment'.tr} - ${orderModel.paymentMethod == 'cash_on_delivery' ? 'cod'.tr : orderModel.paymentMethod == 'wallet' ? 'wallet'.tr : 'digitally_paid'.tr}',
                    //         style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall, ),
                    //       ),
                    //     ),
                    //   ]),
                    // ),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Get.dialog(
                                ConfirmationDialogWidget(
                                  icon: Images.warning,
                                  title: 'are_you_sure_to_ignore'.tr,
                                  description: parcel
                                      ? 'you_want_to_ignore_this_delivery'.tr
                                      : 'you_want_to_ignore_this_order'.tr,
                                  onYesPressed: () {
                                    if (Get.isSnackbarOpen) {
                                      Get.back();
                                    }
                                    orderController.ignoreOrder(index);
                                    Get.back();
                                    showCustomSnackBar(
                                      'order_ignored'.tr,
                                      isError: false,
                                    );
                                  },
                                ),
                                barrierDismissible: false,
                              ),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(double.infinity, 40),
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    Dimensions.radiusDefault,
                                  ),
                                  side: BorderSide(
                                    width: 1,
                                    color: Theme.of(context).dividerColor,
                                  ),
                                ),
                              ),
                              child: Text(
                                'ignore'.tr,
                                textAlign: TextAlign.center,
                                style: robotoRegular.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyLarge!.color,
                                  fontSize: Dimensions.fontSizeLarge,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: Dimensions.paddingSizeSmall),

                          Expanded(
                            child: CustomButtonWidget(
                              height: 40,
                              radius: Dimensions.radiusDefault,
                              buttonText: 'accept'.tr,
                              backgroundColor: Theme.of(context).primaryColor,
                              fontSize: Dimensions.fontSizeDefault,
                              onPressed: () => Get.dialog(
                                ConfirmationDialogWidget(
                                  icon: Images.warning,
                                  title: 'are_you_sure_to_accept'.tr,
                                  description: parcel
                                      ? 'you_want_to_accept_this_delivery'.tr
                                      : 'you_want_to_accept_this_order'.tr,
                                  onYesPressed: () async {
                                    bool isSuccess = await orderController
                                        .acceptOrder(
                                          orderModel.id,
                                          index,
                                          orderModel,
                                        );
                                    if (isSuccess) {
                                      onTap();
                                      // Wait a bit for UI to settle, then navigate
                                      await Future.delayed(
                                        const Duration(milliseconds: 300),
                                      );

                                      // Refresh order lists
                                      await Get.find<OrderController>()
                                          .getCurrentOrders();

                                      // Navigate to order details
                                      int orderIndex =
                                          orderController.currentOrderList
                                              ?.indexWhere(
                                                (order) =>
                                                    order.id == orderModel.id,
                                              ) ??
                                          0;

                                      // Get.toNamed(
                                      //   RouteHelper.getOrderDetailsRoute(orderModel.id),
                                      //   arguments: OrderDetailsScreen(
                                      //     orderId: orderModel.id, isRunningOrder: true, orderIndex: orderIndex >= 0 ? orderIndex : 0,
                                      //   ),
                                      // );
                                    } else {
                                      Get.find<OrderController>()
                                          .getLatestOrders();
                                    }
                                  },
                                ),
                                barrierDismissible: false,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
