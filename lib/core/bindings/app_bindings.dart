import 'package:get/get.dart';
import '../../data/services/storage_service.dart';
import '../../view_model/expense_view_model.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    // Services stay alive throughout the app lifecycle
    Get.put<StorageService>(StorageService(), permanent: true);
    // Lazy-load ViewModel until needed by the View
    Get.lazyPut<ExpenseViewModel>(() => ExpenseViewModel());
  }
}