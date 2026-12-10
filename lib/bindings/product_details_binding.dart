import 'package:geeta/view/cart/cart_controller/cart_controller.dart';
import 'package:geeta/view/favorite/favorite_controllers/favorite_controller.dart';
import 'package:get/get.dart';
import 'package:geeta/view/products/product_details/product_details_controllers/product_details_controller.dart';

class ProductDetailsBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => ProductDetailsController());

    Get.lazyPut(() => FavoriteController());
    Get.lazyPut(() => CartController());
  }
}