import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import '../../../datas/models/report/report_ebpb_model.dart';
import '../../../widgets/component/custom_snackbar.dart';
import '../../approval/services/approval_service.dart';
import '../services/report_api_service.dart';

class ReportDetailEbpbController extends GetxController {
  final ReportApiService _reportService = ReportApiService();
  final ApprovalService _approvalService = ApprovalService();

  String noDoc = '';
  String? namaUnitArg;

  final isLoading = true.obs;
  final isDownloadingPdf = false.obs;
  final detail = Rxn<ReportEbpbDetailModel>();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      noDoc = args['no_doc']?.toString() ?? args['noDoc']?.toString() ?? '';
      namaUnitArg = args['nama_unit']?.toString();
    } else if (args is String) {
      noDoc = args;
    }
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    if (noDoc.isEmpty) {
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    try {
      final result = await _reportService.getEbpbDetail(noDoc);
      detail.value = result;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> downloadAndOpenPdf() async {
    if (isDownloadingPdf.value || noDoc.isEmpty) return;
    isDownloadingPdf.value = true;
    try {
      final path =
          await _approvalService.downloadPdfDocument(noDoc, isEbpb: true);
      if (path != null) {
        CustomSnackbar.showSuccess(
          title: 'PDF Diunduh',
          message: 'Dokumen E-BPB siap dibuka.',
        );
        await Future.delayed(const Duration(milliseconds: 350));
        await OpenFilex.open(path, type: 'application/pdf');
      } else {
        CustomSnackbar.showWarning(
          title: 'Gagal Unduh PDF',
          message: 'Dokumen PDF E-BPB belum tersedia.',
        );
      }
    } finally {
      isDownloadingPdf.value = false;
    }
  }
}
