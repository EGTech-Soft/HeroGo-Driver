import 'package:tayer_delivery/util/dimensions.dart';
import 'package:tayer_delivery/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class CountCardWidget extends StatelessWidget {
  final String title;
  final String? value;
  
  const CountCardWidget({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: Dimensions.paddingSizeDefault,
        horizontal: Dimensions.paddingSizeSmall,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          value != null
              ? Text(
                  value!,
                  style: robotoBold.copyWith(
                    fontSize: 48,
                    color: Colors.black,
                    height: 1.0,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : Shimmer(
                  duration: const Duration(seconds: 2),
                  enabled: value == null,
                  color: Colors.grey[300]!,
                  child: Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          
          Text(
            title,
            style: robotoMedium.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
