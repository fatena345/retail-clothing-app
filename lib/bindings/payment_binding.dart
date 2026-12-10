
import 'package:geeta/view/payment/payment_controllers/payment_controller.dart';
import 'package:get/get.dart';

class PaymentBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => PaymentController());
  }

}