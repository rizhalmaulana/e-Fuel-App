import 'dart:convert';

import '../../../datas/models/filling/filling_model.dart';
import '../../../helpers/calibration_helper.dart';

class InboundTankSnapshotInput {
  final String kodeTank;
  final double manualVolume;
  final double manualHeight;
  final double iotVolume;
  final double iotHeight;
  final String inputType;

  const InboundTankSnapshotInput({
    required this.kodeTank,
    required this.manualVolume,
    required this.manualHeight,
    required this.iotVolume,
    required this.iotHeight,
    this.inputType = 'M',
  });
}

class ParsedSensorTankReading {
  final double volume;
  final double height;

  const ParsedSensorTankReading({
    required this.volume,
    required this.height,
  });
}

/// Helper terpusat untuk:
/// 1. Parsing response API sensor IoT (`/e_fuel/tank-stock/latest-volume`).
/// 2. Menyusun payload `POST /e_fuel/inbound-open/create-tank-inbound`
///    untuk tahap Penerimaan Sebelum (`after_sounding: false`) dan
///    Penerimaan Sesudah (`after_sounding: true`).
///
/// Kontrak data:
/// - `tanks`: selalu bersumber dari inputan manual sounding di mobile.
/// - `iot_tanks`: selalu bersumber dari hasil GET sensor IoT (`getLatestStockTanks`).
class InboundTankPayloadHelper {
  InboundTankPayloadHelper._();

  static String normalizeTankCode(String rawCode) {
    return rawCode.trim().replaceAll(' ', '_');
  }

  static double? toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return double.tryParse(trimmed.replaceAll(',', '.'));
    }
    return null;
  }

  /// Mengekstrak 1 record sensor terbaru dari berbagai bentuk response
  /// `/e_fuel/tank-stock/latest-volume` (List, Map langsung, atau `{data: ...}`).
  static Map<String, dynamic>? extractLatestStockRecord(dynamic rawResponse) {
    if (rawResponse == null) return null;

    dynamic payload = rawResponse;
    if (payload is String) {
      final trimmed = payload.trim();
      if (trimmed.isEmpty) return null;
      try {
        payload = jsonDecode(trimmed);
      } catch (_) {
        return null;
      }
    }

    if (payload is Map) {
      final map = Map<String, dynamic>.from(payload);
      if (map.containsKey('data') && map['data'] != null) {
        return extractLatestStockRecord(map['data']);
      }
      if (map.isEmpty) return null;
      // Pastikan ini benar-benar record stok (bukan response error kosong)
      final hasStockSignal = map.containsKey('stock_volume') ||
          map.containsKey('volume') ||
          map.containsKey('volume_liter') ||
          map.containsKey('latest_volume') ||
          map.containsKey('tinggi') ||
          map.containsKey('height') ||
          map.containsKey('kode_tank');
      return hasStockSignal ? map : null;
    }

    if (payload is List) {
      final maps = payload
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      if (maps.isEmpty) return null;

      return maps.reduce((curr, next) {
        final currId = toDouble(curr['id']) ?? -1;
        final nextId = toDouble(next['id']) ?? -1;
        if (currId >= 0 || nextId >= 0) {
          return currId >= nextId ? curr : next;
        }
        return next;
      });
    }

    return null;
  }

  /// Mengambil pasangan `(volume, height)` dari record sensor IoT.
  /// Jika API tidak menyertakan tinggi (`tinggi`/`height`), otomatis dihitung
  /// melalui reverse kalibrasi berdasarkan `capacity` tangki.
  static ParsedSensorTankReading parseSensorVolumeAndHeight(
    Map<String, dynamic>? stockRecord, {
    int capacity = 0,
  }) {
    if (stockRecord == null) {
      return const ParsedSensorTankReading(volume: 0.0, height: 0.0);
    }

    final double volume = toDouble(stockRecord['stock_volume']) ??
        toDouble(stockRecord['volume']) ??
        toDouble(stockRecord['volume_liter']) ??
        toDouble(stockRecord['latest_volume']) ??
        0.0;

    double height = toDouble(stockRecord['tinggi']) ??
        toDouble(stockRecord['height']) ??
        toDouble(stockRecord['tinggi_cm']) ??
        toDouble(stockRecord['tinggi_mm']) ??
        toDouble(stockRecord['level']) ??
        0.0;

    if (height <= 0 && volume > 0 && capacity > 0) {
      height = CalibrationHelper.getHeightByVolume(capacity, volume).toDouble();
    }

    return ParsedSensorTankReading(volume: volume, height: height);
  }

  /// Membangun payload Penerimaan SEBELUM (`after_sounding: false`).
  static Map<String, dynamic> buildBeforePayload({
    required String noDoc,
    required dynamic noPo,
    required List<InboundTankSnapshotInput> tanks,
  }) {
    final List<Map<String, dynamic>> tanksPayload = [];
    final List<Map<String, dynamic>> iotTanksPayload = [];

    for (final tank in tanks) {
      final String kodeTank = normalizeTankCode(tank.kodeTank);

      tanksPayload.add({
        "kode_tank": kodeTank,
        "volume_terkini_liter": tank.manualVolume,
        "tinggi_terkini_cm": tank.manualHeight,
        "volume_akhir_liter": 0.0,
        "tinggi_akhir_cm": 0.0,
        "tinggi_var_cm": 0.0,
        "volume_var_liter": 0.0,
        "volume_manual_liter": tank.manualVolume,
        "tinggi_manual_cm": tank.manualHeight,
        "volume_manual_var": 0.0,
        "tinggi_manual_var": 0.0,
        "input_type": tank.inputType,
        "after_sounding": false,
      });

      iotTanksPayload.add({
        "kode_tank": kodeTank,
        "iot_volume_terkini_liter": tank.iotVolume,
        "iot_tinggi_terkini_cm": tank.iotHeight,
        "iot_volume_akhir_liter": 0.0,
        "iot_tinggi_akhir_cm": 0.0,
        "iot_tinggi_var_cm": 0.0,
        "iot_volume_var_liter": 0.0,
      });
    }

    return {
      "no_doc": noDoc,
      "no_po": noPo,
      "tanks": tanksPayload,
      "iot_tanks": iotTanksPayload,
    };
  }

  /// Membangun payload Penerimaan SESUDAH / Verifikasi BAST (`after_sounding: true`).
  static Map<String, dynamic> buildAfterPayload({
    required String noDoc,
    required dynamic noPo,
    required List<FillingModel> fillingDataList,
  }) {
    final List<Map<String, dynamic>> tanksPayload = [];
    final List<Map<String, dynamic>> iotTanksPayload = [];

    for (final item in fillingDataList) {
      final String kodeTank = normalizeTankCode(item.tankCode);
      final double iotBeforeVol = item.volumeBeforeIoT ?? 0.0;
      final double iotBeforeHeight = item.heightBeforeIoT ?? 0.0;
      final double iotAfterVol = item.volumeAfterIoT ?? 0.0;
      final double iotAfterHeight = item.heightAfterIoT ?? 0.0;
      final double iotVarVol =
          item.volumeVariantIoT ?? (iotAfterVol - iotBeforeVol);
      final double iotVarHeight =
          item.heightVariantIoT ?? (iotAfterHeight - iotBeforeHeight);

      tanksPayload.add({
        "kode_tank": kodeTank,
        "volume_terkini_liter": item.volumeBefore,
        "tinggi_terkini_cm": item.heightBefore,
        "volume_akhir_liter": item.volumeAfter,
        "tinggi_akhir_cm": item.heightAfter,
        "tinggi_var_cm": item.heightVariant,
        "volume_var_liter": item.volumeVariant,
        "volume_manual_liter": item.volumeAfter,
        "tinggi_manual_cm": item.heightAfter,
        "volume_manual_var": item.volumeVariant,
        "tinggi_manual_var": item.heightVariant,
        "input_type": item.inputType ?? "M",
        "after_sounding": true,
      });

      iotTanksPayload.add({
        "kode_tank": kodeTank,
        "iot_volume_terkini_liter": iotBeforeVol,
        "iot_tinggi_terkini_cm": iotBeforeHeight,
        "iot_volume_akhir_liter": iotAfterVol,
        "iot_tinggi_akhir_cm": iotAfterHeight,
        "iot_tinggi_var_cm": iotVarHeight,
        "iot_volume_var_liter": iotVarVol,
      });
    }

    return {
      "no_doc": noDoc,
      "no_po": noPo,
      "tanks": tanksPayload,
      "iot_tanks": iotTanksPayload,
    };
  }
}
