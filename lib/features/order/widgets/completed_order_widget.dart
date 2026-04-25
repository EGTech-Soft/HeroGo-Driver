import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tayer_delivery/common/widgets/custom_image_widget.dart';
import 'package:tayer_delivery/features/order/domain/models/order_model.dart';
import 'package:tayer_delivery/features/order/screens/order_details_screen.dart';
import 'package:tayer_delivery/helper/date_converter_helper.dart';
import 'package:tayer_delivery/util/dimensions.dart';
import 'package:tayer_delivery/util/styles.dart';

class CompletedOrderWidget extends StatelessWidget {
  final OrderModel orderModel;
  final int index;
  const CompletedOrderWidget({
    super.key,
    required this.orderModel,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    bool parcel = orderModel.orderType == 'parcel';

    return InkWell(
      onTap: () => Get.to(
        () => OrderDetailsScreen(
          orderId: orderModel.id,
          isRunningOrder: false,
          orderIndex: index,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: Dimensions.paddingSizeSmall,
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Product Image (Right side in RTL)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        Dimensions.radiusSmall,
                      ),
                      child: CustomImageWidget(
                        image: parcel
                            ? (orderModel.parcelCategory != null
                                  ? orderModel.parcelCategory!.imageFullUrl!
                                  : '')
                            : orderModel.storeLogoFullUrl ?? '',
                        height: 65,
                        width: 65,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.85),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(Dimensions.radiusSmall),
                            topRight: Radius.circular(Dimensions.radiusSmall),
                          ),
                        ),
                        child: Text(
                          'piece'.tr,
                          style: robotoRegular.copyWith(
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: Dimensions.paddingSizeSmall),

                // Order Info (Center)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${'order_id'.tr}: #${orderModel.id}',
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${'from'.tr} ${parcel ? orderModel.areaName ?? orderModel.deliveryAddress?.address ?? "" : orderModel.storeAddress ?? ""} - ${'to'.tr} ${parcel ? orderModel.receiverDetails?.areaName ?? orderModel.receiverDetails?.address ?? '' : orderModel.deliveryAddress?.areaName ?? orderModel.deliveryAddress?.address ?? ''}',
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateConverterHelper.dateTimeStringToDateTime(
                          orderModel.createdAt!,
                        ),
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeExtraSmall,
                          color: Theme.of(context).disabledColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Dimensions.paddingSizeSmall),

                // Status and Product Count (Left side in RTL)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      orderModel.orderStatus?.tr ?? '',
                      style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                    Text(
                      '${orderModel.detailsCount ?? 0} ${'products'.tr}',
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).disabledColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            const Divider(height: 1),
          ],
        ),
      ),
    );
  }
}
