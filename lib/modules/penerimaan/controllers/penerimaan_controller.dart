import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:e_fuel/configs/app_colors.dart';
import 'package:e_fuel/helpers/text_convert_helper.dart';
import 'package:e_fuel/modules/fuel/services/fuel_data_service.dart'; // Tambahkan Import Ini
import 'package:e_fuel/modules/master_flow_process/services/flow_process_service.dart';
import 'package:e_fuel/modules/penerimaan/repositories/penerimaan_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../datas/constant/value_key_static.dart';
import '../../../datas/models/penerimaan/penerimaan_sebelum_pengisian/penerimaan_sebelum_model.dart';
import '../../../datas/models/transactions/penerimaan/transaction_model.dart';
import '../../../datas/models/volume_tank_detail/volume_tank_detail_model.dart'; // Import Model
import '../../../datas/models/widgets/penerimaan_step.dart';
import '../../../helpers/calibration_helper.dart';
import '../../../helpers/lotties_helper.dart';
import '../../../helpers/network_error_helper.dart';
import '../../../routes/app_pages.dart';
import '../../../widgets/component/custom_snackbar.dart';
import '../../../widgets/dialog/dialog_flexible.dart';
import '../../auth/services/login_service.dart';
import '../../fuel/services/master_data_service.dart';
import '../helpers/inbound_tank_payload_helper.dart';

class PenerimaanController extends GetxController {
  final LoginService _loginService = Get.find<LoginService>();
  final FlowProcessService _stepService = Get.find<FlowProcessService>();
  final FuelDataService _fuelDataService = Get.find<FuelDataService>();
  final MasterDataService _masterDataService = MasterDataService();

  late PenerimaanRepository _repository;
  RxList<PenerimaanStep> get masterSteps => _stepService.steps;
  RxInt get currentStepId => _stepService.currentStepId;
  RxString get progressTitle => _stepService.currentStepTitle;

  final Map<String, Timer> _debounceTimers = {};
  Map<String, dynamic> administrativeData = {};

  final activeTanks = <VolumeTankDetailModel>[].obs;
  String _currentStorageCode = '';
  String selectedUnitCode = '';

  final isRefreshing = false.obs;
  final lastSyncTime = ''.obs;
  final selectedStorage = 'Pilih Lokasi Storage'.obs;
  final storageLocations = <String>[].obs;
  final isSubmitting = false.obs;

  final totalVolumeIoT = 0.0.obs;
  final tankListIoT = <Map<String, dynamic>>[].obs;

  final totalVolumeManualSnapshot = 0.0.obs;
  final tankListManualSnapshot = <Map<String, dynamic>>[].obs;

  final manualInputControllers =
      <String, Map<String, TextEditingController>>{}.obs;
  final manualTotalVolume = 0.0.obs;
  final headerPageIndex = 0.obs;

  bool _isInjectingApiData = false;

  @override
  void onInit() {
    super.onInit();
    _loadInitialContext();
    _initializeRepository();
    updateLastSyncTime();
  }

  void _initializeRepository() {
    final auth = _loginService.getCurrentAuth();
    if (auth != null) {
      _fuelDataService.openFuelDataBox(auth.user.username);
      _repository = PenerimaanRepository(auth.user.username);
      _initializeData();
      _loadInitialData();
    } else {
      _loginService.initializeSessionFromHive().then((success) {
        if (success) {
          final newAuth = _loginService.getCurrentAuth();
          _repository = PenerimaanRepository(newAuth!.user.username);
          _initializeData();
          _loadInitialData();
        } else {
          Get.offAllNamed(Routes.LOGIN);
        }
      });
    }
  }

  void updateLastSyncTime() {
    final now = DateTime.now();
    lastSyncTime.value = "${TextConvertHelper().getDayName(now.weekday)}, "
        "${DateFormat('dd MMM yyyy').format(now)} "
        "pukul ${DateFormat('HH:mm:ss').format(now)}";
  }

  void _loadInitialContext() {
    final auth = _loginService.getCurrentAuth();
    selectedUnitCode = auth?.currentKodeUnit ?? '';

    if (Get.arguments != null) {
      final args = Get.arguments as Map;

      if (args.containsKey('administrative_data')) {
        administrativeData =
            Map<String, dynamic>.from(args['administrative_data']);
        _currentStorageCode = administrativeData['storage_code'] ?? '';
      }

      if (_currentStorageCode.isEmpty && args.containsKey('storage_code')) {
        _currentStorageCode = args['storage_code'] ?? '';
      }
    }

    if (_currentStorageCode == 'Pilih Lokasi Storage' ||
        _currentStorageCode.isEmpty) {
      debugPrint(
          "⚠️ Storage Code Invalid. Mencoba ambil dari Local Service...");
      _currentStorageCode = _fuelDataService.getLastSelectedStorageCode();
    }

    debugPrint(
        "✅ _loadInitialContext → unit='$selectedUnitCode' storage='$_currentStorageCode'");
  }

  void _initializeData() {
    if (_currentStorageCode.isEmpty) return;

    final cached = _fuelDataService
        .getApiManualTanks()
        .where((t) => t.masterStorage?.kodeStorage == _currentStorageCode)
        .toList();

    if (cached.isNotEmpty) {
      activeTanks.assignAll(cached);
      _initializeInputForms(cached);
      _buildSnapshotFromTanks(cached);
      debugPrint(
          "📦 Cache: ${cached.length} tangki dari '$_currentStorageCode'");
    }
  }

  Future<void> _loadInitialData() async {
    final storages = _repository.getAvailableStorages();
    storageLocations.assignAll(storages);

    // Fallback: jika _currentStorageCode masih kosong, ambil dari last selected storage
    if (_currentStorageCode.isEmpty) {
      final lastStorage = _fuelDataService.getLastSelectedStorage();
      if (lastStorage.isNotEmpty) {
        _currentStorageCode = _getStorageCode(lastStorage);
        selectedStorage.value = lastStorage;
        debugPrint(
            "📀 Fallback ke last selected storage: $_currentStorageCode");
      }
    }

    // Pastikan selectedUnitCode juga terisi
    if (selectedUnitCode.isEmpty) {
      final auth = _loginService.getCurrentAuth();
      selectedUnitCode = auth?.currentKodeUnit ?? '';
      debugPrint("🔄 Ambil unit code dari auth: $selectedUnitCode");
    }

    if (Get.arguments != null && Get.arguments is Map) {
      final args = Get.arguments as Map;
      if (args['is_new_transaction'] == true) {
        if (args.containsKey('administrative_data')) {
          administrativeData =
              Map<String, dynamic>.from(args['administrative_data']);
        }
        final argStorage = administrativeData['storage_code'] as String? ?? '';
        if (argStorage.isNotEmpty) {
          _currentStorageCode = argStorage;
          selectedStorage.value = storageLocations.firstWhere(
            (s) => s.contains(argStorage),
            orElse: () => argStorage,
          );
        }
      }
    } else if (storageLocations.isNotEmpty &&
        selectedStorage.value == 'Pilih Lokasi Storage') {
      selectedStorage.value = storageLocations.first;
    }

    // Pastikan _currentStorageCode terisi jika masih kosong
    if (_currentStorageCode.isEmpty) {
      _currentStorageCode = _getStorageCode(selectedStorage.value);
    }

    debugPrint(
        "🏭 _loadInitialData → storage='$_currentStorageCode' unit='$selectedUnitCode'");

    await _checkAndRestoreDraft();
    await refreshData();
  }

  Future<void> _checkAndRestoreDraft() async {
    final draft = await _repository.getDraft();
    if (draft == null) return;
    if (draft.storageCode != _getStorageCode(selectedStorage.value)) return;
    if (draft.manualTankDetailsJson == null) return;

    try {
      final list = jsonDecode(draft.manualTankDetailsJson!) as List;
      for (final item in list) {
        final String code = (item['tank_code'] as String).replaceAll('_', ' ');
        if (manualInputControllers.containsKey(code)) {
          manualInputControllers[code]?['volume']?.text =
              item['volume_manual'].toString();
          manualInputControllers[code]?['height']?.text =
              item['height_manual'].toString();
        }
      }
      _updateManualTotalVolume();
    } catch (e) {
      debugPrint("Gagal restore draft: $e");
    }
  }

  Future<void> refreshData() async {
    debugPrint(
        "🔄 refreshData() unit='$selectedUnitCode' storage='$_currentStorageCode'");

    if (selectedUnitCode.isEmpty) {
      final auth = _loginService.getCurrentAuth();
      selectedUnitCode = auth?.currentKodeUnit ?? '';
      if (selectedUnitCode.isEmpty) {
        debugPrint("❌ selectedUnitCode masih kosong, tidak bisa refresh.");
        return;
      }
    }
    if (_currentStorageCode.isEmpty) {
      final lastStorage = _fuelDataService.getLastSelectedStorage();
      if (lastStorage.isNotEmpty) {
        _currentStorageCode = _getStorageCode(lastStorage);
        selectedStorage.value = lastStorage;
        debugPrint("📀 refreshData: pakai last storage $_currentStorageCode");
      } else {
        debugPrint("❌ _currentStorageCode kosong, tidak bisa refresh.");
        return;
      }
    }

    isRefreshing.value = true;
    try {
      // Step 1: Ambil master tangki jika belum ada
      if (activeTanks.isEmpty) {
        debugPrint("📡 Fetching master tanks...");
        final masterTanks = await _masterDataService.getTankDetailFromStorage(
          unitId: selectedUnitCode,
          storageId: _currentStorageCode,
        );

        debugPrint("📡 Master tanks diterima: ${masterTanks.length}");

        if (masterTanks.isEmpty) {
          debugPrint(
              "⚠️ Tidak ada master tank untuk storage '$_currentStorageCode'");
          return;
        }

        activeTanks.assignAll(masterTanks);
        _initializeInputForms(masterTanks);
        _buildSnapshotFromTanks(masterTanks);
        await _fuelDataService.saveApiManualTanks(masterTanks);
      }

      // Step 2: Ambil stok sensor IoT terbaru per tangki dari API getLatestStockTanks
      bool success =
          await _fetchAndFillLatestStock(selectedUnitCode, activeTanks);
      _isInjectingApiData = false;

      if (!success) {
        // Sensor mati: pastikan daftar tangki manual tetap tampil
        if (tankListManualSnapshot.isEmpty) {
          _buildSnapshotFromTanks(activeTanks);
        }
        debugPrint("ℹ️ Sensor API tidak aktif → mode manual (iot_tanks = 0)");
      }

      updateLastSyncTime();
    } catch (e) {
      debugPrint("❌ refreshData error: $e");
      _isInjectingApiData = false;
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<bool> _fetchAndFillLatestStock(
    String unitId,
    List<VolumeTankDetailModel> tanks,
  ) async {
    if (tanks.isEmpty) return false;

    final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    bool anyDataFound = false;
    double totalVolume = 0.0;

    final sorted = _sortTanksByCode(
      List<VolumeTankDetailModel>.from(tanks),
      (t) => t.masterSolarTank?.kodeTank ?? '',
    );

    final List<Map<String, dynamic>> iotResults =
        List.filled(sorted.length, <String, dynamic>{});
    final List<Map<String, dynamic>> snapshotResults =
        List.filled(sorted.length, <String, dynamic>{});

    _isInjectingApiData = true;

    await Future.wait(sorted.asMap().entries.map((entry) async {
      final int idx = entry.key;
      final VolumeTankDetailModel tank = entry.value;

      final String tankCode = tank.masterSolarTank?.kodeTank ?? '';
      final String formattedKey = tankCode.replaceAll('_', ' ');
      final int capacity = tank.capacity;

      double volIot = 0.0;
      double heightIot = 0.0;

      if (tankCode.isNotEmpty) {
        try {
          final stockData = await _repository.fetchLatestTankStock(
            unitId: unitId,
            tankCode: tankCode,
            dateLog: today,
          );
          if (stockData != null) {
            anyDataFound = true;
            final parsed = InboundTankPayloadHelper.parseSensorVolumeAndHeight(
              stockData,
              capacity: capacity,
            );
            volIot = parsed.volume;
            heightIot = parsed.height;
          }
        } catch (e) {
          debugPrint("⚠️ Gagal ambil sensor IoT tangki $tankCode: $e");
        }
      }

      iotResults[idx] = {
        'code': formattedKey,
        'volume': volIot,
        'height': heightIot,
        'capacity': capacity,
      };

      snapshotResults[idx] = {
        'code': formattedKey,
        'volume': tank.volume,
        'height': tank.height,
        'capacity': capacity,
      };

      // Input manual tetap terpisah dari IoT (jangan menimpa input user yang sudah diisi).
      if (manualInputControllers.containsKey(formattedKey)) {
        final ctrls = manualInputControllers[formattedKey]!;
        if (ctrls['volume']!.text.trim().isEmpty) {
          _silentSetText(ctrls['volume']!, '0');
        }
        if (ctrls['height']!.text.trim().isEmpty) {
          _silentSetText(ctrls['height']!, '0');
        }
      }
    }));

    _isInjectingApiData = false;

    final validIotResults = iotResults.where((e) => e.isNotEmpty).toList();
    for (final r in validIotResults) {
      totalVolume += (r['volume'] as num).toDouble();
    }

    totalVolumeIoT.value = totalVolume;
    tankListIoT.assignAll(validIotResults);
    if (tankListManualSnapshot.isEmpty) {
      tankListManualSnapshot
          .assignAll(snapshotResults.where((e) => e.isNotEmpty).toList());
    }
    _updateManualTotalVolume();

    debugPrint(
        "✅ Fetch sensor IoT sebelum selesai: found=$anyDataFound totalIoT=$totalVolume tank=${validIotResults.length}");
    return anyDataFound;
  }

  void _buildSnapshotFromTanks(List<VolumeTankDetailModel> tanks) {
    final sorted = _sortTanksByCode(
      List<VolumeTankDetailModel>.from(tanks),
      (t) => t.masterSolarTank?.kodeTank ?? '',
    );

    tankListManualSnapshot.assignAll(sorted
        .map((t) => {
              'code': (t.masterSolarTank?.kodeTank ?? '').replaceAll('_', ' '),
              'volume': t.volume,
              'height': t.height,
              'capacity': t.capacity,
            })
        .toList());

    _updateManualTotalVolume();
  }

  void _initializeInputForms(List<VolumeTankDetailModel> tanks) {
    final sorted = _sortTanksByCode(
      List<VolumeTankDetailModel>.from(tanks),
      (t) => t.masterSolarTank?.kodeTank ?? '',
    );

    for (final tank in sorted) {
      final String tankCode = tank.masterSolarTank?.kodeTank ?? '';
      final String key = tankCode.replaceAll('_', ' ');
      final int cap = tank.capacity;

      if (!manualInputControllers.containsKey(key)) {
        final volCtrl = TextEditingController(text: '0');
        final heightCtrl = TextEditingController(text: '0');

        volCtrl.addListener(() {
          _updateManualTotalVolume();
        });

        heightCtrl.addListener(() {
          if (!_isInjectingApiData) {
            _onHeightInputChanged(key, heightCtrl.text, volCtrl, cap);
          }
        });

        manualInputControllers[key] = {'volume': volCtrl, 'height': heightCtrl};
      }
    }
    _updateManualTotalVolume();
  }

  void _onHeightInputChanged(
    String key,
    String heightText,
    TextEditingController volCtrl,
    int capacity,
  ) {
    _debounceTimers[key]?.cancel();
    _debounceTimers[key] = Timer(const Duration(milliseconds: 800), () async {
      final String clean = heightText.replaceAll('.', '').replaceAll(',', '.');
      if (clean.isEmpty) {
        _silentSetText(volCtrl, '');
        _updateManualTotalVolume();
        return;
      }

      final double? mm = double.tryParse(clean);
      if (mm == null || mm < 0) return;

      try {
        double liter = 0.0;

        if (mm > 0) {
          double? calculatedLiter =
              await _repository.getLiterFromCalibration(capacity, mm);
          calculatedLiter ??=
              CalibrationHelper.getVolumeByHeight(capacity, mm.toInt());
          liter = calculatedLiter;
        }

        if (liter >= 0) {
          _silentSetText(volCtrl, TextConvertHelper().formatNumber(liter));
          debugPrint(
              "📐 Kalibrasi '$key': ${mm.toInt()} mm → ${liter.toStringAsFixed(1)} L");

          final int idx =
              tankListManualSnapshot.indexWhere((t) => t['code'] == key);
          if (idx != -1) {
            final updated =
                Map<String, dynamic>.from(tankListManualSnapshot[idx]);
            updated['volume'] = liter;
            updated['height'] = mm;
            tankListManualSnapshot[idx] = updated;
          }
        }
      } catch (e) {
        debugPrint("⚠️ Kalibrasi error '$key': $e");
      }
      _updateManualTotalVolume();
    });
  }

  bool _validateInputs() {
    if (selectedStorage.value.isEmpty ||
        selectedStorage.value == 'Pilih Storage' ||
        selectedStorage.value == 'Pilih Lokasi Storage') {
      DialogFlexible.showInfo(
        title: "Data Belum Lengkap",
        message: "Pilih lokasi Storage terlebih dahulu.",
        color: AppColors.primary,
        icon: Icons.warning_amber_rounded,
      );
      return false;
    }

    for (final tank in tankListManualSnapshot) {
      final String tankCode = tank['code']!;

      final ctrls = manualInputControllers[tankCode];
      if (ctrls == null) continue;

      final String h = ctrls['height']!.text.trim();
      if (h.isEmpty) {
        DialogFlexible.showInfo(
          title: "Data Belum Lengkap",
          message: "Tinggi tangki $tankCode wajib diisi.",
          color: AppColors.primary,
          icon: Icons.warning_amber_rounded,
        );
        return false;
      }
    }
    return true;
  }

  Future<void> validateAndProceed() async {
    if (isSubmitting.value) return;
    if (!_validateInputs()) return;

    isSubmitting.value = true;
    try {
      final result = await DialogFlexible.confirmAndRun<Map<String, dynamic>>(
        logo: LottiesHelper().getLottieConfirmation(),
        title: "Konfirmasi Sounding Stok",
        message: "Apakah Sounding Stok Solar (Manual) sudah sesuai?",
        primaryColor: AppColors.primary,
        cancelText: "Batal",
        confirmText: "Submit",
        loadingTitle: "Mengirim Data...",
        loadingSubtitle: "Mohon tunggu sebentar",
        errorTitle: "Gagal Submit",
        onConfirm: _executeSubmitFinalTransaction,
      );

      if (result.succeeded && result.data != null) {
        Get.offNamed(Routes.PENGISIAN_SOLAR, arguments: result.data);
        CustomSnackbar.showSuccess(
          title: "Berhasil",
          message: "Data sounding penerimaan berhasil disimpan.",
        );
      }
    } finally {
      isSubmitting.value = false;
    }
  }

  void _updateManualTotalVolume() {
    double total = 0;
    manualInputControllers.forEach((_, ctrls) {
      final String v =
          ctrls['volume']!.text.replaceAll('.', '').replaceAll(',', '.');
      total += double.tryParse(v) ?? 0;
    });
    manualTotalVolume.value = total;
  }

  Future<Map<String, dynamic>> _executeSubmitFinalTransaction() async {
    final auth = _loginService.getCurrentAuth();
    if (auth == null) throw "Sesi user berakhir.";

      // Pastikan sensor IoT terbaru sudah diambil sebelum submit jika tankListIoT belum terisi
      if (tankListIoT.isEmpty &&
          activeTanks.isNotEmpty &&
          selectedUnitCode.isNotEmpty) {
        await _fetchAndFillLatestStock(selectedUnitCode, activeTanks);
      }

      List<Map<String, dynamic>> manualData = [];
      List<Map<String, dynamic>> iotData = [];
      List<InboundTankSnapshotInput> tankSnapshots = [];

      for (final tank in tankListManualSnapshot) {
        final String code = tank['code']!;
        final ctrls = manualInputControllers[code];

        double volIot = 0.0;
        double hIot = 0.0;
        try {
          final iot = tankListIoT.firstWhere((x) => x['code'] == code);
          volIot = (iot['volume'] as num?)?.toDouble() ?? 0.0;
          hIot = (iot['height'] as num?)?.toDouble() ?? 0.0;
        } catch (_) {}

        double volManual = 0.0;
        double hManual = 0.0;
        if (ctrls != null) {
          volManual = double.tryParse(
                  ctrls['volume']!.text.replaceAll('.', '').replaceAll(',', '.')) ??
              0.0;
          hManual = double.tryParse(
                  ctrls['height']!.text.replaceAll('.', '').replaceAll(',', '.')) ??
              0.0;
          manualData.add({
            'tank_code': code.replaceAll(' ', '_'),
            'volume_manual': volManual,
            'height_manual': hManual,
          });
        }

        iotData.add({
          'tank_code': code.replaceAll(' ', '_'),
          'volume_iot': volIot,
          'height_iot': hIot,
        });

        tankSnapshots.add(InboundTankSnapshotInput(
          kodeTank: code,
          manualVolume: volManual,
          manualHeight: hManual,
          iotVolume: volIot,
          iotHeight: hIot,
        ));
      }

      final String rawStorage = selectedStorage.value;
      final String finalStorageCode = _getStorageCode(rawStorage);
      final adminData = administrativeData;

      final Map<String, dynamic> formMap = {
        'doc_type_code': ValueKeyStatic.CODE_TRANSACTION_PENERIMAAN,
        'kode_unit': auth.currentKodeUnit ?? "",
        'storage_code': finalStorageCode,
        'purch_no': adminData['purch_no'],
        'vendor_spb': adminData['vendor_spb'],
        'input_type': "M",
        'volume_vendor': adminData['volume_vendor'] ?? 0,
        'density_vendor': adminData['density_vendor'],
        'temp_vendor': adminData['temp_vendor'],
        'nopol_vendor': adminData['nopol_vendor'],
        'supir_vendor': adminData['supir_vendor'],
        'kapasitas_vendor': adminData['kapasitas_vendor'],
        'long': adminData['long'] ?? 0,
        'lat': adminData['lat'] ?? 0,
        'segel_kondisi': adminData['segel_kondisi'],
        'tangki_peka': adminData['tangki_peka'],
        'segel_tangki_bawah': adminData['segel_tangki_bawah'],
        'segel_tangki_atas': adminData['segel_tangki_atas'],
        'terra_vendor': adminData['terra_vendor'],
        'terra_check': adminData['terra_check'],
        'terra_var': adminData['terra_var'],
        'selisih_vol_tera': adminData['selisih_vol_tera'] ?? 0,
        'date_inbound': adminData['date_inbound'] ??
            DateFormat('yyyy-MM-dd').format(DateTime.now()),
        'dtime_before':
            adminData['dtime_before'] ?? DateTime.now().toIso8601String(),
        'volume_terkini_liter': 0,
      };

      final List<File?> files = [
        adminData['path_foto_doc'] != null
            ? File(adminData['path_foto_doc'])
            : null,
        adminData['path_foto_depan'] != null
            ? File(adminData['path_foto_depan'])
            : null,
        adminData['path_foto_samping'] != null
            ? File(adminData['path_foto_samping'])
            : null,
      ];

      final response = await _repository.submitTransaction(formMap, files);
      final String noBast = response['no_doc'] ?? "-";

      // ---------------------------------------------------------
      // HIT API_CREATE_INBOUND_TANK (SEBELUM SOUNDING: after_sounding = false)
      // ---------------------------------------------------------
      final Map<String, dynamic> inboundTankPayload =
          InboundTankPayloadHelper.buildBeforePayload(
        noDoc: noBast,
        noPo: adminData['purch_no'],
        tanks: tankSnapshots,
      );

      try {
        debugPrint("Payload Sebelum Sounding: $inboundTankPayload");

        await _repository.createInboundTank(inboundTankPayload);
        debugPrint("✅ API_CREATE_INBOUND_TANK berhasil di-hit.");
      } catch (e) {
        debugPrint("⚠️ Gagal hit API_CREATE_INBOUND_TANK: $e");
      }
      // ---------------------------------------------------------

      final dataSebelum = PenerimaanSebelumModel(
        docTypeCode: formMap['doc_type_code'],
        kodeUnit: formMap['kode_unit'],
        storageCode: rawStorage,
        purchNo: formMap['purch_no'],
        vendorSpb: formMap['vendor_spb'],
        volumeVendor:
            TextConvertHelper().parseToDouble(formMap['volume_vendor']),
        densityVendor:
            TextConvertHelper().parseToDouble(formMap['density_vendor']),
        tempVendor: TextConvertHelper().parseToDouble(formMap['temp_vendor']),
        nopolVendor: formMap['nopol_vendor'],
        supirVendor: formMap['supir_vendor'],
        kapasitasVendor:
            TextConvertHelper().parseToDouble(formMap['kapasitas_vendor']),
        terraVendor: TextConvertHelper().parseToDouble(formMap['terra_vendor']),
        terraCheck: TextConvertHelper().parseToDouble(formMap['terra_check']),
        terraVar: TextConvertHelper().parseToDouble(formMap['terra_var']),
        selisihVolumeTerra:
            TextConvertHelper().parseToDouble(formMap['selisih_vol_tera']),
        segelKondisi: formMap['segel_kondisi'],
        tangkiPeka: formMap['tangki_peka'],
        segelTangkiAtas: formMap['segel_tangki_atas'],
        segelTangkiBawah: formMap['segel_tangki_bawah'],
        dateInbound: formMap['date_inbound'],
        manualTankDetailsJson: jsonEncode(manualData),
        iotTankDetailsJson: jsonEncode(iotData),
        pathFotoDoc: adminData['path_foto_doc'],
        pathFotoDepan: adminData['path_foto_depan'],
        pathFotoSamping: adminData['path_foto_samping'],
        userName: auth.user.username,
      );

      final trx = TransactionModel(
        noBast: noBast,
        dateCreated: DateTime.now().toIso8601String(),
        status: 'pengisian_solar',
        dataSebelum: dataSebelum,
      );

      await _repository.saveLocalTransaction(trx);
      await _repository.updateLocalTransactionDetails(
          noBast, manualData, iotData);
      await _repository.deleteDraft();

      return {
        'noBast': noBast,
        'noPO': adminData['purch_no'],
        'noPolisi': adminData['nopol_vendor'],
        'manual_json_backup': jsonEncode(manualData),
        'iot_json_backup': jsonEncode(iotData),
        'tanggal': adminData['date_inbound'],
        'waktu_sounding':
            DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'status': 'pengisian_solar',
        'storage_code': finalStorageCode,
      };
  }

  String _getStorageCode(String full) {
    final parts = full.split(' - ');
    return parts.length > 1 ? parts.last.trim() : full.trim();
  }

  List<T> _sortTanksByCode<T>(List<T> tanks, String Function(T) getCode) {
    return List.from(tanks)
      ..sort((a, b) {
        final int na =
            int.tryParse(getCode(a).replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        final int nb =
            int.tryParse(getCode(b).replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        return na.compareTo(nb);
      });
  }

  /// Set teks controller tanpa memicu listener (cegah loop kalibrasi)
  void _silentSetText(TextEditingController ctrl, String value) {
    if (ctrl.text == value) return;
    ctrl.removeListener(_updateManualTotalVolume);
    ctrl.text = value;
    ctrl.selection =
        TextSelection.fromPosition(TextPosition(offset: value.length));
    ctrl.addListener(_updateManualTotalVolume);
  }

  double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  @override
  void onClose() {
    _debounceTimers.forEach((_, t) => t.cancel());
    manualInputControllers.forEach((_, ctrls) {
      ctrls['volume']?.dispose();
      ctrls['height']?.dispose();
    });
    super.onClose();
  }
}
