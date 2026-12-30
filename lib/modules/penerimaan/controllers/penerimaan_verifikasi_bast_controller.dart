import 'dart:async';
import 'dart:io';

import 'package:e_fuel/configs/app_lotties.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../widgets/component/custom_snackbar.dart';
import 'package:lottie/lottie.dart';
import 'package:signature/signature.dart';

import '../../../configs/app_colors.dart';
import '../../../datas/models/approval/konfigurasi_approval_model.dart';
import '../../../datas/models/filling/filling_model.dart';
import '../../../datas/models/transactions/penerimaan/transaction_model.dart';
import '../../../helpers/connectivity_helper.dart';
import '../../../helpers/network_error_helper.dart';
import '../../../helpers/text_convert_helper.dart';
import '../../../routes/app_pages.dart';
import '../../../widgets/dialog/dialog_flexible.dart';
import '../../auth/services/login_service.dart';
import '../helpers/inbound_tank_payload_helper.dart';
import '../repositories/penerimaan_verifikasi_bast_repository.dart';

class PenerimaanVerifikasiBastController extends GetxController {
  final LoginService _loginService = Get.find<LoginService>();

  late PenerimaanVerifikasiBastRepository _repository;

  final fillingDataList = <FillingModel>[].obs;
  final Rx<TransactionModel?> currentTransaction = Rx<TransactionModel?>(null);

  // UI Header
  final totalVolumeDisplay = 0.0.obs;
  final totalVolumeReceived = 0.0.obs;
  final tankListDisplay = <Map<String, String>>[].obs;
  final selectedStorage = "".obs;
  final activeNoBast = "".obs;
  final activeNoPO = "".obs;
  final isSensorApiActive = false.obs;

  final pageController = PageController();
  final currentPage = 0.obs;

  // Form Controllers
  final volumePengirimController = TextEditingController();
  final volumeKebunController = TextEditingController();
  final volumeTangkiSolarPengirimController = TextEditingController();
  final varianController = TextEditingController();

  final catatanGudangController = TextEditingController();
  final signatureGudangController = SignatureController(
    penStrokeWidth: 3, penColor: AppColors.darkText, exportBackgroundColor: AppColors.white,
  );

  final signaturePartnerController = SignatureController(
    penStrokeWidth: 3, penColor: AppColors.darkText, exportBackgroundColor: AppColors.white,
  );

  final securityNameController = TextEditingController();
  final signatureSecurityController = SignatureController(
    penStrokeWidth: 3, penColor: AppColors.darkText, exportBackgroundColor: AppColors.white,
  );

  @override
  void onInit() {
    super.onInit();
    _initializeRepository();
    _loadTransactionContext();
  }

  void _initializeRepository() {
    final auth = _loginService.getCurrentAuth();
    if (auth != null) {
      _repository = PenerimaanVerifikasiBastRepository(auth.user.username);
    } else {
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  // Load Data Sebelumnya pada Halaman Sebelumnya
  Future<void> _loadTransactionContext() async {
    final args = Get.arguments;
    if (args != null && args is Map) {
      // STORAGE CODE LANGSUNG DARI ARGUMEN
      final argStorage = args['storageCode'] ?? args['storage_code'];
      if (argStorage != null && argStorage.toString().isNotEmpty) {
        selectedStorage.value = argStorage.toString();
      }

      // NOMOR BAST, NOMOR PO & LOAD FULL DATA TRANSAKSI
      // Jangan mensyaratkan args['noPO'] != null karena saat resume dari draft/notifikasi
      // argumen bisa hanya mengirim noBast, sedangkan noPO tersedia di Hive (dataSebelum.purchNo).
      final argNoBast = args['noBast']?.toString() ?? '';
      final argNoPO = args['noPO']?.toString() ?? '';
      if (argNoBast.isNotEmpty) {
        activeNoBast.value = argNoBast;
        if (argNoPO.isNotEmpty) {
          activeNoPO.value = argNoPO;
        }
        await _loadFullTransactionData(activeNoBast.value);
      }

      // DATA TANGKI
      if (args['filling_models'] != null) {
        List<FillingModel> data = args['filling_models'] as List<FillingModel>;
        if (data.isNotEmpty) {
          fillingDataList.assignAll(data);
          _calculateHeaderData(data);
        } else {
          await _reconstructFillingDataFromDraft();
        }
      } else {
        await _reconstructFillingDataFromDraft();
      }
    }
  }

  double _lookupTankValue(Map<String, double> map, String tankCode) {
    final withUnderscore = tankCode.trim().replaceAll(' ', '_');
    final withSpace = tankCode.trim().replaceAll('_', ' ');
    return map[tankCode] ??
        map[withUnderscore] ??
        map[withSpace] ??
        0.0;
  }

  Future<void> _reconstructFillingDataFromDraft() async {
    if (currentTransaction.value == null) return;

    final trx = currentTransaction.value!;
    final detailSebelum = trx.dataSebelum;

    if (detailSebelum == null) return;

    try {
      Map<String, double> volBeforeMap = _repository.parseDetailJson(detailSebelum.manualTankDetailsJson, 'volume_manual', 'height_manual');
      Map<String, double> heightBeforeMap = _repository.parseDetailJsonHeight(detailSebelum.manualTankDetailsJson, 'height_manual');
      Map<String, double> volBeforeIoTMap = _repository.parseDetailJson(detailSebelum.iotTankDetailsJson, 'volume_iot', 'height_iot');
      Map<String, double> heightBeforeIoTMap = _repository.parseDetailJsonHeight(detailSebelum.iotTankDetailsJson, 'height_iot');

      final draftSesudah = await _repository.getDraftSesudah(activeNoBast.value);

      if (draftSesudah == null || draftSesudah.isEmpty) return;

      List<FillingModel> restoredList = [];

      draftSesudah.forEach((tankCodeRaw, values) {
        String tankCode = tankCodeRaw.toString();
        double volAfter = 0.0;
        double hAfter = 0.0;
        double? volIoTAfterDraft;
        double? hIoTAfterDraft;

        if (values is Map) {
          volAfter = double.tryParse(TextConvertHelper().cleanNumber((values['volume'] ?? '0').toString())) ?? 0.0;
          hAfter = double.tryParse(TextConvertHelper().cleanNumber((values['height'] ?? '0').toString())) ?? 0.0;
          if (values.containsKey('iot_volume')) {
            volIoTAfterDraft = InboundTankPayloadHelper.toDouble(values['iot_volume']);
          }
          if (values.containsKey('iot_height')) {
            hIoTAfterDraft = InboundTankPayloadHelper.toDouble(values['iot_height']);
          }
        }

        double volBefore = _lookupTankValue(volBeforeMap, tankCode);
        double hBefore = _lookupTankValue(heightBeforeMap, tankCode);
        double volIoTBefore = _lookupTankValue(volBeforeIoTMap, tankCode);
        double hIoTBefore = _lookupTankValue(heightBeforeIoTMap, tankCode);
        double volIoTAfter = volIoTAfterDraft ?? volIoTBefore;
        double hIoTAfter = hIoTAfterDraft ?? hIoTBefore;

        restoredList.add(FillingModel(
            transactionId: activeNoBast.value,
            storageCode: detailSebelum.storageCode ?? "",
            tankCode: tankCode,
            timestamp: DateTime.now().toIso8601String(),

            volumeBefore: volBefore,
            heightBefore: hBefore,
            volumeAfter: volAfter,
            heightAfter: hAfter,
            volumeVariant: volAfter - volBefore,
            heightVariant: hAfter - hBefore,

            volumeBeforeIoT: volIoTBefore,
            heightBeforeIoT: hIoTBefore,
            volumeAfterIoT: volIoTAfter,
            heightAfterIoT: hIoTAfter,
            volumeVariantIoT: volIoTAfter - volIoTBefore,
            heightVariantIoT: hIoTAfter - hIoTBefore,
            inputType: 'M',
        ));
      });

      fillingDataList.assignAll(restoredList);
      _calculateHeaderData(restoredList);

    } catch (e) {
      CustomSnackbar.show(
        title: "Error Data",
        message: "Gagal memulihkan data pengukuran: $e",
        backgroundColor: AppColors.error,
        textColor: AppColors.white,
      );
    }
  }

  Future<void> _loadFullTransactionData(String noBast) async {
    final trx = await _repository.getTransaction(noBast);

    if (trx != null) {
      currentTransaction.value = trx;
      final detail = trx.dataSebelum;
      if (detail != null) {
        if (activeNoPO.value.isEmpty && detail.purchNo != null && detail.purchNo!.isNotEmpty) {
          activeNoPO.value = detail.purchNo!;
        }
        if (detail.storageCode != null && detail.storageCode!.isNotEmpty) {
          selectedStorage.value = detail.storageCode!;
        }

        if (detail.volumeVendor != null) {
          volumePengirimController.text = TextConvertHelper().formatNumber(detail.volumeVendor!);
          double jmlLtr = detail.volumeVendor ?? 0.0;
          double selisihTera = detail.selisihVolumeTerra ?? 0.0;
          volumeTangkiSolarPengirimController.text = TextConvertHelper().formatNumber(jmlLtr - selisihTera);
          hitungVarian(); // Trigger perhitungan varian awal
        }
      }
    }
  }

  void _calculateHeaderData(List<FillingModel> data) {
    double tempTotalAfter = 0.0;
    double tempTotalReceived = 0.0;
    List<Map<String, String>> tempList = [];

    for (var item in data) {
      tempTotalAfter += item.volumeAfter;
      tempTotalReceived += item.volumeVariant;

      tempList.add({
        'code': item.tankCode.replaceAll('_', ' '),
        'volume': "${TextConvertHelper().formatNumber(item.volumeAfter)} L",
        'height': "${TextConvertHelper().formatNumber(item.heightAfter)} mm",
      });

      if (selectedStorage.value.isEmpty && item.storageCode.isNotEmpty) {
        selectedStorage.value = item.storageCode;
      }
    }

    totalVolumeDisplay.value = tempTotalAfter;
    totalVolumeReceived.value = tempTotalReceived;
    tankListDisplay.assignAll(tempList);

    volumeKebunController.text = TextConvertHelper().formatNumber(tempTotalReceived);
    hitungVarian();
  }

  void hitungVarian() {
    double pengirim = double.tryParse(volumeTangkiSolarPengirimController.text.replaceAll('.', '').replaceAll(',', '.')) ?? 0;
    double kebun = double.tryParse(volumeKebunController.text.replaceAll('.', '').replaceAll(',', '.')) ?? 0;

    // Varian (Volume Selisih Solar) = Diterima Kebun - Volume Tangki Solar Pengirim
    double varian = kebun - pengirim;
    varianController.text = TextConvertHelper().formatNumber(varian);
  }

  void nextPage() {
    if (!_validateCurrentPage()) return;
    if (currentPage.value < 3) {
      pageController.nextPage(duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    } else {
      submitBast();
    }
  }

  void previousPage() {
    if (currentPage.value > 0) {
      pageController.previousPage(duration: const Duration(milliseconds: 500), curve: Curves.easeIn);
    } else {
      Get.back();
    }
  }

  void onPageChanged(int index) { currentPage.value = index; }

  bool _isSubmitting = false;

  bool _validateCurrentPage() {
    if (currentPage.value == 0) return _validateStepPengukuran();
    if (currentPage.value == 2) return _validateStepGudang();
    if (currentPage.value == 3) return _validateStepPartner();
    return true;
  }

  bool _failValidation(String title, String message) {
    DialogFlexible.showInfo(
      title: title,
      message: message,
      color: AppColors.primary,
      icon: Icons.warning_amber_rounded,
    );
    return false;
  }

  bool _validateStepPengukuran() {
    if (volumePengirimController.text.trim().isEmpty) {
      return _failValidation("Data Belum Lengkap", "Volume Pengirim wajib diisi.");
    }

    double volDiterima = double.tryParse(
            volumeKebunController.text.replaceAll('.', '').replaceAll(',', '.')) ??
        0;
    if (volDiterima <= 0) {
      return _failValidation("Data Tidak Valid", "Volume Solar Diterima harus lebih dari 0.");
    }
    return true;
  }

  bool _validateStepGudang() {
    if (signatureGudangController.isEmpty) {
      return _failValidation("Tanda Tangan Kosong", "Lengkapi tanda tangan Bagian Gudang.");
    }
    return true;
  }

  bool _validateStepPartner() {
    if (signaturePartnerController.isEmpty) {
      return _failValidation("Tanda Tangan Kosong", "Lengkapi tanda tangan Supir / Partner.");
    }

    if (signatureSecurityController.isEmpty) {
      return _failValidation("Tanda Tangan Kosong", "Lengkapi tanda tangan Security.");
    }
    return true;
  }

  Future<void> submitBast() async {
    if (_isSubmitting) return;
    if (!await ConnectivityHelper.validateNetwork(
      title: 'Tidak Ada Jaringan',
      message:
          'Gagal memproses verifikasi BAST karena tidak ada koneksi internet. Pastikan jaringan Anda aktif, lalu coba lagi.',
    )) {
      return;
    }

    _isSubmitting = true;
    try {
      final result = await DialogFlexible.confirmAndRun<void>(
        logo: Lottie.asset(AppLotties.confirmation, width: 150, height: 150),
        title: "Konfirmasi Submit",
        message: "Apakah Anda yakin data dan tanda tangan sudah benar?",
        primaryColor: AppColors.primary,
        cancelText: "Cek Lagi",
        confirmText: "Ya, Submit",
        loadingTitle: "Memproses Verifikasi...",
        loadingSubtitle: "Mohon tunggu sebentar",
        errorTitle: "Gagal Memproses",
        onConfirm: _executeProcessSubmit,
      );

      if (result.succeeded) {
        Get.offAllNamed(Routes.HOME);
        CustomSnackbar.showSuccess(
          title: "Verifikasi BAST Berhasil",
          message: "Dokumen berhasil disetujui dan diteruskan.",
        );
      }
    } finally {
      _isSubmitting = false;
    }
  }

  Future<void> _executeProcessSubmit() async {
    final auth = _loginService.getCurrentAuth();
    final currentTx = currentTransaction.value;
    if (auth == null || currentTx == null) throw "Data tidak valid.";

    // Validate Approval Config
    File? fileGudang = await _repository.saveSignatureToFile(signatureGudangController, "ttd_gudang_${activeNoBast.value}.png");
    File? filePartner = await _repository.saveSignatureToFile(signaturePartnerController, "ttd_partner_${activeNoBast.value}.png");
    File? fileSecurity = await _repository.saveSignatureToFile(signatureSecurityController, "ttd_security_${activeNoBast.value}.png");

    if (fileGudang == null || filePartner == null || fileSecurity == null) throw "Gagal menyimpan Tanda Tangan.";

    if (auth.user.otorisasi.isEmpty) {
      throw "Akun Anda tidak memiliki otorisasi approval.";
    }

    String userLevel = auth.user.otorisasi.first;
    String kodeUnit = currentTransaction.value?.dataSebelum?.kodeUnit ?? "";
    String docType = currentTransaction.value?.dataSebelum?.docTypeCode ?? "FIN";

    // Validate Approval Config
    List<KonfigurasiApprovalModel> configList = await _repository.getKonfigurasiApproval(
      transactionType: docType, kodeUnit: kodeUnit, statusActive: true,
    );

    KonfigurasiApprovalModel myConfig = configList.firstWhere(
          (config) => config.levelApproval == userLevel,
      orElse: () => throw "Akun ($userLevel) tidak memiliki akses approval.",
    );

    // Prepare Payload (SETELAH SOUNDING: after_sounding = true + iot_tanks)
    final Map<String, dynamic> inboundTankPayload =
        InboundTankPayloadHelper.buildAfterPayload(
      noDoc: activeNoBast.value,
      noPo: activeNoPO.value,
      fillingDataList: fillingDataList,
    );

    debugPrint("Payload Setelah Sounding: $inboundTankPayload");

    // Submit Inbound Tank
    await _repository.createInboundTank(inboundTankPayload);

    // Create Approval
    try {
      await _repository.createTransactionApproval(
        noDoc: activeNoBast.value, kodeUnit: kodeUnit, transactionType: docType,
      );
    } catch (e) { print("Warning create approval: $e"); }

    // Update Status & Upload Sign
    await _repository.updateStatusTransactionApproval(
      noDoc: activeNoBast.value,
      levelApproval: myConfig.levelApproval ?? "1",
      statusApprove: "APPROVED",
      catatan: catatanGudangController.text.isEmpty ? "Verifikasi BAST Selesai" : catatanGudangController.text,
      isSign: true, isPartnerSign: true,
    );

    await _repository.uploadSignatureTransactionApproval(
      noDoc: activeNoBast.value,
      levelApproval: myConfig.levelApproval ?? "1",
      imageSign1: fileGudang, imageSign2: filePartner,
    );

    // Post Data for Security, and signature
    await _repository.uploadSignatureSecurity(
      noDoc: activeNoBast.value,
      imageSign3: fileSecurity,
      securityName: securityNameController.text.isEmpty ? "Security" : securityNameController.text,
    );

    // Save Local & Update Status Local
    for (var item in fillingDataList) {
      await _repository.saveManualTankInput(tankCode: item.tankCode, volume: item.volumeAfter, height: item.heightAfter);
    }

    await _repository.updateLocalTransactionStatus(
      activeNoBast.value,
      'approval_kasie',
      levelApproval: myConfig.levelApproval,
      stepApproval: myConfig.stepApproval,
    );
  }

  @override
  void onClose() {
    volumePengirimController.dispose(); volumeKebunController.dispose();
    volumeTangkiSolarPengirimController.dispose(); varianController.dispose(); catatanGudangController.dispose(); securityNameController.dispose();
    signatureGudangController.dispose(); signatureSecurityController.dispose();
    signaturePartnerController.dispose();pageController.dispose();
    super.onClose();
  }
}