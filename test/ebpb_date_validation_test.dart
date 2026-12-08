import 'package:flutter_test/flutter_test.dart';
import 'package:e_fuel/datas/models/pengeluaran/pengeluaran_outstanding_model.dart';
import 'package:e_fuel/modules/pengeluaran/controllers/pengeluaran_e_bpb_controller.dart';

void main() {
  final todayRef = DateTime(2026, 12, 3, 10, 30);

  group('PengeluaranEBpbController.evaluateDateValidation', () {
    test('allows selecting today when no older outstanding date exists', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-03',
        outstandingItems: [
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-12-03',
            totalTransaksi: 2,
          ),
        ],
        currentDate: todayRef,
      );

      expect(result.isBlocked, isFalse);
      expect(result.message, isEmpty);
    });

    test('allows selecting today when outstanding list is empty', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-03',
        outstandingItems: const [],
        currentDate: todayRef,
      );

      expect(result.isBlocked, isFalse);
      expect(result.message, isEmpty);
    });

    test('blocks selecting today when older outstanding date exists', () {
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
      );

      expect(result.isBlocked, isTrue);
      expect(
        result.message,
        'Selesaikan E-BPB tanggal terlama (05/11/2026) terlebih dahulu.',
      );
    });

    test('blocks newer past date (02/12) when older date (05/11) is still outstanding', () {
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
      );

      expect(result.isBlocked, isTrue);
      expect(result.message, contains('05/11/2026'));
    });

    test('allows oldest outstanding past date (05/11)', () {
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
      );

      expect(result.isBlocked, isFalse);
      expect(result.message, isEmpty);
    });

    test('blocks future date cleanly', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-04',
        outstandingItems: const [],
        currentDate: todayRef,
      );

      expect(result.isBlocked, isTrue);
      expect(result.message, 'E-BPB untuk tanggal mendatang belum dapat dibuat.');
    });

    test('ignores outstanding entry with totalTransaksi == 0', () {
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
      );

      expect(result.isBlocked, isFalse);
    });
  });
}
