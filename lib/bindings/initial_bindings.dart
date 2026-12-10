import 'package:geeta/core/services/security/root_detection_service.dart';
import 'package:geeta/core/services/sqflite/sqflite_service.dart';
import 'package:geeta/core/services/websocket_service.dart';
import 'package:geeta/view/auth/auth_controllers/auth_controller.dart';
import 'package:geeta/view/products/products_controllers/price_controller.dart';
import 'package:get/get.dart';
import 'package:geeta/core/services/firebase/firebase_auth_service.dart';
import 'package:geeta/core/services/firebase/firestore_service.dart';

class InitialBindings extends Bindings {
  @override
  void dependencies() {
  Get.put(FirebaseAuthService(), permanent: true);
  Get.put(FirestoreService(), permanent: true);
  Get.put(AuthController(), permanent: true);
  Get.put(WebsocketService(), permanent: true);
  Get.lazyPut(() => PriceController(), fenix: true);
  Get.lazyPut(  ()=> SqfliteService());
  Get.lazyPut(  ()=> RootDetectionService());
  
  }
}