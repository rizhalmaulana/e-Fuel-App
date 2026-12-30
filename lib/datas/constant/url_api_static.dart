import '../../configs/app_config.dart';

class UrlApiStatic {
  /// Base API Endpoint disinkronkan otomatis dari AppConfig (Single Source of Truth).
  /// Cukup ubah `AppConfig.currentEnv` untuk beralih antara PROD, DEV, atau LOKAL.

  static String get API_END_POINT => AppConfig.baseUrl;
  static String TOKEN_API_KEY = r"Xy9$2fG7!LpQz#8VmRt6&NsWb@3KdEj4UhPoYxCq";

  static bool get isProd => AppConfig.isProd;

  static String buildDynamicUrl(String basePath, {String? noDoc}) {
    String fullUrl = API_END_POINT + basePath;
    if (basePath.contains('/transaksi-ebpb/export-pdf') ||
        basePath.contains('/transaksi-ebpb/detail') ||
        basePath.contains('/transaksi-approval/upload-signature-security')) {
      // Backend PROD & DEV selalu memakai query parameter ?no_doc=...
      return fullUrl;
    }
    if (basePath.contains('/inbound-all-approved/export-pdf')) {
      // Backend PROD & DEV selalu memakai path parameter /{no_doc}
      if (noDoc != null && noDoc.isNotEmpty) {
        final encoded = Uri.encodeComponent(noDoc);
        return fullUrl.endsWith('/') ? "$fullUrl$encoded" : "$fullUrl/$encoded";
      }
      return fullUrl;
    }
    if (isProd && noDoc != null && noDoc.isNotEmpty) {
      if (!fullUrl.endsWith('/')) {
        fullUrl += '/';
      }
      return fullUrl + noDoc;
    }
    return fullUrl;
  }

  // POST
  static String API_PAIR_AUTH = '/authentifikasi/pair';
  static String API_CREATE_INBOUND_OPEN = '/e_fuel/inbound-open/create'; // Create Inbound Penerimaan
  static String API_CREATE_INBOUND_TANK = '/e_fuel/inbound-open/create-tank-inbound';
  static String API_CREATE_INBOUND_FOT = '/e_fuel/inbound-open/create-fot'; // Create Inbound Pengeluaran
  static String API_CREATE_KONFIGURASI_APPROVAL = '/e_fuel/konfigurasi-approval/create';
  static String API_CREATE_TRANSACTION_APPROVAL = '/e_fuel/transaksi-approval/create';
  static String API_POST_FCM_TOKEN = '/absensi/user-devices';
  static String API_POST_SIGNATURE_APPROVAL = '/e_fuel/transaksi-approval/upload-signature';
  static String API_POST_SIGNATURE_SECURITY = '/e_fuel/transaksi-approval/upload-signature-security/';
  static String API_POST_IMAGE_PENGELUARAN = '/e_fuel/inbound-open/upload-photos/';
  static String API_POST_ACTUAL_LITER_PENGELUARAN = '/e_fuel/inbound-open/update-aktual-liter/';
  static String API_POST_ACTUAL_LITER_PENGELUARAN_BPB = '/e_fuel/inbound-open/aktual-liter-bpb';

  // EBPB
  static String API_GET_TRANSACTION_LIST_EBPB = '/e_fuel/transaksi-ebpb/list'; // Mengambil Transkasi Approval EBPB
  static String API_GET_APPROVAL_LIST_EBPB = '/e_fuel/transaksi-approval-ebpb/list'; // Mengambil Transkasi Approval EBPB
  static String API_CREATE_TRANSACTION_EBPB_APPROVAL = '/e_fuel/transaksi-approval-ebpb/create';
  static String API_UPLOAD_SIGNATURE_EBPB = '/e_fuel/transaksi-approval-ebpb/upload-signature';
  static String API_UPDATE_STATUS_EBPB = '/e_fuel/transaksi-approval-ebpb/update-status';

  static String API_CREATE_TRANSACTION_EBPB = '/e_fuel/transaksi-ebpb/create';
  static String API_GET_TRANSACTION_DETAIL_EBPB = '/e_fuel/transaksi-ebpb/detail';
  static String API_EXPORT_EBPB_PDF_DOC = '/e_fuel/transaksi-ebpb/export-pdf';

  // TRANSFER SOLAR ALAT BERAT
  static String API_GET_LIST_ALAT_BERAT = '/e_fuel/inbound-open/list-pengeluaran-alat-berat';
  // static String API_GET_DETAIL_ALAT_BERAT = '/e_fuel/inbound-open/detail-transfer-solar/{no_doc}';
  static String API_CREATE_TRANSFER_SOLAR = '/e_fuel/inbound-open/create-transfer-solar';

  // PENGEMBALIAN SOLAR
  static String API_GET_LIST_PENGEMBALIAN_SOLAR = '/e_fuel/inbound-open/list-pengembalian-solar';
  static String API_CREATE_PENGEMBALIAN_SOLAR = '/e_fuel/inbound-open/create-pengembalian-solar';

  // GET
  static String API_GET_UNIT = '/unit-list';
  static String API_GET_INBOUND_OPEN_LIST = '/e_fuel/inbound-open/list';
  static String API_GET_KONFIGURASI_APPROVAL_LIST = '/e_fuel/konfigurasi-approval/list';
  static String API_GET_TRANSACTION_APPROVAL_LIST = '/e_fuel/transaksi-approval/list';
  static String API_GET_LITER_KABLIBRASI = '/e_fuel/master-kalibrasi/get-liter';
  static String API_GET_INBOUND_OPEN_DETAIL = '/e_fuel/fuel-inbound-open/detail';
  static String API_GET_DETAIL_PENGELUARAN = '/e_fuel/fuel-inbound-open/detail-pengeluaran/';
  static String API_GET_OUTSTANDING_INBOUND_OPEN = '/e_fuel/inbound-open/outstanding';
  static String API_GET_ALL_TRANSACTION_LIST = '/e_fuel/inbound-open/list-by-date';
  static String API_GET_DETAIL_DOC_FULL_APPROVED = '/e_fuel/inbound-all-approved/detail/';

  // static String API_GET_MASTER_STORAGE = '/e_fuel/masterstorage';
  // static String API_GET_MASTER_TANK = '/e_fuel/mastersolartank';
  static String API_GET_MASTER_KATEGORI_KENDARAAN = '/e_fuel/master-kategori-kendaraan/list';
  static String API_GET_MASTER_IO_TAMU = '/e_fuel/master-io/tamu/list';
  static String API_GET_CHILD_UNIT_TO_STORAGE = '/e_fuel/cunitstorage';
  static String API_GET_CHILD_STORAGE_TO_TANK = '/e_fuel/cstoragetank';
  static String API_GET_CHILD_DETAIL_STORAGE_TANK = '/e_fuel/cdetailstoragetank';
  static String API_GET_TRANSACTION_PENGELUARAN_DAILY = '/e_fuel/transaksi-fot/daily';

  static String API_GET_MASTER_IO_LIST = '/e_fuel/master-io/list';
  static String API_GET_MASTER_IO_VENDOR_LIST = '/e_fuel/master-io/vendor/list';
  static String API_GET_MASTER_IO_DETAIL = '/e_fuel/master-io/';
  static String API_EXPORT_PDF_DOC = '/e_fuel/inbound-all-approved/export-pdf';

  // Get Current Stock Tank
  // static String API_GET_LAST_STOCK = '/e_fuel/last-stock'; // Get Latest Stock for Penerimaan

  static String API_GET_TANK_STOCK_LIST = '/e_fuel/tank-stock/list'; // Get All Stock
  static String API_GET_LATEST_STORAGE_STOCK = '/e_fuel/storage-stock/latest-volume'; // Get Latest Tank Stock Pengeluaran
  static String API_GET_LATEST_TANK_STOCK = '/e_fuel/tank-stock/latest-volume'; // Get Latest Tank Stock Pengeluaran
  static String API_GET_FLOW_IN = '/e_fuel/tank-stock/flow-in'; // Get Traffic Stock Penerimaan
  static String API_GET_FLOW_OUT = '/e_fuel/tank-stock/flow-out'; // Get Traffic Stock Pengeluaran

  static String API_GET_UNIT_PER_AREA = '/absensi/units/same-area/{kode_unit}';

  // GET DATA FROM DBK
  static String API_GET_EMPLOYEE_DBK = '/Employee/GetAllPaged';

  // PUT
  // static String API_UPDATE_STATUS_DOC_INBOUND = '/e_fuel/inbound-open/update-status/{no_doc}';
  static String API_UPDATE_STATUS_TRANSACTION_APPROVAL = '/e_fuel/transaksi-approval/update-status/';
  static String API_UPDATE_STATUS_TRANSACTION_APPROVAL_BPB = '/e_fuel/transaksi-approval/update-status-bpb';
}