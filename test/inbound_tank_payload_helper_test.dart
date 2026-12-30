import 'package:e_fuel/datas/models/filling/filling_model.dart';
import 'package:e_fuel/modules/penerimaan/helpers/inbound_tank_payload_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InboundTankPayloadHelper.extractLatestStockRecord', () {
    test('picks latest record by highest id when response is a List', () {
      final raw = [
        {'id': 10, 'kode_tank': 'TANK_1', 'stock_volume': 900.0},
        {'id': 25, 'kode_tank': 'TANK_1', 'stock_volume': 980.5, 'tinggi': 490},
        {'id': 18, 'kode_tank': 'TANK_1', 'stock_volume': 950.0},
      ];

      final record = InboundTankPayloadHelper.extractLatestStockRecord(raw);
      expect(record, isNotNull);
      expect(record!['id'], 25);
      expect(record['stock_volume'], 980.5);
    });

    test('parses single Map response directly', () {
      final raw = {
        'kode_tank': 'TANK_1',
        'stock_volume': '1250.5',
        'tinggi': '520',
      };

      final record = InboundTankPayloadHelper.extractLatestStockRecord(raw);
      expect(record, isNotNull);
      final parsed = InboundTankPayloadHelper.parseSensorVolumeAndHeight(record);
      expect(parsed.volume, closeTo(1250.5, 0.001));
      expect(parsed.height, closeTo(520.0, 0.001));
    });

    test('parses wrapped {data: ...} response', () {
      final raw = {
        'success': true,
        'data': [
          {'id': 1, 'stock_volume': 500},
          {'id': 2, 'stock_volume': 1500, 'height': 610},
        ],
      };

      final record = InboundTankPayloadHelper.extractLatestStockRecord(raw);
      final parsed = InboundTankPayloadHelper.parseSensorVolumeAndHeight(record);
      expect(parsed.volume, closeTo(1500.0, 0.001));
      expect(parsed.height, closeTo(610.0, 0.001));
    });

    test('falls back to reverse calibration height when API height is absent', () {
      final parsed = InboundTankPayloadHelper.parseSensorVolumeAndHeight(
        {'stock_volume': 5000.0},
        capacity: 10000,
      );

      expect(parsed.volume, closeTo(5000.0, 0.001));
      expect(parsed.height, greaterThan(0));
    });

    test('returns zeros when sensor record is null', () {
      final parsed = InboundTankPayloadHelper.parseSensorVolumeAndHeight(null);
      expect(parsed.volume, 0.0);
      expect(parsed.height, 0.0);
    });
  });

  group('InboundTankPayloadHelper.buildBeforePayload (Penerimaan Sebelum)', () {
    test('builds exact payload for 2 tanks with manual in tanks and sensor in iot_tanks', () {
      final payload = InboundTankPayloadHelper.buildBeforePayload(
        noDoc: 'E031-1-26-12-0001',
        noPo: 'PO-12345',
        tanks: const [
          InboundTankSnapshotInput(
            kodeTank: 'TANK 1',
            manualVolume: 1000.0,
            manualHeight: 500.0,
            iotVolume: 980.0,
            iotHeight: 490.0,
          ),
          InboundTankSnapshotInput(
            kodeTank: 'TANK 2',
            manualVolume: 2000.0,
            manualHeight: 700.0,
            iotVolume: 1990.0,
            iotHeight: 695.0,
          ),
        ],
      );

      expect(payload['no_doc'], 'E031-1-26-12-0001');
      expect(payload['no_po'], 'PO-12345');

      final tanks = payload['tanks'] as List<Map<String, dynamic>>;
      final iotTanks = payload['iot_tanks'] as List<Map<String, dynamic>>;
      expect(tanks.length, 2);
      expect(iotTanks.length, 2);

      // Tank 1 manual
      expect(tanks[0], {
        'kode_tank': 'TANK_1',
        'volume_terkini_liter': 1000.0,
        'tinggi_terkini_cm': 500.0,
        'volume_akhir_liter': 0.0,
        'tinggi_akhir_cm': 0.0,
        'tinggi_var_cm': 0.0,
        'volume_var_liter': 0.0,
        'volume_manual_liter': 1000.0,
        'tinggi_manual_cm': 500.0,
        'volume_manual_var': 0.0,
        'tinggi_manual_var': 0.0,
        'input_type': 'M',
        'after_sounding': false,
      });

      // Tank 2 manual
      expect(tanks[1]['kode_tank'], 'TANK_2');
      expect(tanks[1]['volume_terkini_liter'], 2000.0);
      expect(tanks[1]['tinggi_terkini_cm'], 700.0);
      expect(tanks[1]['after_sounding'], false);

      // Tank 1 & 2 IoT
      expect(iotTanks[0], {
        'kode_tank': 'TANK_1',
        'iot_volume_terkini_liter': 980.0,
        'iot_tinggi_terkini_cm': 490.0,
        'iot_volume_akhir_liter': 0.0,
        'iot_tinggi_akhir_cm': 0.0,
        'iot_tinggi_var_cm': 0.0,
        'iot_volume_var_liter': 0.0,
      });
      expect(iotTanks[1], {
        'kode_tank': 'TANK_2',
        'iot_volume_terkini_liter': 1990.0,
        'iot_tinggi_terkini_cm': 695.0,
        'iot_volume_akhir_liter': 0.0,
        'iot_tinggi_akhir_cm': 0.0,
        'iot_tinggi_var_cm': 0.0,
        'iot_volume_var_liter': 0.0,
      });
    });
  });

  group('InboundTankPayloadHelper.buildAfterPayload (Penerimaan Sesudah)', () {
    test('builds exact payload for 2 tanks with after_sounding=true and separated IoT data', () {
      final payload = InboundTankPayloadHelper.buildAfterPayload(
        noDoc: 'E031-1-26-12-0001',
        noPo: 'PO-12345',
        fillingDataList: [
          FillingModel(
            transactionId: 'E031-1-26-12-0001',
            storageCode: 'ST01',
            tankCode: 'TANK_1',
            timestamp: '2026-12-30T12:00:00',
            volumeBefore: 1000.0,
            heightBefore: 500.0,
            volumeAfter: 6000.0,
            heightAfter: 1800.0,
            volumeVariant: 5000.0,
            heightVariant: 1300.0,
            volumeBeforeIoT: 980.0,
            heightBeforeIoT: 490.0,
            volumeAfterIoT: 5950.0,
            heightAfterIoT: 1785.0,
            volumeVariantIoT: 4970.0,
            heightVariantIoT: 1295.0,
            inputType: 'M',
          ),
          FillingModel(
            transactionId: 'E031-1-26-12-0001',
            storageCode: 'ST01',
            tankCode: 'TANK 2',
            timestamp: '2026-12-30T12:00:00',
            volumeBefore: 2000.0,
            heightBefore: 700.0,
            volumeAfter: 5000.0,
            heightAfter: 1500.0,
            volumeVariant: 3000.0,
            heightVariant: 800.0,
            volumeBeforeIoT: 1990.0,
            heightBeforeIoT: 695.0,
            volumeAfterIoT: 4980.0,
            heightAfterIoT: 1492.0,
            volumeVariantIoT: 2990.0,
            heightVariantIoT: 797.0,
            inputType: 'M',
          ),
        ],
      );

      expect(payload['no_doc'], 'E031-1-26-12-0001');
      expect(payload['no_po'], 'PO-12345');

      final tanks = payload['tanks'] as List<Map<String, dynamic>>;
      final iotTanks = payload['iot_tanks'] as List<Map<String, dynamic>>;
      expect(tanks.length, 2);
      expect(iotTanks.length, 2);

      // Tank 1 manual (NOT IoT!)
      expect(tanks[0], {
        'kode_tank': 'TANK_1',
        'volume_terkini_liter': 1000.0,
        'tinggi_terkini_cm': 500.0,
        'volume_akhir_liter': 6000.0,
        'tinggi_akhir_cm': 1800.0,
        'tinggi_var_cm': 1300.0,
        'volume_var_liter': 5000.0,
        'volume_manual_liter': 6000.0,
        'tinggi_manual_cm': 1800.0,
        'volume_manual_var': 5000.0,
        'tinggi_manual_var': 1300.0,
        'input_type': 'M',
        'after_sounding': true,
      });

      // Tank 2 manual
      expect(tanks[1]['kode_tank'], 'TANK_2');
      expect(tanks[1]['volume_terkini_liter'], 2000.0);
      expect(tanks[1]['volume_akhir_liter'], 5000.0);
      expect(tanks[1]['volume_var_liter'], 3000.0);
      expect(tanks[1]['after_sounding'], true);

      // Tank 1 & 2 IoT
      expect(iotTanks[0], {
        'kode_tank': 'TANK_1',
        'iot_volume_terkini_liter': 980.0,
        'iot_tinggi_terkini_cm': 490.0,
        'iot_volume_akhir_liter': 5950.0,
        'iot_tinggi_akhir_cm': 1785.0,
        'iot_tinggi_var_cm': 1295.0,
        'iot_volume_var_liter': 4970.0,
      });
      expect(iotTanks[1], {
        'kode_tank': 'TANK_2',
        'iot_volume_terkini_liter': 1990.0,
        'iot_tinggi_terkini_cm': 695.0,
        'iot_volume_akhir_liter': 4980.0,
        'iot_tinggi_akhir_cm': 1492.0,
        'iot_tinggi_var_cm': 797.0,
        'iot_volume_var_liter': 2990.0,
      });
    });
  });
}
