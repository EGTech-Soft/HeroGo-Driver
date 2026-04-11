import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tayer_delivery/common/widgets/custom_button_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:tayer_delivery/features/address/controllers/address_controller.dart';
import 'package:tayer_delivery/features/order/controllers/order_controller.dart';
import 'package:tayer_delivery/features/order/domain/models/order_model.dart';
import 'package:tayer_delivery/features/order/screens/order_location_screen.dart';
import 'package:tayer_delivery/helper/date_converter_helper.dart';
import 'package:tayer_delivery/helper/route_helper.dart';
import 'package:tayer_delivery/util/dimensions.dart';
import 'package:tayer_delivery/util/images.dart';
import 'package:tayer_delivery/util/styles.dart';
import 'package:tayer_delivery/common/widgets/custom_image_widget.dart';
import 'package:tayer_delivery/features/order/screens/order_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

class HistoryOrderWidget extends StatelessWidget {
  final OrderModel orderModel;
  final bool isRunning;
  final int index;
  const HistoryOrderWidget({
    super.key,
    required this.orderModel,
    required this.isRunning,
    required this.index,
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
                  children: [
                    Flexible(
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
                                    Row(
                                      children: [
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
                                          width:
                                              Dimensions.paddingSizeExtraSmall,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: Dimensions.paddingSizeExtraSmall,
                                    ),

                                    Text(
                                      parcel
                                          ? orderModel.areaName ??
                                                orderModel
                                                    .deliveryAddress
                                                    ?.address ??
                                                ""
                                          : orderModel.storeAddress ?? "",
                                      // parcel ? orderModel.areaName ?? '' : orderModel.areaName ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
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
                                    Row(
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
                                          width:
                                              Dimensions.paddingSizeExtraSmall,
                                        ),
                                      ],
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
                    Flexible(
                      child: Column(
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
                              const SizedBox(
                                height: Dimensions.paddingSizeSmall,
                              ),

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
                                onTap: () {},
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
                    ),
                  ],
                ),
              ),
              //
              // ---------- START: AREA + PRICES UI ----------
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
                                  // SHIPPING PRICE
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
                                  // ORDER PRICE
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
                                              '${(orderModel.orderAmount ?? 0)}  ${'currency_symbol'.tr}',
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
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => OrderDetailsScreen(
                                      orderId: orderModel.id,
                                      isRunningOrder: isRunning,
                                      orderIndex: index,
                                    ),
                                  ),
                                );
                              },
                              style: TextButton.styleFrom(
                                minimumSize: const Size(double.infinity, 45),
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    Dimensions.radiusSmall,
                                  ),
                                  side: BorderSide(
                                    width: 2,
                                    color: Theme.of(context).dividerColor,
                                  ),
                                ),
                              ),
                              child: Text(
                                'details'.tr,
                                textAlign: TextAlign.center,
                                style: robotoBold.copyWith(
                                  color: Theme.of(context).dividerColor,
                                  fontSize: Dimensions.fontSizeLarge,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: Dimensions.paddingSizeSmall),
                          Expanded(
                            child: CustomButtonWidget(
                              backgroundColor: Theme.of(context).primaryColor,
                              height: 45,
                              onPressed: () async {
                                String url;
                                if (parcel &&
                                    (orderModel.orderStatus == 'picked_up')) {
                                  url =
                                      'https://www.google.com/maps/dir/?api=1&destination=${orderModel.receiverDetails!.latitude}'
                                      ',${orderModel.receiverDetails!.longitude}&mode=d';
                                } else if (parcel) {
                                  url =
                                      'https://www.google.com/maps/dir/?api=1&destination=${orderModel.deliveryAddress!.latitude}'
                                      ',${orderModel.deliveryAddress!.longitude}&mode=d';
                                } else if (orderModel.orderStatus ==
                                    'picked_up') {
                                  url =
                                      'https://www.google.com/maps/dir/?api=1&destination=${orderModel.deliveryAddress!.latitude}'
                                      ',${orderModel.deliveryAddress!.longitude}&mode=d';
                                } else {
                                  url =
                                      'https://www.google.com/maps/dir/?api=1&destination=${orderModel.storeLat ?? '0'}'
                                      ',${orderModel.storeLng ?? '0'}&mode=d';
                                }
                                if (await canLaunchUrlString(url)) {
                                  await launchUrlString(
                                    url,
                                    mode: LaunchMode.externalApplication,
                                  );
                                } else {
                                  showCustomSnackBar(
                                    '${'could_not_launch'.tr} $url',
                                  );
                                }
                              },
                              buttonText: 'direction'.tr,
                              icon: Icons.directions,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    // bool parcel = orderModel.orderType == 'parcel';

    // return InkWell(
    //   onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => OrderDetailsScreen(orderId: orderModel.id, isRunningOrder: isRunning, orderIndex: index))),
    //   child: Container(
    //     padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
    //     margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
    //     decoration: BoxDecoration(
    //       color: Theme.of(context).cardColor,
    //       boxShadow: Get.isDarkMode ? null : [BoxShadow(color: Colors.grey[200]!, spreadRadius: 1, blurRadius: 5)],
    //       borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
    //     ),
    //     child: Row(children: [

    //       Container(
    //         height: 70, width: 70, alignment: Alignment.center,
    //         decoration: parcel ? BoxDecoration(
    //           borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
    //           color: Theme.of(context).primaryColor.withOpacity(0.2),
    //         ) : null,
    //         child: ClipRRect(
    //           borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
    //           child: CustomImageWidget(
    //             image: parcel ? '${orderModel.parcelCategory != null ? orderModel.parcelCategory!.imageFullUrl : ''}' : orderModel.storeLogoFullUrl ?? '',
    //             height: parcel ? 45 : 70, width: parcel ? 45 : 70, fit: BoxFit.cover,
    //           ),
    //         ),
    //       ),
    //       const SizedBox(width: Dimensions.paddingSizeSmall),

    //       Expanded(
    //         child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

    //           Row(children: [
    //             Text(
    //               '${parcel ? 'delivery_id'.tr : 'order_id'.tr}:',
    //               style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
    //             ),
    //             const SizedBox(width: Dimensions.paddingSizeExtraSmall),
    //             Expanded(child: Text(
    //               '#${orderModel.id}',
    //               style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
    //             )),
    //             parcel ? Container(
    //               padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
    //               decoration: BoxDecoration(
    //                 borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
    //                 color: Theme.of(context).primaryColor.withOpacity(0.1),
    //               ),
    //               child: Text('parcel'.tr, style: robotoMedium.copyWith(
    //                 fontSize: Dimensions.fontSizeExtraSmall, color: Theme.of(context).primaryColor,
    //               )),
    //             ) : const SizedBox(),
    //           ]),
    //           const SizedBox(height: Dimensions.paddingSizeExtraSmall),

    //           Text(
    //             parcel ? orderModel.parcelCategory != null ? orderModel.parcelCategory!.name! : 'no_parcel_category_data_found'.tr : orderModel.storeName ?? 'no_store_data_found'.tr,
    //             style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).primaryColor),
    //           ),
    //           const SizedBox(height: Dimensions.paddingSizeExtraSmall),

    //           Text(
    //             '${'from'.tr}: ${orderModel.areaName ?? 'no_address_data_found'.tr} - ${'to'.tr}: ${orderModel.receiverAreaName ?? ''}',
    //             style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
    //           ),
    //           const SizedBox(height: Dimensions.paddingSizeExtraSmall),

    //           Row(children: [
    //             const Icon(Icons.access_time, size: 15),
    //             const SizedBox(width: Dimensions.paddingSizeExtraSmall),
    //             Text(
    //               DateConverterHelper.dateTimeStringToDateTime(orderModel.createdAt!),
    //               style: robotoRegular.copyWith(color: Theme.of(context).disabledColor, fontSize: Dimensions.fontSizeSmall),
    //             ),
    //           ]),

    //         ]),
    //       ),

    //     ]),
    //   ),
    // );
  }
}
