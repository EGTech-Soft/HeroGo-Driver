import 'package:tayer_delivery/features/order/controllers/order_controller.dart';
import 'package:tayer_delivery/util/dimensions.dart';
import 'package:tayer_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:tayer_delivery/features/order/widgets/history_order_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    
    // Defer data fetch until after build is complete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<OrderController>().getCompletedOrders(1);
    });
    
    // Add scroll listener once in initState
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    final orderController = Get.find<OrderController>();
    
    if (scrollController.position.pixels == scrollController.position.maxScrollExtent
        && orderController.completedOrderList != null
        && !orderController.paginate) {
      int pageSize = (orderController.pageSize! / 10).ceil();
      if (orderController.offset < pageSize) {
        orderController.setOffset(orderController.offset + 1);
        debugPrint('end of the page');
        orderController.showBottomLoader();
        orderController.getCompletedOrders(orderController.offset);
      }
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderController>(builder: (orderController) {
      return Scaffold(
        appBar: CustomAppBarWidget(
          title: 'my_orders'.tr,
          isBackButtonExist: false,
          orderCount: orderController.completedOrderList?.length,
        ),
        body: orderController.completedOrderList != null
            ? orderController.completedOrderList!.isNotEmpty
                ? RefreshIndicator(
                    onRefresh: () async {
                      await orderController.getCompletedOrders(1);
                    },
                    child: SingleChildScrollView(
                      controller: scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Center(
                        child: SizedBox(
                          width: 1170,
                          child: Column(
                            children: [
                              ListView.builder(
                                padding: const EdgeInsets.all(
                                    Dimensions.paddingSizeSmall),
                                itemCount:
                                    orderController.completedOrderList!.length,
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  return HistoryOrderWidget(
                                    orderModel: orderController
                                        .completedOrderList![index],
                                    isRunning: false,
                                    index: index,
                                  );
                                },
                              ),
                              orderController.paginate
                                  ? const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(
                                            Dimensions.paddingSizeSmall),
                                        child: CircularProgressIndicator(),
                                      ),
                                    )
                                  : const SizedBox(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                : Center(child: Text('no_order_found'.tr))
            : const Center(child: CircularProgressIndicator()),
      );
    });
  }
}
