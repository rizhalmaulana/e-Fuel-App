import 'package:get/get.dart';
import '../controllers/report_detail_ebpb_controller.dart';

class ReportDetailEbpbBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReportDetailEbpbController>(() => ReportDetailEbpbController());
  }
}
