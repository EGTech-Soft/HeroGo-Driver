import 'dart:developer';

import 'package:tayer_delivery/features/order/domain/models/order_details_model.dart';
import 'package:tayer_delivery/features/order/domain/models/order_model.dart';
import 'package:tayer_delivery/util/dimensions.dart';
import 'package:tayer_delivery/util/styles.dart';
import 'package:tayer_delivery/common/widgets/custom_image_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

class InfoCardWidget extends StatelessWidget {
  final String title;
  final String image;
  final String? name;
  final DeliveryAddress? address;
  final String? phone;
  final String? latitude;
  final String? longitude;
  final bool showButton;
  final bool isStore;
  final Function? messageOnTap;
  final OrderModel order;
  final bool isChatAllow;
  final int? customerDeliveredOrdersCount;
  final bool? isSender;
  final CustomerReview? customerReview;

  const InfoCardWidget({
    super.key,
    required this.title,
    required this.image,
    required this.name,
    required this.address,
    required this.phone,
    required this.latitude,
    required this.longitude,
    required this.showButton,
    this.messageOnTap,
    this.isStore = false,
    required this.order,
    required this.isChatAllow,
    this.customerDeliveredOrdersCount,
    this.isSender,
    this.customerReview,
  });

  @override
  Widget build(BuildContext context) {
    log("isStore: $isStore");
    log(
      "======$isStore,customerReview:${customerReview != null},customerDeliveredOrdersCount:${customerDeliveredOrdersCount != null},order.customer?.orderCount:${order.customer?.orderCount}  ${(!isStore && (customerReview != null || customerDeliveredOrdersCount != null || order.customer?.orderCount != null))}",
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        boxShadow: Get.isDarkMode
            ? null
            : [
                BoxShadow(
                  color: Colors.grey[200]!,
                  spreadRadius: 1,
                  blurRadius: 5,
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: Dimensions.paddingSizeSmall),

          Text(
            title,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          (name != null && name!.isNotEmpty)
              ? Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipOval(
                          child: CustomImageWidget(
                            image: image,
                            height: 40,
                            width: 40,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: Dimensions.paddingSizeSmall),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name!,
                                style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(
                                height: Dimensions.paddingSizeExtraSmall,
                              ),
                              if ((customerReview != null ||
                                  customerDeliveredOrdersCount != null ||
                                  order.customer?.orderCount != null))
                                Container(
                                  margin: const EdgeInsets.only(
                                    bottom: Dimensions.paddingSizeExtraSmall,
                                  ),
                                  child: Row(
                                    children: [
                                      if (customerReview != null)
                                        Row(
                                          children: [
                                            Row(
                                              children: _buildStars(
                                                customerReview!.averageRating ??
                                                    0,
                                              ),
                                            ),
                                            Text(
                                              ' (${customerReview!.totalReviews ?? 0})',
                                              style: robotoRegular.copyWith(
                                                fontSize: 10,
                                                color: Theme.of(
                                                  context,
                                                ).disabledColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (customerDeliveredOrdersCount !=
                                              null ||
                                          order.customer?.orderCount != null)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: Dimensions
                                                .paddingSizeExtraSmall,
                                          ),
                                          child: Text(
                                            '(${'previous_orders'.tr}: ${customerDeliveredOrdersCount ?? order.customer?.orderCount ?? 0})',
                                            style: robotoRegular.copyWith(
                                              fontSize: 10,
                                              color: Theme.of(
                                                context,
                                              ).primaryColor,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                              // (isStore && customerDeliveredOrdersCount != null)
                              //     ? Text(
                              //         '${'previous_orders'.tr}: $customerDeliveredOrdersCount',
                              //         style: robotoRegular.copyWith(
                              //           fontSize: Dimensions.fontSizeSmall,
                              //           fontWeight: FontWeight.bold,
                              //         ),
                              //       )
                              //     : const SizedBox(),
                              // const SizedBox(
                              //   height: Dimensions.paddingSizeExtraSmall,
                              // ),
                              Text(
                                address!.address ?? '',
                                style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  //, color: Theme.of(context).disabledColor
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(
                                height: address!.address != null
                                    ? Dimensions.paddingSizeExtraSmall
                                    : 0,
                              ),

                              Wrap(
                                children: [
                                  (address!.streetNumber != null &&
                                          address!.streetNumber!.isNotEmpty)
                                      ? Text(
                                          '${'street_number'.tr}: ${address!.streetNumber!}, ',
                                          style: robotoRegular.copyWith(
                                            fontSize:
                                                Dimensions.fontSizeExtraSmall,
                                            color: Theme.of(
                                              context,
                                            ).disabledColor,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        )
                                      : const SizedBox(),

                                  (address!.house != null &&
                                          address!.house!.isNotEmpty)
                                      ? Text(
                                          '${'house'.tr}: ${address!.house!}, ',
                                          style: robotoRegular.copyWith(
                                            fontSize:
                                                Dimensions.fontSizeExtraSmall,
                                            color: Theme.of(
                                              context,
                                            ).disabledColor,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        )
                                      : const SizedBox(),

                                  (address!.floor != null &&
                                          address!.floor!.isNotEmpty)
                                      ? Text(
                                          '${'floor'.tr}: ${address!.floor!}',
                                          style: robotoRegular.copyWith(
                                            fontSize:
                                                Dimensions.fontSizeExtraSmall,
                                            color: Theme.of(
                                              context,
                                            ).disabledColor,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        )
                                      : const SizedBox(),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    showButton
                        ? Row(
                            children: [
                              Flexible(
                                child: TextButton.icon(
                                  onPressed: () async {
                                    if (await canLaunchUrlString(
                                      'tel:$phone',
                                    )) {
                                      launchUrlString(
                                        'tel:$phone',
                                        mode: LaunchMode.externalApplication,
                                      );
                                    } else {
                                      showCustomSnackBar(
                                        'invalid_phone_number_found',
                                      );
                                    }
                                  },
                                  icon: Icon(
                                    Icons.call,
                                    color: Theme.of(context).primaryColor,
                                    size: 20,
                                  ),
                                  label: Text(
                                    'call'.tr,
                                    style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),

                              isStore && isChatAllow
                                  ? order.isGuest!
                                        ? const SizedBox()
                                        : Flexible(
                                            child: TextButton.icon(
                                              onPressed:
                                                  messageOnTap
                                                      as void Function()?,
                                              icon: Icon(
                                                Icons.message,
                                                color: Theme.of(
                                                  context,
                                                ).primaryColor,
                                                size: 20,
                                              ),
                                              label: Text(
                                                'chat'.tr,
                                                style: robotoRegular.copyWith(
                                                  fontSize:
                                                      Dimensions.fontSizeSmall,
                                                  color: Theme.of(
                                                    context,
                                                  ).primaryColor,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          )
                                  : const SizedBox(),

                              Flexible(
                                child: TextButton.icon(
                                  onPressed: () async {
                                    String url =
                                        'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&mode=d';
                                    if (await canLaunchUrlString(url)) {
                                      await launchUrlString(
                                        url,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    } else {
                                      throw '${'could_not_launch'.tr} $url';
                                    }
                                  },
                                  //  icon: Icon(Icons.directions, color: Theme.of(context).disabledColor, size: 20),
                                  icon: Icon(
                                    Icons.location_pin,
                                    color: Theme.of(context).primaryColor,
                                    size: 20,
                                  ),
                                  label: Text(
                                    isSender == true
                                        ? 'gotoSender'.tr
                                        : 'gotoReceiver'.tr,
                                    style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const SizedBox(height: Dimensions.paddingSizeDefault),
                  ],
                )
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: Dimensions.paddingSizeSmall,
                    ),
                    child: Text(
                      'no_store_data_found'.tr,
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  List<Widget> _buildStars(double rating) {
    List<Widget> stars = [];
    for (int i = 0; i < 5; i++) {
      stars.add(
        Icon(
          Icons.star,
          color: i < rating.floor() ? Colors.green : Colors.grey[300],
          size: 14,
        ),
      );
    }
    return stars;
  }
}
