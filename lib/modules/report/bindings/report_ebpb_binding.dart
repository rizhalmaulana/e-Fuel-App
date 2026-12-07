import 'package:get/get.dart';
import '../controllers/report_ebpb_controller.dart';

class ReportEbpbBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReportEbpbController>(() => ReportEbpbController());
  }
}
