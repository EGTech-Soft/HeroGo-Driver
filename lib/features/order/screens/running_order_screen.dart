import 'package:tayer_delivery/features/order/controllers/order_controller.dart';
import 'package:tayer_delivery/util/dimensions.dart';
import 'package:tayer_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:tayer_delivery/features/order/widgets/history_order_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RunningOrderScreen extends StatelessWidget {
  const RunningOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.find<OrderController>().getCurrentOrders();
    return GetBuilder<OrderController>(builder: (orderController) {
      return Scaffold(
        appBar: CustomAppBarWidget(
          title: 'running_orders'.tr,
          isBackButtonExist: false,
          orderCount: orderController.currentOrderList?.length,
        ),
        body: orderController.currentOrderList != null
            ? orderController.currentOrderList!.isNotEmpty
                ? RefreshIndicator(
                    onRefresh: () async {
                      await orderController.getCurrentOrders();
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Center(
                          child: SizedBox(
                        width: 1170,
                        child: ListView.builder(
                          padding:
                              const EdgeInsets.all(Dimensions.paddingSizeSmall),
                          itemCount: orderController.currentOrderList!.length,
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return HistoryOrderWidget(
                                orderModel:
                                    orderController.currentOrderList![index],
                                isRunning: true,
                                index: index);
                          },
                        ),
                      )),
                    ),
                  )
                : Center(child: Text('no_order_found'.tr))
            : const Center(child: CircularProgressIndicator()),
      );
    });
  }
}
