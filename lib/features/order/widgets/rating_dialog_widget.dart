import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tayer_delivery/features/order/controllers/order_controller.dart';
import 'package:tayer_delivery/features/order/domain/models/review_body_model.dart';
import 'package:tayer_delivery/util/dimensions.dart';
import 'package:tayer_delivery/util/styles.dart';
import 'package:tayer_delivery/common/widgets/custom_button_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_text_field_widget.dart';

class RatingDialogWidget extends StatefulWidget {
  final int? orderId;
  final int? userId;
  final Function? onDone;
  const RatingDialogWidget({
    super.key,
    required this.orderId,
    this.userId,
    this.onDone,
  });

  @override
  State<RatingDialogWidget> createState() => _RatingDialogWidgetState();
}

class _RatingDialogWidgetState extends State<RatingDialogWidget> {
  int _rating = 0;
  final TextEditingController _commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      ),
      insetPadding: const EdgeInsets.all(30),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: GetBuilder<OrderController>(
        builder: (orderController) {
          return SizedBox(
            // width: 500,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'rate_the_customer'.tr,
                    style: robotoMedium.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontSize: Dimensions.fontSizeLarge,
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int i = 1; i <= 5; i++)
                          InkWell(
                            onTap: () => setState(() => _rating = i),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Dimensions.paddingSizeExtraSmall,
                              ),
                              child: Icon(
                                i <= _rating ? Icons.star : Icons.star_border,
                                color: i <= _rating
                                    ? Theme.of(context).primaryColor
                                    : Theme.of(context).disabledColor,
                                size: 40,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  CustomTextFieldWidget(
                    hintText: 'write_a_comment'.tr,
                    showTitle: true,
                    controller: _commentController,
                    maxLines: 3,
                    inputType: TextInputType.multiline,
                    inputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                  !orderController.isLoading
                      ? Row(
                          children: [
                            Expanded(
                              child: CustomButtonWidget(
                                buttonText: 'skip'.tr,
                                backgroundColor: Theme.of(
                                  context,
                                ).disabledColor,
                                radius: 50,
                                onPressed: () {
                                  Get.back();
                                  if (widget.onDone != null) {
                                    widget.onDone!();
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: Dimensions.paddingSizeSmall),

                            Expanded(
                              child: CustomButtonWidget(
                                buttonText: 'submit'.tr,
                                radius: 50,
                                onPressed: () {
                                  if (_rating == 0) {
                                    Get.snackbar(
                                      'warning'.tr,
                                      'please_select_a_rating'.tr,
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white,
                                    );
                                  } else {
                                    orderController
                                        .submitReview(
                                          ReviewBodyModel(
                                            orderId: widget.orderId,
                                            rating: _rating,
                                            userId: widget.userId,
                                            comment: _commentController.text,
                                          ),
                                        )
                                        .then((value) {
                                          if (value.isSuccess &&
                                              widget.onDone != null) {
                                            widget.onDone!();
                                          }
                                        });
                                  }
                                },
                              ),
                            ),
                          ],
                        )
                      : const Center(child: CircularProgressIndicator()),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
