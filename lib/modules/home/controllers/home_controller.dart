import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:e_fuel/helpers/lotties_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../configs/app_colors.dart';
import '../../../configs/app_icons.dart';
import '../../../datas/models/auth/auth_response_model.dart';
import '../../../datas/models/inbound/inbound_model.dart';
import '../../../datas/models/master_storage/master_storage_model.dart';
import '../../../datas/models/user/user_model.dart';
import '../../../datas/models/volume_tank_detail/volume_tank_detail_model.dart';
import '../../../helpers/connectivity_helper.dart';
import '../../../helpers/network_error_helper.dart';
import '../../../helpers/text_convert_helper.dart';
import '../../../routes/app_pages.dart';

// Services
import 'package:e_fuel/modules/auth/services/login_service.dart';
import 'package:e_fuel/modules/fuel/services/fuel_data_service.dart';
import '../../../widgets/component/custom_snackbar.dart';
import '../../../widgets/dialog/dialog_flexible.dart';
import '../../../widgets/dialog/dialog_on_development.dart';
import '../../approval/services/approval_service.dart';
import '../../fuel/services/fuel_sensor_service.dart';
import '../../fuel/services/master_data_service.dart';
import '../../notifications/services/notification_service.dart';
import '../../transactions/outstanding_service.dart';
import '../../../datas/models/transactions/penerimaan/transaction_model.dart';
import '../../../datas/models/transactions/pengeluaran/transaction_pengeluaran_model.dart';
import '../../transactions/pengeluaran/services/pengeluaran_api_service.dart';

// Models
import 'package:e_fuel/datas/models/unit_to_storage/unit_to_storage_model.dart';
import '../services/home_service.dart';

class HomeController extends GetxController {
  final LoginService _loginService = Get.find<LoginService>();
  final FuelDataService _fuelDataService = Get.find<FuelDataService>();
  final FuelSensorService _sensorService = Get.find<FuelSensorService>();
  final NotificationService _notificationService = Get.find<NotificationService>();
  final MasterDataService _masterDataService = MasterDataService();
  final ApprovalService _approvalService = ApprovalService();
  final HomeService _homeService = Get.put(HomeService(), permanent: true);
  StreamSubscription? _connectivitySubscription;

  // Data User
  final userName = 'User'.obs;
  final userAddress = 'E000 - Unknown Estate'.obs;
  final unitTitle = 'FLE'.obs;
  final greeting = 'Selamat Datang di Aplikasi e-Fuel'.obs;
  final profileInitials = 'UU'.obs;
  final selectedApprovalFilter = 'Semua'.obs;

  final isApprover = false.obs;
  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final refreshStatusText = 'Memperbarui data...'.obs;
  final isTankDetailExpanded = false.obs;

  // Menu List dan Unit List (Reactive)
  final selectedMenuCategory = 0.obs;
  final menuList = <Map<String, dynamic>>[].obs;
  final availableUnits = <Map<String, dynamic>>[].obs;
  final availableMenuTabs = <Map<String, dynamic>>[].obs;

  // Data Storage Location
  final storageLocations = <String>[].obs;
  final selectedStorage = 'Pilih Lokasi Storage'.obs;
  final selectedUnitCode = ''.obs;

  // DATA TANGKI MANUAL (API + Offline Cache)
  final manualTanksList = <VolumeTankDetailModel>[].obs;

  // UI Display
  final totalVolumeDisplay = 0.0.obs;
  final tankListDisplay = <Map<String, String>>[].obs;
  final lastUpdateTime = '-'.obs;

  // Status offline/online pada tampilan tangki
  final isUsingOfflineData = false.obs;
  final networkBannerType = RxnString(); // 'offline' | 'timeout' | 'error' | null
  final networkBannerMessage = ''.obs;
  final lastSyncLabel = ''.obs;

  // True selama API pertama kali dipanggil — banner offline tidak ditampilkan dulu
  // agar tidak muncul sesaat saat app buka padahal HP online
  final _isInitialLoad = true.obs;

  /// Gabungan: benar-benar offline/gangguan jaringan (bukan sekadar loading pertama)
  bool get showOfflineBanner =>
      (isUsingOfflineData.value || networkBannerType.value != null) &&
      !_isInitialLoad.value;

  // Transaksi
  final selectedTransactionTab = 0.obs;
  final approvalTransactions = <Map<String, dynamic>>[].obs;
  final outstandingTransactions = <Map<String, dynamic>>[].obs;
  final selectedDraftFilter = 'Semua'.obs;

  // Filter & Search Draft Transaksi
  final draftSearchQuery = ''.obs;
  final draftStartDate = Rxn<DateTime>();
  final draftEndDate = Rxn<DateTime>();
  final TextEditingController draftSearchController = TextEditingController();

  bool get isDraftFiltered =>
      draftSearchQuery.value.trim().isNotEmpty ||
      draftStartDate.value != null ||
      draftEndDate.value != null;

  String get draftFilterLabel {
    if (draftStartDate.value != null && draftEndDate.value != null) {
      final start = DateFormat('dd/MM').format(draftStartDate.value!);
      final end = DateFormat('dd/MM').format(draftEndDate.value!);
      if (start == end) return start;
      return '$start - $end';
    } else if (draftStartDate.value != null) {
      return DateFormat('dd/MM').format(draftStartDate.value!);
    } else if (draftSearchQuery.value.trim().isNotEmpty) {
      final q = draftSearchQuery.value.trim();
      return q.length > 10 ? '${q.substring(0, 10)}...' : q;
    }
    return 'Filter & Cari';
  }

  void resetDraftFilters() {
    draftSearchQuery.value = '';
    draftSearchController.clear();
    draftStartDate.value = null;
    draftEndDate.value = null;
  }

  void setDraftDatePreset(String preset) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (preset == 'today') {
      draftStartDate.value = today;
      draftEndDate.value = DateTime(now.year, now.month, now.day, 23, 59, 59);
    } else if (preset == '7days') {
      draftStartDate.value = today.subtract(const Duration(days: 7));
      draftEndDate.value = DateTime(now.year, now.month, now.day, 23, 59, 59);
    } else if (preset == '30days') {
      draftStartDate.value = today.subtract(const Duration(days: 30));
      draftEndDate.value = DateTime(now.year, now.month, now.day, 23, 59, 59);
    } else if (preset == 'all') {
      draftStartDate.value = null;
      draftEndDate.value = null;
    }
  }

  Future<void> pickDraftDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('id', 'ID'),
      initialDateRange: draftStartDate.value != null && draftEndDate.value != null
          ? DateTimeRange(start: draftStartDate.value!, end: draftEndDate.value!)
          : null,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      draftStartDate.value = picked.start;
      draftEndDate.value = picked.end;
    }
  }

  List<Map<String, dynamic>> get filteredOutstandingTransactions {
    List<Map<String, dynamic>> list = outstandingTransactions;

    // Filter berdasarkan query pencarian (No BAST atau No PO)
    final query = draftSearchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((tx) {
        final noBast = (tx['noBast'] ?? '').toString().toLowerCase();
        final noPo = (tx['noPo'] ?? '').toString().toLowerCase();
        return noBast.contains(query) || noPo.contains(query);
      }).toList();
    }

    // Filter berdasarkan rentang tanggal
    if (draftStartDate.value != null || draftEndDate.value != null) {
      list = list.where((tx) {
        final rawDate = tx['rawDate'];
        DateTime? txDate;
        if (rawDate is DateTime) {
          txDate = rawDate;
        } else if (rawDate is String) {
          txDate = DateTime.tryParse(rawDate);
        }
        if (txDate == null) return true;

        if (draftStartDate.value != null) {
          final start = DateTime(
            draftStartDate.value!.year,
            draftStartDate.value!.month,
            draftStartDate.value!.day,
          );
          if (txDate.isBefore(start)) return false;
        }

        if (draftEndDate.value != null) {
          final end = DateTime(
            draftEndDate.value!.year,
            draftEndDate.value!.month,
            draftEndDate.value!.day,
            23, 59, 59,
          );
          if (txDate.isAfter(end)) return false;
        }

        return true;
      }).toList();
    }

    return list;
  }

  // Permissions
  final deniedPermissionsList = <String>[].obs;
  bool get isPermissionComplete => deniedPermissionsList.isEmpty;

  // Cache Local
  List<UnitToStorageModel> _cachedStorages = [];

  @override
  void onInit() {
    super.onInit();
    _initNotificationPermission();
    checkAndRequestPermissions();

    isLoading.value = true;

    _loadDataForActiveUser().then((success) async {
      try {
        if (!success) {
          Get.offAllNamed(Routes.LOGIN);
          return;
        }

        // Cache-First (Optimistic UI):
        // Jika data lokal sudah ada di Hive (misal user baru selesai transaksi dan kembali ke Home),
        // langsung matikan skeleton agar dashboard tampil seketika (0 ms blocking).
        if (_cachedStorages.isNotEmpty || manualTanksList.isNotEmpty) {
          isLoading.value = false;
        }

        // Jalankan sinkronisasi data server secara non-blocking di background
        await _initialDataSync();
      } catch (e) {
        print("Error in initial load: $e");
      } finally {
        // Pastikan loading skeleton selalu mati apapun kondisinya
        isLoading.value = false;
      }
    }).catchError((e) {
      print("Error loading active user: $e");
      isLoading.value = false;
    });

    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((result) {
      final isOnline = result is List
          ? !result.contains(ConnectivityResult.none)
          : result != ConnectivityResult.none;
      if (isOnline) {
        if (isUsingOfflineData.value) {
          isUsingOfflineData.value = false;
          networkBannerType.value = null;
          networkBannerMessage.value = '';
          final storageCode = _getStorageCode(selectedStorage.value);
          _fetchManualTanksApi(selectedUnitCode.value, storageCode);
        }
      } else {
        isUsingOfflineData.value = true;
        networkBannerType.value = 'offline';
        networkBannerMessage.value =
            'Tidak ada koneksi internet. Menampilkan data terakhir tersimpan.';
      }
    });
  }

  Future<void> _syncMasterDataFromServer({bool throwOnError = false}) async {
    try {
      final authData = _loginService.getCurrentAuth();
      if (authData == null) return;

      final unitCode = selectedUnitCode.value.isNotEmpty
          ? selectedUnitCode.value
          : (authData.currentKodeUnit ?? '');

      if (unitCode.isNotEmpty) {
        final apiStorages = await _masterDataService.getStorageFromUnit(unitId: unitCode);

        if (apiStorages.isNotEmpty) {
          // Update cache storage (offline-first: selalu simpan jika berhasil)
          await _fuelDataService.saveLocalStorages(apiStorages);
          _cachedStorages = apiStorages;
          loadStorageLocations(unitCode, skipTankFetch: true);
        }
      }
    } catch (e) {
      print("⚠️ [HomeController] Sync Error: $e");
      if (throwOnError) rethrow;
      // Tidak crash — data storage tetap terbaca dari Hive
    }
  }

  Future<void> _initialDataSync() async {
    final netStatus = await ConnectivityHelper.checkNetworkStatus(
      timeout: const Duration(seconds: 4),
    );
    if (netStatus != NetworkCheckStatus.connected) {
      isUsingOfflineData.value = true;
      networkBannerType.value =
          netStatus == NetworkCheckStatus.noNetwork ? 'offline' : 'timeout';
      networkBannerMessage.value = netStatus == NetworkCheckStatus.noNetwork
          ? 'Tidak ada koneksi internet. Menampilkan data terakhir tersimpan.'
          : 'Jaringan lemah. Menampilkan data terakhir tersimpan.';
      _isInitialLoad.value = false;
      return;
    }

    final auth = _loginService.getCurrentAuth();
    if (auth == null) return;

    try {
      // 1. Pastikan master data & storage tersinkronisasi dari server terlebih dahulu
      await _syncMasterDataFromServer().timeout(const Duration(seconds: 10));

      // 2. Muat transaksi (Draft / Approval) dan refresh data tangki secara bersamaan
      await Future.wait([
        auth.user.isApprover
            ? _loadApproverTransactions()
            : _loadServerOpenTransactions(),
        _refreshTankData(),
      ]).timeout(const Duration(seconds: 12));
    } on TimeoutException {
      isUsingOfflineData.value = true;
      networkBannerType.value = 'timeout';
      networkBannerMessage.value =
          'Jaringan lemah. Menampilkan data terakhir tersimpan.';
      _isInitialLoad.value = false;
    } catch (e) {
      debugPrint("⚠️ [HomeController] _initialDataSync error: $e");
      _isInitialLoad.value = false;
    }
  }

  Future<bool> _loadDataForActiveUser() async {
    final authData = await _loginService.getAuthOrLoad();
    if (authData == null) return false;

    final username = authData.user.username;

    await _sensorService.initSensorBox(username);
    await _fuelDataService.openFuelDataBox(username);

    // Set selectedUnitCode lebih awal agar tidak bernilai kosong saat sync
    selectedUnitCode.value = authData.currentKodeUnit ?? 'E000';

    await loadUserData(authData: authData);
    await _fetchAndSetUnitTitle(selectedUnitCode.value);

    // Muat data storage dari cache lokal
    _cachedStorages = _fuelDataService.getLocalStorages();
    if (_cachedStorages.isNotEmpty) {
      loadStorageLocations(selectedUnitCode.value);
    }

    selectedStorage.value = _fuelDataService.getLastSelectedStorage();

    final cachedTanks = _fuelDataService.getApiManualTanks();
    if (cachedTanks.isNotEmpty) {
      manualTanksList.assignAll(cachedTanks);
      _updateUiFromManualData();
      isUsingOfflineData.value = true; // tandai sementara sebagai offline
    }

    // Muat draft transaksi lokal terlebih dahulu agar UI langsung terisi tanpa menunggu server
    await _loadLocalDrafts(authData);

    return true;
  }

  Future<void> _loadLocalDrafts(AuthResponseModel authData) async {
    try {
      final kodeUnit = selectedUnitCode.value.isNotEmpty
          ? selectedUnitCode.value
          : (authData.currentKodeUnit ?? '');
      final outstandingService = OutstandingService(authData.user.username);
      final localList = await outstandingService.getAllCombinedTransactions();

      final List<Map<String, dynamic>> temp = [];
      for (var item in localList) {
        if (item is TransactionModel && item.status != 'selesai') {
          final rawDateStr = item.dataSebelum?.dateInbound ?? item.dateCreated;
          DateTime? parsedDate = DateTime.tryParse(rawDateStr);
          temp.add({
            'noBast': item.noBast,
            'noPo': item.dataSebelum?.purchNo ?? '-',
            'title': 'Draft Penerimaan',
            'type': 'FIN',
            'date': TextConvertHelper().formatDate(rawDateStr),
            'rawDate': parsedDate ?? DateTime.now(),
            'amount': "${(item.dataSebelum?.volumeVendor ?? 0).toInt()} L",
            'status': 'Draft',
            'unit': item.dataSebelum?.kodeUnit ?? kodeUnit,
            'source': 'local',
          });
        }
      }
      if (temp.isNotEmpty && outstandingTransactions.isEmpty) {
        outstandingTransactions.assignAll(temp);
      }
    } catch (e) {
      debugPrint("⚠️ [HomeController] Gagal memuat draft lokal: $e");
    }
  }

  void _updateUiFromManualData() {
    double totalVol = 0.0;
    List<Map<String, String>> tempList = [];
    final currentStorageCode = _getStorageCode(selectedStorage.value);

    final activeTanks = manualTanksList.where((t) {
      if (t.masterStorage != null) {
        return t.masterStorage!.kodeStorage == currentStorageCode;
      }
      return true;
    }).toList();

    activeTanks.sort((a, b) {
      String codeA = a.masterSolarTank?.kodeTank ?? '';
      String codeB = b.masterSolarTank?.kodeTank ?? '';
      return codeA.compareTo(codeB);
    });

    for (var tank in activeTanks) {
      final tankCode = tank.masterSolarTank?.kodeTank ?? 'Unknown';
      double vol = (tank.volume ?? 0).toDouble();
      totalVol += vol;

      DateTime? serverTime = DateTime.tryParse(tank.updatedAt ?? tank.createdAt ?? '');
      DateTime localTime = serverTime != null ? serverTime.toLocal() : DateTime.now();
      String formattedTime = DateFormat('dd MMM, HH:mm', 'id_ID').format(localTime);

      tempList.add({
        'code': tankCode.replaceAll('_', ' '),
        'volume': "${TextConvertHelper().formatNumber(vol)} L",
        'capacity': "${TextConvertHelper().formatNumber(tank.capacity.toDouble())} L",
        'last_update': formattedTime,
      });
    }

    totalVolumeDisplay.value = totalVol;
    tankListDisplay.assignAll(tempList);
  }

  void toggleTankDetail() {
    isTankDetailExpanded.value = !isTankDetailExpanded.value;
  }

  Future<void> _fetchAndSetUnitTitle(String unitCode) async {
    try {
      final allUnits = await _masterDataService.getAllUnits();
      if (allUnits.isNotEmpty) {
        final matched = allUnits.firstWhere(
              (u) => u['kode_unit'] == unitCode,
          orElse: () => {},
        );

        if (matched.isNotEmpty && matched['title_unit'] != null) {
          unitTitle.value = matched['title_unit'];
        }
      }
    } catch (e) {
      print("Error pairing unit title: $e");
    }
  }

  Future<void> _initNotificationPermission() async {
    try {
      await _notificationService.init();
      _notificationService.syncTokenToServer();
    } catch (e) {
      print("Gagal inisialisasi notifikasi: $e");
    }
  }

  List<Map<String, dynamic>> get filteredMenuList {
    if (selectedMenuCategory.value == 0) {
      return menuList.where((menu) {
        String action = menu['action'].toString();
        return action.contains('input_penerimaan') || action.contains('input_pengembalian');
      }).toList();
    } else if (selectedMenuCategory.value == 1) {
      return menuList.where((menu) {
        String action = menu['action'].toString();
        return action.contains('input_pengeluaran') || action.contains('input_e_bpb') || action.contains('input_transfer');
      }).toList();
    } else {
      return menuList.where((menu) => menu['action'].toString().contains('riwayat')).toList();
    }
  }

  void changeMenuCategory(int index) {
    selectedMenuCategory.value = index;
  }

  Future<void> onRefreshData() async {
    if (isRefreshing.value) return;

    isRefreshing.value = true;
    refreshStatusText.value = 'Memeriksa koneksi internet...';

    try {
      final netStatus = await ConnectivityHelper.checkNetworkStatus(
        timeout: const Duration(seconds: 4),
      );

      if (netStatus == NetworkCheckStatus.noNetwork) {
        isUsingOfflineData.value = true;
        _isInitialLoad.value = false;
        networkBannerType.value = 'offline';
        networkBannerMessage.value =
            'Tidak ada koneksi internet. Menampilkan data terakhir tersimpan.';
        CustomSnackbar.show(
          title: 'Tidak Ada Koneksi Internet',
          message:
              'Perangkat Anda tidak terhubung ke internet. Pastikan Wi-Fi atau data seluler aktif, lalu tarik ke bawah untuk mencoba lagi.',
          backgroundColor: AppColors.alertSoftRed,
          icon: Icons.wifi_off_rounded,
          duration: const Duration(seconds: 4),
        );
        return;
      }

      if (netStatus == NetworkCheckStatus.slowOrUnreachable) {
        isUsingOfflineData.value = true;
        _isInitialLoad.value = false;
        networkBannerType.value = 'timeout';
        networkBannerMessage.value =
            'Jaringan terlalu lemah. Menampilkan data terakhir tersimpan.';
        CustomSnackbar.show(
          title: 'Jaringan Terlalu Lemah',
          message:
              'Sinyal internet saat ini terlalu lambat untuk menghubungi server. Data terakhir tetap ditampilkan, silakan coba lagi saat sinyal stabil.',
          backgroundColor: AppColors.primaryOrange,
          icon: Icons.warning_amber_rounded,
          duration: const Duration(seconds: 4),
        );
        return;
      }

      refreshStatusText.value = 'Menyinkronkan data tangki & transaksi...';

      final auth = _loginService.getCurrentAuth();
      if (auth == null) return;

      // Hard timeout 12 detik agar indikator refresh tidak pernah berputar terus-menerus
      final syncOutcome = await _performTrackedRefresh(auth).timeout(
        const Duration(seconds: 12),
      );

      if (syncOutcome.allSucceeded) {
        isUsingOfflineData.value = false;
        _isInitialLoad.value = false;
        networkBannerType.value = null;
        networkBannerMessage.value = '';
        lastSyncLabel.value =
            'Diperbarui ${DateFormat('HH:mm').format(DateTime.now())}';

        CustomSnackbar.show(
          title: 'Data Diperbarui',
          message: 'Informasi tangki dan daftar transaksi berhasil disinkronkan.',
          backgroundColor: AppColors.primary,
          icon: Icons.check_circle_outline_rounded,
          duration: const Duration(seconds: 2),
        );
      } else if (syncOutcome.anySucceeded) {
        _isInitialLoad.value = false;
        networkBannerType.value = 'timeout';
        networkBannerMessage.value =
            'Sebagian data gagal dimuat karena koneksi kurang stabil.';
        CustomSnackbar.show(
          title: 'Pembaruan Belum Lengkap',
          message:
              'Sebagian data belum berhasil diperbarui karena jaringan kurang stabil. Silakan tarik ke bawah untuk mencoba lagi.',
          backgroundColor: AppColors.primaryOrange,
          icon: Icons.warning_amber_rounded,
          duration: const Duration(seconds: 4),
        );
      } else if (syncOutcome.primaryError != null) {
        _handleRefreshFailure(syncOutcome.primaryError!);
      }
    } on TimeoutException {
      _handleRefreshFailure(TimeoutException('Refresh timeout'));
    } catch (e) {
      debugPrint("Error saat refresh: $e");
      _handleRefreshFailure(e);
    } finally {
      isRefreshing.value = false;
      refreshStatusText.value = 'Memperbarui data...';
    }
  }

  Future<_RefreshSyncOutcome> _performTrackedRefresh(
    AuthResponseModel auth,
  ) async {
    Object? masterError;
    Object? txError;
    Object? tankError;
    int successCount = 0;

    try {
      await _syncMasterDataFromServer(throwOnError: true);
      successCount++;
    } catch (e) {
      masterError = e;
    }

    // Jika master data sudah timeout total / jaringan putus, jangan tunggu timeout berlapis
    if (masterError != null && _isTimeoutOrConnectionError(masterError)) {
      return _RefreshSyncOutcome(
        allSucceeded: false,
        anySucceeded: false,
        primaryError: masterError,
      );
    }

    await Future.wait([
      () async {
        try {
          if (auth.user.isApprover) {
            await _loadApproverTransactions(throwOnError: true);
          } else {
            await _loadServerOpenTransactions(throwOnError: true);
          }
          successCount++;
        } catch (e) {
          txError = e;
        }
      }(),
      () async {
        try {
          await _refreshTankData(throwOnError: true);
          successCount++;
        } catch (e) {
          tankError = e;
        }
      }(),
    ]);

    final firstError = tankError ?? txError ?? masterError;
    return _RefreshSyncOutcome(
      allSucceeded: firstError == null,
      anySucceeded: successCount > 0,
      primaryError: firstError,
    );
  }

  bool _isTimeoutOrConnectionError(Object error) {
    if (error is TimeoutException || error is SocketException) return true;
    if (error is DioException) {
      return error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.connectionError ||
          error.error is SocketException ||
          error.error is TimeoutException;
    }
    final text = error.toString().toLowerCase();
    return text.contains('network_timeout') ||
        text.contains('timeout') ||
        text.contains('socketexception') ||
        text.contains('failed host lookup');
  }

  void _handleRefreshFailure(Object error) {
    isUsingOfflineData.value = true;
    _isInitialLoad.value = false;

    final raw = error.toString().toLowerCase();
    final isTimeout = error is TimeoutException ||
        raw.contains('network_timeout') ||
        raw.contains('timeout') ||
        (error is DioException &&
            (error.type == DioExceptionType.connectionTimeout ||
                error.type == DioExceptionType.receiveTimeout ||
                error.type == DioExceptionType.sendTimeout));

    final isDisconnected = error is SocketException ||
        raw.contains('socketexception') ||
        raw.contains('failed host lookup') ||
        raw.contains('network is unreachable') ||
        (error is DioException &&
            error.type == DioExceptionType.connectionError);

    final statusCode = error is DioException ? error.response?.statusCode : null;

    if (isTimeout) {
      networkBannerType.value = 'timeout';
      networkBannerMessage.value =
          'Jaringan lemah atau waktu koneksi habis. Menampilkan data terakhir.';
      CustomSnackbar.show(
        title: 'Koneksi Terlalu Lambat',
        message:
            'Waktu tunggu habis karena jaringan lemah atau server sedang sibuk. Data terakhir yang tersimpan tetap ditampilkan. Silakan coba lagi nanti.',
        backgroundColor: AppColors.primaryOrange,
        icon: Icons.access_time_filled,
        duration: const Duration(seconds: 4),
      );
    } else if (isDisconnected) {
      networkBannerType.value = 'offline';
      networkBannerMessage.value =
          'Koneksi ke server terputus. Menampilkan data terakhir tersimpan.';
      CustomSnackbar.show(
        title: 'Koneksi Terputus',
        message:
            'Sambungan ke server terputus saat memperbarui data. Pastikan sinyal internet stabil lalu tarik ke bawah untuk mencoba lagi.',
        backgroundColor: AppColors.alertSoftRed,
        icon: Icons.wifi_off_rounded,
        duration: const Duration(seconds: 4),
      );
    } else if (statusCode == 401) {
      networkBannerType.value = 'error';
      networkBannerMessage.value = 'Sesi login Anda telah berakhir.';
      CustomSnackbar.show(
        title: 'Sesi Berakhir',
        message:
            'Sesi login Anda sudah tidak aktif. Silakan keluar dan masuk kembali ke aplikasi.',
        backgroundColor: AppColors.alertSoftRed,
        icon: Icons.lock_outline,
        duration: const Duration(seconds: 4),
      );
    } else {
      networkBannerType.value = 'error';
      networkBannerMessage.value =
          'Gagal memperbarui data. Menampilkan data terakhir tersimpan.';
      CustomSnackbar.show(
        title: 'Gagal Memperbarui Data',
        message: NetworkErrorHelper.getFriendlyErrorMessage(error),
        backgroundColor: AppColors.alertSoftRed,
        icon: Icons.error_outline_rounded,
        duration: const Duration(seconds: 4),
      );
    }
  }

  Future<void> _refreshTankData({bool throwOnError = false}) async {
    // Jika storage belum terpilih namun tersedia, pilih lokasi pertama
    if (storageLocations.isNotEmpty &&
        (selectedStorage.value.isEmpty ||
         selectedStorage.value == 'Pilih Lokasi Storage' ||
         !storageLocations.contains(selectedStorage.value))) {
      selectedStorage.value = storageLocations.first;
    }

    if (selectedUnitCode.value.isNotEmpty &&
        selectedStorage.value.isNotEmpty &&
        selectedStorage.value != 'Tidak ada Storage' &&
        selectedStorage.value != 'Pilih Lokasi Storage') {
      final storageCode = _getStorageCode(selectedStorage.value);

      try {
        await Future.wait([
          _homeService.initDataFlow(selectedUnitCode.value, storageCode),
          _fetchManualTanksApi(
            selectedUnitCode.value,
            storageCode,
            throwOnError: throwOnError,
          ),
        ]);
      } catch (e) {
        debugPrint("⚠️ [HomeController] Sinkronisasi tangki gagal/timeout: $e");
        if (throwOnError) rethrow;
      }
    }
  }

  List<Map<String, dynamic>> get filteredApprovalTransactions {
    if (selectedApprovalFilter.value == 'Penerimaan') {
      return approvalTransactions.where((tx) => tx['type'] == 'FIN').toList();
    } else if (selectedApprovalFilter.value == 'E-BPB') {
      return approvalTransactions.where((tx) => tx['type'] == 'EBPB').toList();
    }
    return approvalTransactions;
  }

  void goToPenerimaan() {
    if (manualTanksList.isEmpty) {
      Get.dialog(
        DialogFlexible(
          title: "Tangki Tidak Tersedia",
          message: "Storage ${selectedStorage.value} tidak memiliki data tangki yang terdaftar.",
          primaryButtonText: "Mengerti",
          onPrimaryPressed: () => Get.back(),
          logo: Icon(Icons.warning_amber_rounded, size: 60, color: Colors.orange),
        ),
        barrierDismissible: true,
      );
      return;
    }

    Get.toNamed(Routes.PENERIMAAN_SEBELUM_FORM, arguments: {
      'unit_id': selectedUnitCode.value,
      'storage_code': _getStorageCode(selectedStorage.value),
    });
  }

  Future<void> _loadApproverTransactions({bool throwOnError = false}) async {
    final authData = _loginService.getCurrentAuth();
    if (authData == null) return;

    final userLevel = authData.user.otorisasi.isNotEmpty ? authData.user.otorisasi.first : '';
    final kodeUnit = selectedUnitCode.value.isNotEmpty
        ? selectedUnitCode.value
        : (authData.currentKodeUnit ?? '');

    try {
      final List<Map<String, dynamic>> tempApproval = [];

      final apiResult = await _approvalService.getApprovalList(
        kodeUnit: kodeUnit,
        levelApproval: null,
        transactionType: "FIN",
        statusApprove: "PENDING",
      );

      Map<String, List<dynamic>> groupedApprovals = {};
      for (var item in apiResult) {
        String noBast = item.noBast ?? '-';
        if (!groupedApprovals.containsKey(noBast)) {
          groupedApprovals[noBast] = [];
        }
        groupedApprovals[noBast]!.add(item);
      }

      groupedApprovals.forEach((noBast, approvalList) {
        int getLevelNum(String levelStr) {
          final match = RegExp(r'\d+').firstMatch(levelStr);
          return match != null ? int.parse(match.group(0)!) : 99;
        }

        approvalList.sort((a, b) {
          int levelA = getLevelNum(a.levelApproval ?? '');
          int levelB = getLevelNum(b.levelApproval ?? '');
          return levelA.compareTo(levelB);
        });

        final activePendingNode = approvalList.first;
        final activePendingLevel = activePendingNode.levelApproval;

        if (activePendingLevel == userLevel) {
          String tglApprove = activePendingNode.tglApprove ?? activePendingNode.createdAt ?? '';
          tempApproval.add({
            'noBast': noBast,
            'title': 'Penerimaan Solar',
            'type': activePendingNode.transactionType,
            'date': TextConvertHelper().formatDate(tglApprove),
            'rawDate': DateTime.tryParse(tglApprove) ?? DateTime.now(),
            'status': activePendingNode.statusApprove,
            'unit': kodeUnit,
            'id': activePendingNode.id,
            'source': 'api',
          });
        }
      });

      try {
        final ebpbResult = await _approvalService.getApprovalListEbpb(
          kodeUnit: kodeUnit,
          levelApproval: "", // Kosongkan agar dapat semua level yang pending
          statusApprove: "PENDING",
        );

        tempApproval.addAll(
          filterActivePendingEbpbApprovals(
            ebpbResult: ebpbResult,
            userLevel: userLevel,
            kodeUnit: kodeUnit,
          ),
        );
      } catch (e) {
        print("⚠️ Gagal memuat Approval E-BPB: $e");
      }

      tempApproval.sort((a, b) {
        DateTime dateA = a['rawDate'] as DateTime;
        DateTime dateB = b['rawDate'] as DateTime;
        return dateA.compareTo(dateB);
      });

      approvalTransactions.assignAll(tempApproval);
    } catch (e) {
      print("Error loading approval transactions: $e");
      if (throwOnError) rethrow;
    }
  }

  /// Memetakan & memfilter daftar approval E-BPB yang aktif pada giliran `userLevel`.
  /// Mendukung respons API bersarang (`item['approvals']` array) maupun datar.
  static List<Map<String, dynamic>> filterActivePendingEbpbApprovals({
    required List<dynamic> ebpbResult,
    required String userLevel,
    required String kodeUnit,
  }) {
    int getLevelNum(String levelStr) {
      final match = RegExp(r'\d+').firstMatch(levelStr);
      return match != null ? int.parse(match.group(0)!) : 99;
    }

    final Map<String, List<Map<String, dynamic>>> groupedEbpb = {};

    for (final rawItem in ebpbResult) {
      if (rawItem is! Map) continue;
      final item = Map<String, dynamic>.from(rawItem);
      final String noDoc = item['no_doc']?.toString() ?? '-';
      final bucket = groupedEbpb.putIfAbsent(noDoc, () => []);

      final approvalsRaw = item['approvals'];
      if (approvalsRaw is List) {
        for (final rawApp in approvalsRaw) {
          if (rawApp is! Map) continue;
          final app = Map<String, dynamic>.from(rawApp);
          final status =
              (app['status_approve']?.toString() ?? 'PENDING').toUpperCase();
          if (status != 'PENDING') continue;

          bucket.add({
            ...app,
            'no_doc': app['no_doc'] ?? noDoc,
            'date_inbound': app['date_inbound'] ?? item['date_inbound'],
            'unit': app['unit'] ?? item['unit'],
          });
        }
      } else {
        final status =
            (item['status_approve']?.toString() ?? 'PENDING').toUpperCase();
        if (status == 'PENDING') {
          bucket.add(item);
        }
      }
    }

    final int userLevelNum = getLevelNum(userLevel);
    final List<Map<String, dynamic>> results = [];

    groupedEbpb.forEach((noDoc, ebpbList) {
      if (ebpbList.isEmpty) return;

      ebpbList.sort((a, b) {
        final int levelA = getLevelNum(a['level_approval']?.toString() ?? '');
        final int levelB = getLevelNum(b['level_approval']?.toString() ?? '');
        return levelA.compareTo(levelB);
      });

      final activePendingNode = ebpbList.first;
      final int activeLevelNum =
          getLevelNum(activePendingNode['level_approval']?.toString() ?? '');

      if (activeLevelNum == userLevelNum) {
        final String dateRaw = (activePendingNode['date_inbound'] ??
                activePendingNode['created_at'] ??
                activePendingNode['tgl_approve'] ??
                DateTime.now().toString())
            .toString();

        results.add({
          'noBast': noDoc,
          'title': 'Approval E-BPB',
          'type': 'EBPB',
          'date': TextConvertHelper().formatDate(dateRaw),
          'rawDate': DateTime.tryParse(dateRaw) ?? DateTime.now(),
          'status': activePendingNode['status_approve'] ?? 'PENDING',
          'unit': kodeUnit,
          'id': activePendingNode['id'],
          'source': 'api_ebpb',
        });
      }
    });

    return results;
  }

  Future<void> _loadServerOpenTransactions({bool throwOnError = false}) async {
    try {
      final authData = _loginService.getCurrentAuth();
      if (authData == null) return;

      final kodeUnit = selectedUnitCode.value.isNotEmpty
          ? selectedUnitCode.value
          : (authData.currentKodeUnit ?? '');

      if (kodeUnit.isEmpty) {
        debugPrint("⚠️ [HomeController] kodeUnit kosong, melewati _loadServerOpenTransactions");
        return;
      }

      final List<Map<String, dynamic>> tempOutstanding = [];
      Object? apiError;

      // 1. Fetch Drafts from API Server (status_inbound == 'O')
      try {
        List<InboundModel> apiFINList = await _masterDataService.getInboundOpenList(
          kodeUnit: kodeUnit,
          statusInbound: 'O',
          docType: 'FIN',
        );

        for (var item in apiFINList) {
          bool isDraft = (item.tanks == null || item.tanks!.isEmpty) &&
              (item.approvals == null || item.approvals!.isEmpty);

          if (isDraft) {
            DateTime? parsedDate = DateTime.tryParse(item.dateInbound ?? '');
            tempOutstanding.add({
              'noBast': item.noDoc ?? '-',
              'noPo': item.noPo ?? '-',
              'title': 'Draft Penerimaan',
              'type': 'FIN',
              'date': TextConvertHelper().formatDate(item.dateInbound),
              'rawDate': parsedDate ?? DateTime.now(),
              'amount': "${(item.volumeVendor ?? 0).toInt()} L",
              'status': 'Draft',
              'unit': item.kodeUnit,
              'source': 'api',
            });
          }
        }
      } catch (e) {
        apiError = e;
        print("Error fetching server open transactions: $e");
      }

      // 2. Fetch Drafts from Local Hive Outstanding (if not already fetched or offline)
      try {
        final outstandingService = OutstandingService(authData.user.username);
        final localList = await outstandingService.getAllCombinedTransactions();

        for (var item in localList) {
          if (item is TransactionModel && item.status != 'selesai') {
            bool exists = tempOutstanding.any((tx) => tx['noBast'] == item.noBast);
            if (!exists) {
              final rawDateStr = item.dataSebelum?.dateInbound ?? item.dateCreated;
              DateTime? parsedDate = DateTime.tryParse(rawDateStr);
              tempOutstanding.add({
                'noBast': item.noBast,
                'noPo': item.dataSebelum?.purchNo ?? '-',
                'title': 'Draft Penerimaan',
                'type': 'FIN',
                'date': TextConvertHelper().formatDate(rawDateStr),
                'rawDate': parsedDate ?? DateTime.now(),
                'amount': "${(item.dataSebelum?.volumeVendor ?? 0).toInt()} L",
                'status': 'Draft',
                'unit': item.dataSebelum?.kodeUnit ?? kodeUnit,
                'source': 'local',
              });
            }
          }
        }
      } catch (e) {
        print("Error loading local outstanding transactions: $e");
      }

      outstandingTransactions.assignAll(tempOutstanding);
      if (apiError != null && throwOnError) {
        throw apiError;
      }
    } catch (e) {
      print("Error loading server transactions: $e");
      if (throwOnError) rethrow;
    }
  }

  String _getStorageCode(String storageString) {
    final parts = storageString.split(' - ');
    if (parts.length > 1) return parts.last.trim();
    return storageString.trim();
  }

  Future<void> changeStorageLocation(String? newStorage) async {
    if (newStorage != null && newStorage != 'Tidak ada Storage') {
      selectedStorage.value = newStorage;

      final unitCode = selectedUnitCode.value;
      final storageCode = _getStorageCode(newStorage);
      await _fuelDataService.saveLastSelectedStorage(newStorage, storageCode);

      final cachedForStorage = _fuelDataService
          .getApiManualTanks()
          .where((t) => t.masterStorage?.kodeStorage == storageCode)
          .toList();

      if (cachedForStorage.isNotEmpty) {
        manualTanksList.assignAll(cachedForStorage);
        _updateUiFromManualData();
        isUsingOfflineData.value = true;
      } else {
        // Tidak ada cache untuk storage ini, kosongkan tampilan dulu
        totalVolumeDisplay.value = 0.0;
        tankListDisplay.clear();
        manualTanksList.clear();
      }

      // Fetch terbaru dari API (akan replace data di atas jika berhasil)
      _fetchManualTanksApi(unitCode, storageCode);
      await _homeService.initDataFlow(unitCode, storageCode);
    }
  }

  Future<void> _fetchManualTanksApi(
    String unitCode,
    String storageCode, {
    bool throwOnError = false,
  }) async {
    bool online = await ConnectivityHelper.isConnected();
    isUsingOfflineData.value = !online;

    try {
      final result = await _homeService.repository.syncSensorStockWithStatus(
        unitId: unitCode,
        storageCode: storageCode,
      );

      if (result.isFromServer && result.tanks.isNotEmpty) {
        manualTanksList.assignAll(result.tanks);
        _updateUiFromManualData();

        isUsingOfflineData.value = false;
        networkBannerType.value = null;
        networkBannerMessage.value = '';
        lastSyncLabel.value =
            'Diperbarui ${DateFormat('HH:mm').format(DateTime.now())}';

        await _fuelDataService.saveLastInputType("A");
      } else {
        _loadFallbackData(storageCode);
        if (result.error != null && throwOnError) {
          throw result.error!;
        }
      }
    } catch (e) {
      _loadFallbackData(storageCode);
      if (throwOnError) rethrow;
    } finally {
      _isInitialLoad.value = false;
    }
  }

  void _loadFallbackData(String storageCode) {
    final localData = _fuelDataService
        .getApiManualTanks()
        .where((t) => t.masterStorage?.kodeStorage == storageCode)
        .toList();

    if (localData.isNotEmpty) {
      manualTanksList.assignAll(localData);
      _updateUiFromManualData();
    }
    isUsingOfflineData.value = true; // Force true karena gagal API/Offline
    _fuelDataService.saveLastInputType("M");
  }

  Future<void> navigateToTransactionDetail(Map<String, dynamic> tx) async {
    String source = tx['source'] ?? 'local';
    String noBast = tx['noBast'] ?? tx['no_doc'] ?? '';
    String type = tx['type'] ?? '';
    String status = tx['status'] ?? '';

    // --- Approval Items (Kasie & Manager) ---
    if (source == 'api' && status.toUpperCase() == 'PENDING') {
      Get.toNamed(Routes.APPROVAL, arguments: {'noBast': noBast, 'type': type});
      return;
    }

    if (source == 'api_ebpb' && status.toUpperCase() == 'PENDING') {
      Get.toNamed(Routes.APPROVAL_EBPB, arguments: {'noDoc': noBast, 'type': type});
      return;
    }

    // --- Draft Transaksi Items (Kepala Gudang / Asst. Traksi) ---
    if (status.toLowerCase() == 'draft' || status.isEmpty) {
      final auth = _loginService.getCurrentAuth();
      if (auth == null) return;
      final outstandingService = OutstandingService(auth.user.username);

      if (type == 'FIN') {
        // --- ALUR PENERIMAAN DRAFT ---
        final localTrx = await outstandingService.getTransactionByNoBastService(noBast);
        if (localTrx != null) {
          String subStatus = localTrx.status;
          if (subStatus == 'pengisian_solar') {
            Get.toNamed(Routes.PENGISIAN_SOLAR, arguments: {
              'noBast': localTrx.noBast,
              'noPO': localTrx.dataSebelum?.purchNo ?? '-',
              'noPolisi': localTrx.dataSebelum?.nopolVendor ?? '-',
              'manual_json_backup': localTrx.dataSebelum?.manualTankDetailsJson,
              'iot_json_backup': localTrx.dataSebelum?.iotTankDetailsJson,
              'tanggal': localTrx.dataSebelum?.dateInbound ?? '-',
              'waktu_sounding': localTrx.dateCreated,
              'status': 'pengisian_solar',
              'storage_code': localTrx.dataSebelum?.storageCode ?? '',
            });
            return;
          } else if (subStatus == 'penerimaan_setelah') {
            Get.toNamed(Routes.PENERIMAAN_SETELAH, arguments: {
              'noBast': localTrx.noBast,
              'noPO': localTrx.dataSebelum?.purchNo ?? '',
              'storage_code': localTrx.dataSebelum?.storageCode ?? '',
            });
            return;
          } else if (subStatus == 'verifikasi_bast') {
            Get.toNamed(Routes.PENERIMAAAN_VERIFIKASI_BAST, arguments: {
              'noBast': localTrx.noBast,
              'noPO': localTrx.dataSebelum?.purchNo ?? '',
              'storageCode': localTrx.dataSebelum?.storageCode ?? '',
            });
            return;
          }
        }

        // Fallback jika tidak ada di Hive lokal
        Get.toNamed(Routes.PENGISIAN_SOLAR, arguments: {
          'noBast': noBast,
          'noPO': '-',
          'noPolisi': '-',
          'tanggal': tx['date'] ?? '-',
          'status': 'pengisian_solar',
          'storage_code': _getStorageCode(selectedStorage.value),
        });
        return;
      }
    }
  }

  Future<void> loadUserData({AuthResponseModel? authData}) async {
    if (authData != null) {
      final user = authData.user;
      final unitCode = authData.currentKodeUnit ?? 'E000';
      final unitName = authData.currentNamaUnit ?? 'Unknown Estate';

      selectedUnitCode.value = unitCode;
      userAddress.value = '$unitCode - $unitName';
      userName.value = authData.currentFullName;
      isApprover.value = authData.user.otorisasi.isNotEmpty
          ? (authData.user.otorisasi.first != "fuel_level_1")
          : false;

      final nameParts = userName.value
          .trim()
          .split(RegExp(r'\s+'))
          .where((p) => p.isNotEmpty)
          .toList();
      if (nameParts.isNotEmpty) {
        profileInitials.value = (nameParts.length > 1)
            ? "${nameParts[0][0]}${nameParts[1][0]}".toUpperCase()
            : nameParts[0][0].toUpperCase();
      } else {
        profileInitials.value = 'UU';
      }

      _prepareAvailableUnits(authData);
      await _fetchAndSetUnitTitle(unitCode);
      _generateUserMenu(user);

      _cachedStorages = _fuelDataService.getLocalStorages();
      if (_cachedStorages.isNotEmpty) {
        loadStorageLocations(unitCode);
      }
    }
  }

  void _prepareAvailableUnits(AuthResponseModel authData) {
    availableUnits.clear();
    if (authData.otorisasiData?.unit != null) {
      for (var u in authData.otorisasiData!.unit!) {
        availableUnits.add({'id': u.id, 'kode_unit': u.kodeUnit, 'nama_unit': u.namaUnit});
      }
    } else if (authData.user.userKaryawan != null) {
      final u = authData.user.userKaryawan!.unit;
      availableUnits.add({'id': u.id, 'kode_unit': u.kodeUnit, 'nama_unit': u.namaUnit});
    }
  }

  Future<void> switchUnit(Map<String, dynamic> unit) async {
    selectedUnitCode.value = unit['kode_unit'];
    userAddress.value = "${unit['kode_unit']} - ${unit['nama_unit']}";

    await _fetchAndSetUnitTitle(unit['kode_unit']);
    await _syncMasterDataFromServer();
    await _initialDataSync();
  }

  void _generateUserMenu(UserModel user) {
    menuList.clear();

    final menuInputPenerimaan = {'icon': AppIcons.icPenerimaan, 'label': 'Penerimaan', 'action': 'input_penerimaan', 'category': 0};
    final menuEBPB = {'icon': AppIcons.icBpbHarian, 'label': 'E-BPB', 'action': 'input_e_bpb', 'category': 1};
    final menuInputPengeluaran = {'icon': AppIcons.icPengeluaran, 'label': 'Pengeluaran', 'action': 'input_pengeluaran', 'category': 1};
    final menuInputPengeluaranManual = {'icon': AppIcons.icPengeluaranManual, 'label': 'Input Manual', 'action': 'input_pengeluaran_manual', 'category': 1};
    final menuTransfer = {'icon': AppIcons.icTransfer, 'label': 'Transfer', 'action': 'input_transfer', 'category': 1};
    final menuPengembalianSolar = {'icon': AppIcons.icPengembalianSolar, 'label': 'Pengembalian', 'action': 'input_pengembalian', 'category': 0};
    final menuRiwayatPenerimaan = {'icon': AppIcons.icReportPenerimaan, 'label': 'Laporan Penerimaan', 'action': 'riwayat_penerimaan', 'category': 2};
    final menuRiwayatPengeluaran = {'icon': AppIcons.icReportPengeluaran, 'label': 'Laporan Pengeluaran', 'action': 'riwayat_pengeluaran', 'category': 2};
    final menuRiwayatEBPB = {'icon': AppIcons.icReportEBPB, 'label': 'Laporan E-BPB', 'action': 'riwayat_e_bpb', 'category': 2};
    final menuRiwayatTransfer = {'icon': AppIcons.icReportTransfer, 'label': 'Laporan Transfer', 'action': 'riwayat_transfer', 'category': 2};

    if (user.isKepalaGudang) {
      menuList.addAll([
        menuInputPenerimaan, menuPengembalianSolar, menuInputPengeluaran, menuTransfer, menuInputPengeluaranManual, menuEBPB,
        menuRiwayatPenerimaan, menuRiwayatPengeluaran, menuRiwayatEBPB, menuRiwayatTransfer,
      ]);
    } else if (user.isApprover) {
      menuList.addAll([
        menuRiwayatPenerimaan, menuRiwayatPengeluaran, menuRiwayatEBPB, menuRiwayatTransfer,
      ]);
    }

    availableMenuTabs.clear();

    bool hasPenerimaan = menuList.any((menu) => menu['category'] == 0);
    bool hasPengeluaran = menuList.any((menu) => menu['category'] == 1);
    bool hasLaporan = menuList.any((menu) => menu['category'] == 2);

    if (hasPenerimaan) availableMenuTabs.add({'label': 'Penerimaan', 'index': 0});
    if (hasPengeluaran) availableMenuTabs.add({'label': 'Pengeluaran', 'index': 1});
    if (hasLaporan) availableMenuTabs.add({'label': 'Laporan', 'index': 2});

    if (availableMenuTabs.isNotEmpty) {
      selectedMenuCategory.value = availableMenuTabs.first['index'];
    }
  }

  void handleMenuTap(String action, BuildContext context) async {
    debugPrint("Selected Storage: ${_getStorageCode(selectedStorage.value)}");

    // Cek Koneksi Internet (Khusus untuk menu input)
    if (action == 'input_penerimaan' || action == 'input_pengeluaran' || action == 'input_pengeluaran_manual' || action == 'input_e_bpb' || action == 'input_pengembalian') {
      bool isOnline = await ConnectivityHelper.isConnected();
      if (!isOnline) {
        Get.snackbar(
          "Akses Terbatas (Offline)", 
          "Koneksi internet diperlukan untuk mengakses menu transaksi.",
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          margin: const EdgeInsets.all(16),
        );
        return; // Hentikan navigasi
      }
    }

    switch (action) {
      case 'input_penerimaan': goToPenerimaan(); break;
      case 'input_pengeluaran': Get.toNamed(Routes.PENGELUARAN, arguments: {'isManualInput': false}); break;
      case 'input_pengeluaran_manual': Get.toNamed(Routes.PENGELUARAN, arguments: {'isManualInput': true}); break;
      case 'input_pengembalian': Get.toNamed(Routes.PENGEMBALIAN); break;
      case 'input_transfer': Get.toNamed(Routes.TRANSFER); break;
      case 'input_e_bpb': Get.toNamed(Routes.PENGELUARAN_EBPB); break;
      case 'riwayat_penerimaan': Get.toNamed(Routes.REPORT_PENERIMAAN); break;
      case 'riwayat_pengeluaran': Get.toNamed(Routes.REPORT_PENGELUARAN); break;
      // case 'riwayat_transfer': Get.toNamed(Routes.REPORT_TRANSFER); break;
      case 'riwayat_transfer': _showDevelopmentModal(context); break;
      case 'riwayat_e_bpb': Get.toNamed(Routes.REPORT_EBPB); break;
      default: _showDevelopmentModal(context);
    }
  }

  void _showDevelopmentModal(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return const DialogOnDevelopment();
      },
    );
  }

  void loadStorageLocations(String unitCode, {bool skipTankFetch = false}) {
    storageLocations.clear();
    List<String> formattedList = [];

    for (var unitData in _cachedStorages) {
      for (MasterStorageModel storage in unitData.masterStorage) {
        if (storage.storageStatus == 'Y') {
          formattedList.add("${storage.namaStorage} - ${storage.kodeStorage}");
        }
      }
    }

    if (formattedList.isNotEmpty) {
      storageLocations.addAll(formattedList);

      if (selectedStorage.value == 'Pilih Lokasi Storage' ||
          selectedStorage.value.isEmpty ||
          !storageLocations.contains(selectedStorage.value)) {
        if (skipTankFetch) {
          selectedStorage.value = storageLocations.first;
        } else {
          changeStorageLocation(storageLocations.first);
        }
      } else if (!skipTankFetch) {
        final storageCode = _getStorageCode(selectedStorage.value);
        _fetchManualTanksApi(selectedUnitCode.value, storageCode);
      }
    } else {
      selectedStorage.value = 'Tidak ada Storage';
      _sensorService.iotData.clear();
    }
  }

  void openAppSettingsPage() async {
    await openAppSettings();
    checkAndRequestPermissions();
  }

  void logout() {
    Get.dialog(
      DialogFlexible(
        logo: LottiesHelper().getLottieOnDevelopment(),
        title: "Konfirmasi Keluar",
        message: "Apakah Anda yakin ingin keluar dari aplikasi? Sesi Anda akan diakhiri.",
        secondaryButtonText: "Batal",
        onSecondaryPressed: () => Get.back(),
        primaryButtonText: "Ya, Keluar",
        onPrimaryPressed: () async {
          Get.back();
          // Hanya hapus data auth/token — data tangki dan storage tetap di Hive per user
          await _loginService.clearAuthData();
          Get.offAllNamed(Routes.LOGIN);
        },
      ),
      barrierDismissible: true,
    );
  }

  Future<void> checkAndRequestPermissions() async {
    List<String> currentlyDenied = [];
    var cameraStatus = await Permission.camera.status;
    if (!cameraStatus.isGranted) {
      cameraStatus = await Permission.camera.request();
      if (!cameraStatus.isGranted) currentlyDenied.add('Kamera');
    }
    var locationStatus = await Permission.location.status;
    if (!locationStatus.isGranted) {
      locationStatus = await Permission.location.request();
      if (!locationStatus.isGranted) currentlyDenied.add('Lokasi');
    }
    bool needStoragePermission = true;
    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      if (androidInfo.version.sdkInt >= 29) {
        needStoragePermission = false;
      }
    }
    if (needStoragePermission) {
      var storageStatus = await Permission.storage.status;
      if (!storageStatus.isGranted) {
        storageStatus = await Permission.storage.request();
        if (!storageStatus.isGranted) currentlyDenied.add('Penyimpanan');
      }
    }
    deniedPermissionsList.assignAll(currentlyDenied);
  }

  @override
  void onClose() {
    _connectivitySubscription?.cancel();
    draftSearchController.dispose();
    super.onClose();
  }
}

class _RefreshSyncOutcome {
  final bool allSucceeded;
  final bool anySucceeded;
  final Object? primaryError;

  const _RefreshSyncOutcome({
    required this.allSucceeded,
    required this.anySucceeded,
    this.primaryError,
  });
}