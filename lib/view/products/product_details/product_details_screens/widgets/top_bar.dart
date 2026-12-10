import 'package:flutter/material.dart';
import 'package:geeta/core/constants/app_colors.dart';
import 'package:geeta/core/constants/app_values.dart';
import 'package:geeta/model/product/product_model.dart';
import 'package:geeta/view/favorite/favorite_controllers/favorite_controller.dart';
import 'package:geeta/view/products/product_details/product_details_controllers/product_details_controller.dart';
import 'package:get/get.dart';

class TopBar extends StatelessWidget {
   const TopBar({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppPaddingWidth.p20,
        vertical: AppPaddingHeight.p10,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: Get.back,
            icon: const Icon(Icons.arrow_back, color: AppColors.blackText),
          ),
          GetBuilder<FavoriteController>(
  builder: (fav) {
    final isFav = fav.isFavorite(product.id);
    return CircleAvatar(
      backgroundColor: AppColors.white,
      radius: AppRadius.r22,
      child: IconButton(
        onPressed: () => fav.toggleFavorite(product),
        icon: Icon(
          isFav ? Icons.favorite : Icons.favorite_border,
          color: isFav ? AppColors.red : AppColors.blackText,
        ),
      ),
    );
  },
)
        ],
      ),
    );
  }
}
