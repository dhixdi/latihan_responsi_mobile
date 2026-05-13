import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/content_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    Get.lazyPut<ContentController>(() => ContentController(), fenix: true);
  }
}