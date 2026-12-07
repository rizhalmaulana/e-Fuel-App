import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e_fuel/modules/transactions/penerimaan/services/penerimaan_api_service.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import '../../../datas/constant/url_api_static.dart';
import '../../../datas/models/approval/transaction_approval_model.dart';
import '../../../datas/network/api_client_network.dart';
import '../../auth/services/login_service.dart';

class ApprovalService {
  final LoginService _loginService = Get.find<LoginService>();
  final ApiClientNetwork _apiClient = ApiClientNetwork();
  final PenerimaanApiService _penerimaanApiService = PenerimaanApiService();

  Future<List<TransactionApprovalModel>> getApprovalList({
    String? levelApproval,
    required String kodeUnit,
    String? statusApprove,
    String? transactionType,
    String? noBast,
  }) async {
    try {
      final auth = _loginService.getCurrentAuth();
      final response = await _apiClient.dio.get(
        UrlApiStatic.API_GET_TRANSACTION_APPROVAL_LIST,
        queryParameters: {
          'kode_unit': kodeUnit,
          if (statusApprove != null) 'status_approve': statusApprove,
          if (transactionType != null) 'transaction_type': transactionType,
          if (noBast != null) 'no_bast': noBast, // 🟢 TAMBAHAN BARU
        },
        options: Options(
          headers: {
            "Authorization": "Bearer ${auth?.access ?? ''}",
            "Accept": "application/json",
          },
        ),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((e) => TransactionApprovalModel.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      _logError("getApprovalList", e);
      return [];
    }
  }

  /// Menyusun URL & query parameter yang sesuai dengan kontrak backend PROD/DEV
  /// untuk unduh PDF BAST (path param) dan PDF E-BPB (query param).
  static ({String url, Map<String, dynamic>? queryParameters}) buildPdfDownloadRequest(
    String noDoc, {
    required bool isEbpb,
  }) {
    final endpoint = isEbpb
        ? UrlApiStatic.API_EXPORT_EBPB_PDF_DOC
        : UrlApiStatic.API_EXPORT_PDF_DOC;
    final url = UrlApiStatic.buildDynamicUrl(endpoint, noDoc: noDoc);
    final queryParams = isEbpb ? <String, dynamic>{'no_doc': noDoc} : null;
    return (url: url, queryParameters: queryParams);
  }

  static String buildSafePdfFileName(String noDoc, {required bool isEbpb}) {
    final safeDocName = noDoc
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    final prefix = isEbpb ? 'EBPB' : 'BAST';
    return '${prefix}_${safeDocName.isEmpty ? 'DOKUMEN' : safeDocName}.pdf';
  }

  static Future<bool> isValidPdfFile(File file) async {
    if (!await file.exists()) return false;
    final length = await file.length();
    if (length < 5) return false;
    final raf = await file.open();
    try {
      final header = await raf.read(4);
      return header.length == 4 &&
          header[0] == 0x25 && // %
          header[1] == 0x50 && // P
          header[2] == 0x44 && // D
          header[3] == 0x46;   // F
    } finally {
      await raf.close();
    }
  }

  Future<String?> downloadPdfDocument(String noDoc, {bool isEbpb = false}) async {
    try {
      final auth = _loginService.getCurrentAuth();
      final request = buildPdfDownloadRequest(noDoc, isEbpb: isEbpb);

      // Gunakan direktori penyimpanan app yang selalu writable tanpa bentrok
      // Scoped Storage Android 11-14+ (dan didukung FileProvider OpenFilex).
      Directory? baseDir;
      if (Platform.isAndroid) {
        baseDir = await getExternalStorageDirectory() ??
            await getApplicationDocumentsDirectory();
      } else {
        baseDir = await getApplicationDocumentsDirectory();
      }

      final targetDir = Directory('${baseDir.path}/Documents');
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      final fileName = buildSafePdfFileName(noDoc, isEbpb: isEbpb);
      final savePath = '${targetDir.path}/$fileName';

      final response = await _apiClient.dio.download(
        request.url,
        savePath,
        queryParameters: request.queryParameters,
        options: Options(
          headers: {
            "Authorization": "Bearer ${auth?.access ?? ''}",
            "Accept": "application/pdf, */*",
          },
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      final savedFile = File(savePath);
      if (response.statusCode == 200 && await isValidPdfFile(savedFile)) {
        // Best-effort salin juga ke folder Download publik jika diizinkan OS
        if (Platform.isAndroid) {
          try {
            final publicDownload = Directory('/storage/emulated/0/Download');
            if (await publicDownload.exists()) {
              await savedFile.copy('${publicDownload.path}/$fileName');
            }
          } catch (_) {
            // Di Android 11+ Scoped Storage bisa menolak akses langsung ke /Download;
            // file tetap aman di savePath & langsung terbuka lewat OpenFilex.
          }
        }
        print("✅ Berhasil download PDF: $savePath");
        return savePath;
      }

      if (await savedFile.exists()) {
        try {
          await savedFile.delete();
        } catch (_) {}
      }
      print("⚠️ Response PDF tidak valid (status=${response.statusCode}) untuk $noDoc");
      return null;
    } catch (e) {
      print("⚠️ [downloadPdfDocument] Gagal unduh PDF ($noDoc): $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> getInboundOpenDetail(String noDoc) async {
    try {
      final auth = _loginService.getCurrentAuth();
      String url = UrlApiStatic.buildDynamicUrl(UrlApiStatic.API_GET_INBOUND_OPEN_DETAIL, noDoc: noDoc);

      final response = await _apiClient.dio.get(
        url,
        queryParameters: {
          'no_doc': noDoc,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer ${auth?.access ?? ''}",
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['data'];
      }
      return null;
    } catch (e) {
      _logError("getInboundOpenDetail", e);
      return null;
    }
  }

  Future<Map<String, dynamic>?> getEbpbDetail(String noDoc) async {
    try {
      final auth = _loginService.getCurrentAuth();
      final String url = UrlApiStatic.buildDynamicUrl(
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
            "Authorization": "Bearer ${auth?.access ?? ''}",
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      _logError("getEbpbDetail", e);
      return null;
    }
  }

  Future<bool> submitPenerimaanApprovalDecision({
    required String noDoc,
    required String levelApproval,
    required String status,
    required String note,
    File? signature,
  }) async {
    try {
      await _penerimaanApiService.updateStatusTransactionApprovalService(
        noDoc: noDoc,
        levelApproval: levelApproval,
        statusApprove: status,
        catatan: note,
        isSign: signature != null,
        isPartnerSign: false,
      );

      if (status == 'APPROVED' && signature != null) {
        await _penerimaanApiService.uploadSignatureTransactionApprovalService(
            noDoc: noDoc,
            levelApproval: levelApproval,
            imageSign1: signature,
            imageSign2: signature
        );
      }

      return true;
    } catch (e) {
      _logError("submitPenerimaanApprovalDecision", e);
      return false;
    }
  }

  Future<List<dynamic>> getApprovalListEbpb({
    required String kodeUnit,
    required String levelApproval,
    required String statusApprove,
  }) async {
    try {
      final loginService = Get.find<LoginService>();
      final token = loginService.getCurrentAuth()?.access ?? '';

      final response = await _apiClient.dio.get(
        UrlApiStatic.API_END_POINT + UrlApiStatic.API_GET_APPROVAL_LIST_EBPB,
        queryParameters: {
          'kode_unit': kodeUnit,
          if (levelApproval.trim().isNotEmpty)
            'level_approval': levelApproval.trim(),
          if (statusApprove.trim().isNotEmpty)
            'status_approve': statusApprove.trim(),
        },
        options: Options(
          headers: {"Authorization": "Bearer $token"},
        ),
      );

      if (response.statusCode == 200) {
        if (response.data is List) {
          return response.data;
        } else if (response.data['data'] != null) {
          return response.data['data'];
        }
      }
      return [];
    } catch (e) {
      _logError("getApprovalListEbpb", e);
      rethrow;
    }
  }

  void _logError(String context, dynamic e) {
    if (e is DioException) {
      // Cek jika error murni karena masalah jaringan atau timeout
      bool isNetworkError = e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.unknown; // Connection reset by peer sering masuk ke unknown

      if (isNetworkError) {
        print("⚠️ [ApprovalService] Gagal ke server (Timeout), beralih ke data lokal.");
        throw Exception("NETWORK_TIMEOUT");
      }
    } else {
      print("⚠️ [$context] Unexpected Error: $e");
    }
  }
}