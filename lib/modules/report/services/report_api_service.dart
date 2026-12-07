import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../../datas/constant/url_api_static.dart';
import '../../../datas/models/report/report_ebpb_model.dart';
import '../../../datas/models/report/report_transaction_model.dart';
import '../../../datas/network/api_client_network.dart';
import '../../auth/services/login_service.dart';
import 'package:hive/hive.dart';

class ReportApiService {
  final ApiClientNetwork _apiClient = ApiClientNetwork();
  final LoginService _loginService = Get.find<LoginService>();

  Future<List<ReportTransactionModel>> getAllTransactions({
    required String startDate,
    required String endDate,
    required String transactionType,
  }) async {
    final auth = _loginService.getCurrentAuth();
    final token = auth?.access ?? '';
    final kodeUnit = auth?.currentKodeUnit ?? '';
    final cacheKey = 'report_cache_${transactionType}_$kodeUnit';

    try {
      final response = await _apiClient.dio.get(
        UrlApiStatic.API_END_POINT + UrlApiStatic.API_GET_ALL_TRANSACTION_LIST,
        queryParameters: {
          'start_date': startDate,
          'end_date': endDate,
          'kode_unit': kodeUnit,
          'transaction_type': transactionType,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      if (response.statusCode == 200) {
        List dataRaw = [];

        if (response.data is List) {
          dataRaw = response.data;
        } else if (response.data is Map && response.data['data'] != null) {
          dataRaw = response.data['data'];
        }

        try {
          var box = await Hive.openBox('report_cache_box');
          await box.put(cacheKey, dataRaw);
        } catch (e) {
          print("⚠️ Gagal menyimpan cache: $e");
        }

        return dataRaw.map((e) => ReportTransactionModel.fromJson(e)).toList();
      } else {
        print("🔴 [API ERROR] Status Code bukan 200. Memuat dari cache...");
        return _loadFromCache(cacheKey);
      }
    } catch (e) {
      print("🔴 [API EXCEPTION] Error fetching report: $e. Memuat dari cache...");
      return _loadFromCache(cacheKey);
    }
  }

  Future<List<ReportTransactionModel>> _loadFromCache(String cacheKey) async {
    try {
      var box = await Hive.openBox('report_cache_box');
      List? cachedData = box.get(cacheKey);
      
      if (cachedData != null && cachedData.isNotEmpty) {
        // Hindari menampilkan Get.snackbar langsung dari layer API service agar
        // tidak membajak Get.back() / overlay di halaman laporan.
        List<Map<String, dynamic>> mapData = cachedData.map((e) => Map<String, dynamic>.from(e)).toList();
        return mapData.map((e) => ReportTransactionModel.fromJson(e)).toList();
      }
    } catch (cacheError) {
      print("🔴 Gagal membaca cache: $cacheError");
    }
    return [];
  }

  Future<Map<String, dynamic>?> getDetailPenerimaanApproved(String noDoc) async {
    final auth = _loginService.getCurrentAuth();
    final token = auth?.access ?? '';

    try {
      final String url = UrlApiStatic.buildDynamicUrl(
        UrlApiStatic.API_GET_DETAIL_DOC_FULL_APPROVED,
        noDoc: noDoc,
      );
      final response = await _apiClient.dio.get(
        url,
        queryParameters: {
          'no_doc': noDoc,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['data'];
      }
      return null;
    } catch (e) {
      print("🔴 [API EXCEPTION] Error fetching detail report: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> getDetailPengeluaran(String noDoc) async {
    final auth = _loginService.getCurrentAuth();
    final token = auth?.access ?? '';

    try {
      final String url = UrlApiStatic.buildDynamicUrl(
        UrlApiStatic.API_GET_INBOUND_OPEN_DETAIL,
        noDoc: noDoc,
      );

      final response = await _apiClient.dio.get(
        url,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['data'];
      }
      return null;
    } catch (e) {
      print("🔴 [API EXCEPTION] Error fetching detail pengeluaran: $e");
      return null;
    }
  }

  Future<List<ReportEbpbHeaderModel>> getEbpbList({
    String? dateInbound,
    String? kodeUnit,
  }) async {
    final auth = _loginService.getCurrentAuth();
    final token = auth?.access ?? '';
    final resolvedUnit = (kodeUnit != null && kodeUnit.trim().isNotEmpty)
        ? kodeUnit.trim()
        : (auth?.currentKodeUnit ?? '');
    final trimmedDate = dateInbound?.trim() ?? '';
    final cacheKey = 'report_cache_ebpb_${resolvedUnit}_$trimmedDate';

    try {
      final response = await _apiClient.dio.get(
        UrlApiStatic.API_END_POINT + UrlApiStatic.API_GET_TRANSACTION_LIST_EBPB,
        queryParameters: {
          if (resolvedUnit.isNotEmpty) 'kode_unit': resolvedUnit,
          if (trimmedDate.isNotEmpty) 'date_inbound': trimmedDate,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        List dataRaw = [];
        if (response.data is List) {
          dataRaw = response.data;
        } else if (response.data is Map && response.data['data'] is List) {
          dataRaw = response.data['data'];
        }

        try {
          final box = await Hive.openBox('report_cache_box');
          await box.put(cacheKey, dataRaw);
        } catch (e) {
          print('⚠️ Gagal menyimpan cache E-BPB: $e');
        }

        return dataRaw
            .whereType<Map>()
            .map((e) => ReportEbpbHeaderModel.fromJson(
                  Map<String, dynamic>.from(e),
                ))
            .toList();
      }
      return _loadEbpbFromCache(cacheKey);
    } catch (e) {
      print('🔴 [API EXCEPTION] Error fetching E-BPB list: $e');
      return _loadEbpbFromCache(cacheKey);
    }
  }

  Future<List<ReportEbpbHeaderModel>> _loadEbpbFromCache(String cacheKey) async {
    try {
      final box = await Hive.openBox('report_cache_box');
      final cachedData = box.get(cacheKey);
      if (cachedData is List && cachedData.isNotEmpty) {
        return cachedData
            .whereType<Map>()
            .map((e) => ReportEbpbHeaderModel.fromJson(
                  Map<String, dynamic>.from(e),
                ))
            .toList();
      }
    } catch (e) {
      print('🔴 Gagal membaca cache E-BPB: $e');
    }
    return [];
  }

  Future<ReportEbpbDetailModel?> getEbpbDetail(String noDoc) async {
    final auth = _loginService.getCurrentAuth();
    final token = auth?.access ?? '';

    try {
      final url = UrlApiStatic.buildDynamicUrl(
        UrlApiStatic.API_GET_TRANSACTION_DETAIL_EBPB,
        noDoc: noDoc,
      );
      final response = await _apiClient.dio.get(
        url,
        queryParameters: {
          'no_doc': noDoc,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data is Map) {
        final raw = Map<String, dynamic>.from(response.data as Map);
        final payload =
            raw['data'] is Map ? Map<String, dynamic>.from(raw['data']) : raw;
        return ReportEbpbDetailModel.fromJson(payload);
      }
      return null;
    } catch (e) {
      print('🔴 [API EXCEPTION] Error fetching detail E-BPB: $e');
      return null;
    }
  }
}