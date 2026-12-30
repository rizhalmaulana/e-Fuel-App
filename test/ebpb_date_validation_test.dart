import 'package:flutter_test/flutter_test.dart';
import 'package:e_fuel/datas/models/pengeluaran/pengeluaran_outstanding_model.dart';
import 'package:e_fuel/modules/pengeluaran/controllers/pengeluaran_e_bpb_controller.dart';

void main() {
  final todayRef = DateTime(2026, 12, 3, 10, 30);

  group('PengeluaranEBpbController.evaluateDateValidation', () {
    test('allows selecting today in PROD when no older outstanding date exists', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-03',
        outstandingItems: [
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-12-03',
            totalTransaksi: 2,
          ),
        ],
        currentDate: todayRef,
        isProduction: true,
      );

      expect(result.isBlocked, isFalse);
      expect(result.message, isEmpty);
    });

    test('allows selecting today in PROD when outstanding list is empty', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-03',
        outstandingItems: const [],
        currentDate: todayRef,
        isProduction: true,
      );

      expect(result.isBlocked, isFalse);
      expect(result.message, isEmpty);
    });

    test('temporarily allows selecting today/newer date even in PROD while sequential validation is disabled', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-03',
        outstandingItems: [
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-12-02',
            totalTransaksi: 1,
          ),
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-11-05',
            totalTransaksi: 4,
          ),
        ],
        currentDate: todayRef,
        isProduction: true,
      );

      expect(PengeluaranEBpbController.kEnforceSequentialOldestDateValidation, isFalse);
      expect(result.isBlocked, isFalse);
      expect(result.message, isEmpty);
    });

    test('blocks selecting today in PROD when sequential validation is re-enabled and older outstanding date exists', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-03',
        outstandingItems: [
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-12-02',
            totalTransaksi: 1,
          ),
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-11-05',
            totalTransaksi: 4,
          ),
        ],
        currentDate: todayRef,
        isProduction: true,
        enforceSequentialOldestDate: true,
      );

      expect(result.isBlocked, isTrue);
      expect(
        result.message,
        'Selesaikan E-BPB tanggal terlama (05/11/2026) terlebih dahulu.',
      );
    });

    test('blocks newer past date (02/12) in PROD when sequential validation is re-enabled and older date (05/11) is still outstanding', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-02',
        outstandingItems: [
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-12-02',
            totalTransaksi: 1,
          ),
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-11-29',
            totalTransaksi: 4,
          ),
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-11-05',
            totalTransaksi: 4,
          ),
        ],
        currentDate: todayRef,
        isProduction: true,
        enforceSequentialOldestDate: true,
      );

      expect(result.isBlocked, isTrue);
      expect(result.message, contains('05/11/2026'));
    });

    test('allows oldest outstanding past date (05/11) in PROD', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-11-05',
        outstandingItems: [
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-12-02',
            totalTransaksi: 1,
          ),
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-11-05',
            totalTransaksi: 4,
          ),
        ],
        currentDate: todayRef,
        isProduction: true,
      );

      expect(result.isBlocked, isFalse);
      expect(result.message, isEmpty);
    });

    test('blocks future date cleanly in PROD', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-04',
        outstandingItems: const [],
        currentDate: todayRef,
        isProduction: true,
      );

      expect(result.isBlocked, isTrue);
      expect(result.message, 'E-BPB untuk tanggal mendatang belum dapat dibuat.');
    });

    test('ignores outstanding entry with totalTransaksi == 0 in PROD', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-03',
        outstandingItems: [
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-11-05',
            totalTransaksi: 0,
          ),
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-12-03',
            totalTransaksi: 1,
          ),
        ],
        currentDate: todayRef,
        isProduction: true,
      );

      expect(result.isBlocked, isFalse);
    });

    test('disables older-date blocking completely in DEV/LOKAL mode', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-03',
        outstandingItems: [
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-11-05',
            totalTransaksi: 4,
          ),
        ],
        currentDate: todayRef,
        isProduction: false,
      );

      expect(result.isBlocked, isFalse);
      expect(result.message, isEmpty);
    });

    test('disables future-date blocking completely in DEV/LOKAL mode', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-10',
        outstandingItems: [
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-11-05',
            totalTransaksi: 4,
          ),
        ],
        currentDate: todayRef,
        isProduction: false,
      );

      expect(result.isBlocked, isFalse);
      expect(result.message, isEmpty);
    });
  });
}
