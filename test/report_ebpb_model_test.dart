import 'package:e_fuel/datas/models/report/report_ebpb_model.dart';
import 'package:e_fuel/modules/approval/views/approval_ebpb_view.dart';
import 'package:e_fuel/modules/approval/views/approval_view.dart';
import 'package:e_fuel/modules/report/views/report_ebpb/report_detail_ebpb_view.dart';
import 'package:e_fuel/modules/report/views/report_ebpb/report_ebpb_view.dart';
import 'package:e_fuel/routes/app_pages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReportEbpbModel parsing', () {
    test('parses header list response and totals accurately', () {
      final headerJson = <String, dynamic>{
        'id': 95,
        'no_doc': '01 / E-BPB / AFD TR / 12 / 2026',
        'kode_unit': 'E031',
        'nama_unit': 'Loa Ketiau Estate',
        'date_inbound': '2026-12-02',
        'created_by': 'abdul.rahman',
        'created_at': '2026-12-03T01:41:31.521348',
        'total_details': 2,
        'details': [
          {
            'id': 423,
            'no_doc': 'E031-2-26-12-1584',
            'doc_type': 'FOT',
            'no_io': 'E031KRD901',
            'supir_check': 'HERMANSYAH',
            'estimasi_liter': 50,
            'aktual_liter': 50,
            'varian': 0,
            'ratio': 3,
            'satuan': 'KM',
          },
          {
            'id': 422,
            'no_doc': 'E031-2-26-12-1585',
            'doc_type': 'FOT',
            'no_io': 'E031KRD902',
            'supir_check': 'SUDIRMAN',
            'estimasi_liter': 40,
            'aktual_liter': 40,
            'varian': 0,
            'ratio': 3,
            'satuan': 'KM',
          },
        ],
      };

      final header = ReportEbpbHeaderModel.fromJson(headerJson);

      expect(header.id, 95);
      expect(header.noDoc, '01 / E-BPB / AFD TR / 12 / 2026');
      expect(header.kodeUnit, 'E031');
      expect(header.namaUnit, 'Loa Ketiau Estate');
      expect(header.itemCount, 2);
      expect(header.totalEstimasiLiter, 90);
      expect(header.totalAktualLiter, 90);
    });

    test('parses detail response, sorts approvals Lv1->Lv2->Lv3, and checks Full Approved', () {
      final detailJson = <String, dynamic>{
        'no_doc': '01 / E-BPB / AFD TR / 11 / 2026',
        'unit': 'E031',
        'date_inbound': '2026-11-29',
        'created_by': 'abdul.rahman',
        'created_at': '2026-11-29T09:28:05.531',
        'pdf_url': 'https://digilink.teladanprima.com/api/e_fuel/transaksi-ebpb/export-pdf?no_doc=01',
        'details': [
          {
            'id': 415,
            'no_io': 'E031KRD903',
            'nama_unit': 'DT 04',
            'no_polisi': 'B 9013 SDE',
            'fuel_inbound_open_no_doc': 'E031-2-26-11-1568',
            'supir_check': 'JOHN',
            'tipe_unit_io': 'KD',
            'hm_km_awal': 161978,
            'hm_km_akhir': 162050,
            'varian_liter': 67,
            'ratio': 2.5,
            'satuan': 'KM',
            'kategori_kendaraan': 'INT',
            'jenis_pengeluaran': 'Bon Sementara',
            'estimasi_pengisian_solar': 29,
            'aktual_pengisian_solar': 96,
          },
        ],
        'approvals': [
          {
            'level': 'fuel_level_3',
            'title': 'Manager',
            'status_approve': 'APPROVED',
            'tgl_approve': '2026-11-29',
            'catatan': 'approve',
            'is_sign': true,
          },
          {
            'level': 'fuel_level_2',
            'title': 'Kasie',
            'status_approve': 'APPROVED',
            'tgl_approve': '2026-11-29',
            'catatan': 'approve',
            'is_sign': true,
          },
          {
            'level': 'fuel_level_1',
            'title': 'Kerani',
            'status_approve': 'APPROVED',
            'tgl_approve': '2026-11-29',
            'catatan': '',
            'is_sign': true,
          },
        ],
      };

      final detail = ReportEbpbDetailModel.fromJson(detailJson);

      expect(detail.noDoc, '01 / E-BPB / AFD TR / 11 / 2026');
      expect(detail.isFullApproved, isTrue);
      expect(detail.details.length, 1);
      expect(detail.details.first.namaUnit, 'DT 04');
      expect(detail.details.first.aktualLiter, 96);
      expect(detail.approvals.map((a) => a.level).toList(), [
        'fuel_level_1',
        'fuel_level_2',
        'fuel_level_3',
      ]);
      expect(detail.approvals.first.title, 'Asst. Traksi');
    });

    test('registers Laporan E-BPB & Detail routes and compiles modern views', () {
      final routeNames = AppPages.routes.map((r) => r.name).toSet();
      expect(routeNames.contains(Routes.REPORT_EBPB), isTrue);
      expect(routeNames.contains(Routes.REPORT_DETAIL_EBPB), isTrue);
      expect(const ApprovalView(), isNotNull);
      expect(const ApprovalEbpbView(), isNotNull);
      expect(const ReportEbpbView(), isNotNull);
      expect(const ReportDetailEbpbView(), isNotNull);
    });
  });
}
