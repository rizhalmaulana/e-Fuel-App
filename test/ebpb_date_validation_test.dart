import 'package:flutter_test/flutter_test.dart';
import 'package:e_fuel/datas/models/pengeluaran/pengeluaran_outstanding_model.dart';
import 'package:e_fuel/modules/pengeluaran/controllers/pengeluaran_e_bpb_controller.dart';

void main() {
  final todayRef = DateTime(2026, 12, 3, 10, 30);

  group('PengeluaranEBpbController.evaluateDateValidation', () {
    test('blocks selecting today even when no older outstanding date exists', () {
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

      expect(result.isBlocked, isTrue);
      expect(result.message, 'E-BPB untuk tanggal hari ini belum dapat dibuat.');
    });

    test('blocks selecting today and points to oldest outstanding date', () {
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
      expect(result.message, contains('05/11/2026'));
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

    test('ignores outstanding entry with totalTransaksi == 0', () {
      final result = PengeluaranEBpbController.evaluateDateValidation(
        selectedDateApi: '2026-12-02',
        outstandingItems: [
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-11-05',
            totalTransaksi: 0,
          ),
          PengeluaranOutstandingModel(
            tanggalTransaksi: '2026-12-02',
            totalTransaksi: 1,
          ),
        ],
        currentDate: todayRef,
      );

      expect(result.isBlocked, isFalse);
    });
  });
}
