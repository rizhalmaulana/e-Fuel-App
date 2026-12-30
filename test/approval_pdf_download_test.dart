import 'dart:io';

import 'package:e_fuel/datas/constant/url_api_static.dart';
import 'package:e_fuel/modules/approval/services/approval_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Approval PDF Download Request & Validation', () {
    test('BAST PDF memakai path parameter /{no_doc} tanpa query param', () {
      const noDoc = 'E031-1-26-12-0964';
      final req = ApprovalService.buildPdfDownloadRequest(noDoc, isEbpb: false);

      expect(
        req.url,
        '${UrlApiStatic.API_END_POINT}${UrlApiStatic.API_EXPORT_PDF_DOC}/E031-1-26-12-0964',
      );
      expect(req.queryParameters, isNull);
    });

    test('E-BPB PDF memakai query parameter ?no_doc=... tanpa path param', () {
      const noDoc = '01 / E-BPB / AFD TR / 12 / 2026';
      final req = ApprovalService.buildPdfDownloadRequest(noDoc, isEbpb: true);

      expect(
        req.url,
        '${UrlApiStatic.API_END_POINT}${UrlApiStatic.API_EXPORT_EBPB_PDF_DOC}',
      );
      expect(req.queryParameters, {'no_doc': noDoc});
    });

    test('buildSafePdfFileName membersihkan spasi dan garis miring', () {
      expect(
        ApprovalService.buildSafePdfFileName(
          '01 / E-BPB / AFD TR / 12 / 2026',
          isEbpb: true,
        ),
        'EBPB_01_E-BPB_AFD_TR_12_2026.pdf',
      );
      expect(
        ApprovalService.buildSafePdfFileName(
          'E031-1-26-12-0964',
          isEbpb: false,
        ),
        'BAST_E031-1-26-12-0964.pdf',
      );
    });

    test('isValidPdfFile memverifikasi header %PDF dan menolak HTML/kosong', () async {
      final tempDir = await Directory.systemTemp.createTemp('efuel_pdf_test_');
      try {
        final validPdf = File('${tempDir.path}/valid.pdf');
        await validPdf.writeAsBytes('%PDF-1.4\n1 0 obj\n'.codeUnits);
        expect(await ApprovalService.isValidPdfFile(validPdf), isTrue);

        final invalidHtml = File('${tempDir.path}/error.pdf');
        await invalidHtml.writeAsString('<html><body>404 Not Found</body></html>');
        expect(await ApprovalService.isValidPdfFile(invalidHtml), isFalse);

        final emptyFile = File('${tempDir.path}/empty.pdf');
        await emptyFile.writeAsBytes(<int>[]);
        expect(await ApprovalService.isValidPdfFile(emptyFile), isFalse);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });

    test('upload-signature-security dan transaksi-ebpb/detail memakai query param tanpa /{no_doc}', () {
      const noDocBast = 'E031-1-26-12-0957';
      const noDocEbpb = '01 / E-BPB / AFD TR / 12 / 2026';

      expect(
        UrlApiStatic.buildDynamicUrl(
          UrlApiStatic.API_POST_SIGNATURE_SECURITY,
          noDoc: noDocBast,
        ),
        '${UrlApiStatic.API_END_POINT}${UrlApiStatic.API_POST_SIGNATURE_SECURITY}',
      );

      expect(
        UrlApiStatic.buildDynamicUrl(
          UrlApiStatic.API_GET_TRANSACTION_DETAIL_EBPB,
          noDoc: noDocEbpb,
        ),
        '${UrlApiStatic.API_END_POINT}${UrlApiStatic.API_GET_TRANSACTION_DETAIL_EBPB}',
      );
    });
  });
}
