import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../datas/models/report/report_ebpb_model.dart';
import '../../auth/services/login_service.dart';
import '../../home/controllers/home_controller.dart';
import '../services/report_api_service.dart';

class ReportEbpbController extends GetxController {
  final ReportApiService _apiService = ReportApiService();
  final LoginService _loginService = Get.find<LoginService>();

  final title = 'Laporan E-BPB'.obs;
  final selectedDate = ''.obs; // Kosong = semua tanggal
  final searchQuery = ''.obs;
  final searchController = TextEditingController();

  final isLoading = false.obs;
  final ebpbList = <ReportEbpbHeaderModel>[].obs;

  String get activeKodeUnit {
    if (Get.isRegistered<HomeController>()) {
      final homeUnit = Get.find<HomeController>().selectedUnitCode.value.trim();
      if (homeUnit.isNotEmpty) return homeUnit;
    }
    return _loginService.getCurrentAuth()?.currentKodeUnit ?? '';
  }

  List<ReportEbpbHeaderModel> get filteredList {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return ebpbList;
    return ebpbList.where((item) {
      if (item.noDoc.toLowerCase().contains(q)) return true;
      if (item.createdBy.toLowerCase().contains(q)) return true;
      if (item.namaUnit.toLowerCase().contains(q)) return true;
      if (item.dateInbound.toLowerCase().contains(q)) return true;
      return item.details.any(
        (d) =>
            d.noIo.toLowerCase().contains(q) ||
            d.supirCheck.toLowerCase().contains(q) ||
            d.noDoc.toLowerCase().contains(q),
      );
    }).toList();
  }

  int get totalDetailItems =>
      filteredList.fold(0, (sum, item) => sum + item.itemCount);

  double get totalAktualLiter =>
      filteredList.fold(0, (sum, item) => sum + item.totalAktualLiter);

  @override
  void onInit() {
    super.onInit();
    fetchEbpbList();
  }

  Future<void> pickDate(BuildContext context) async {
    DateTime initialDate = DateTime.now();
    if (selectedDate.value.isNotEmpty) {
      initialDate =
          DateTime.tryParse(selectedDate.value) ?? DateTime.now();
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      final formatted = DateFormat('yyyy-MM-dd').format(picked);
      if (selectedDate.value != formatted) {
        selectedDate.value = formatted;
        await fetchEbpbList();
      }
    }
  }

  Future<void> clearDateFilter() async {
    if (selectedDate.value.isEmpty) return;
    selectedDate.value = '';
    await fetchEbpbList();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  Future<void> fetchEbpbList() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final data = await _apiService.getEbpbList(
        dateInbound: selectedDate.value.isEmpty ? null : selectedDate.value,
        kodeUnit: activeKodeUnit,
      );
      ebpbList.assignAll(data);
    } catch (e) {
      debugPrint('Error fetching laporan E-BPB: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
