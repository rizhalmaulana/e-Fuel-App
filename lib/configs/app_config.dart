import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

/// Enum untuk mendefinisikan environment aplikasi
enum EnvironmentType {
  prod,
  dev,
  lokal,
}

class AppConfig {
  /// Ubah environment aktif di sini (Single Source of Truth).
  /// Pilih salah satu:
  /// - EnvironmentType.prod  : Server Production Teladan Prima
  /// - EnvironmentType.dev   : Server Development (192.168.1.39)
  /// - EnvironmentType.lokal : Server Lokal PC Pengembang (192.168.137.1)
  static const EnvironmentType currentEnv = EnvironmentType.prod;

  static const String appName = 'E-Fuel Mobile';
  static String _baseVersion = '1.1.0+4'; // Fallback default jika PackageInfo belum selesai/gagal dimuat
  static int? _patchNumber;

  /// Mengambil versi aplikasi (PackageInfo) dan nomor patch Shorebird aktif
  /// secara dinamis saat startup.
  static Future<void> initVersion() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      final String version = packageInfo.version;
      final String buildNumber = packageInfo.buildNumber;

      if (buildNumber.isNotEmpty) {
        _baseVersion = '$version+$buildNumber';
      } else {
        _baseVersion = version;
      }
    } catch (e) {
      debugPrint('Gagal mengambil versi aplikasi: $e');
    }

    await refreshPatchVersion();
  }

  /// Membaca ulang nomor patch Shorebird yang sedang berjalan pada perangkat.
  static Future<void> refreshPatchVersion() async {
    try {
      final updater = ShorebirdUpdater();
      if (!updater.isAvailable) {
        _patchNumber = null;
        return;
      }
      final Patch? currentPatch = await updater.readCurrentPatch();
      _patchNumber = currentPatch?.number;
    } catch (e) {
      debugPrint('Gagal membaca versi patch Shorebird: $e');
    }
  }

  @visibleForTesting
  static void setVersionForTesting({
    required String baseVersion,
    int? patchNumber,
  }) {
    _baseVersion = baseVersion;
    _patchNumber = patchNumber;
  }

  /// Format versi ringkas untuk payload backend (mis. "1.1.0+4-p12" atau "1.1.0+4").
  static String formatBackendVersion({
    required String baseVersion,
    int? patchNumber,
  }) {
    if (patchNumber != null) {
      return '$baseVersion-p$patchNumber';
    }
    return baseVersion;
  }

  /// Format versi untuk tampilan UI (Splash, Login, Info Profile).
  /// - PROD dengan patch 12 : "1.1.0+4 • Patch 12"
  /// - PROD tanpa patch     : "1.1.0+4"
  /// - DEV dengan patch 12  : "1.1.0+4 • Patch 12 (DEV)"
  /// - DEV tanpa patch      : "1.1.0+4 (DEV)"
  static String formatDisplayVersion({
    required String baseVersion,
    int? patchNumber,
    EnvironmentType env = currentEnv,
  }) {
    final String core = patchNumber != null
        ? '$baseVersion • Patch $patchNumber'
        : baseVersion;
    if (env == EnvironmentType.prod) {
      return core;
    }
    final String label = env == EnvironmentType.dev ? 'DEV' : 'LOKAL';
    return '$core ($label)';
  }

  /// URL Base API berdasarkan Environment yang aktif
  static String get baseUrl {
    switch (currentEnv) {
      case EnvironmentType.prod:
        return 'https://digilink.teladanprima.com/api';
      case EnvironmentType.dev:
        return 'http://192.168.1.39:8000/api';
      case EnvironmentType.lokal:
        return 'http://192.168.137.1:8000/api';
    }
  }

  /// Pengecekan Environment
  static bool get isProd => currentEnv == EnvironmentType.prod;
  static bool get isDev => currentEnv == EnvironmentType.dev;
  static bool get isLokal => currentEnv == EnvironmentType.lokal;

  /// Mode pengembangan: bernilai true jika bukan production (misal untuk Hive dev box dsb.)
  static bool get isDevMode => currentEnv != EnvironmentType.prod;

  /// Label Environment untuk tampilan UI atau debugging
  static String get envLabel {
    switch (currentEnv) {
      case EnvironmentType.prod:
        return 'PROD';
      case EnvironmentType.dev:
        return 'DEV';
      case EnvironmentType.lokal:
        return 'LOKAL';
    }
  }

  /// Versi dasar APK dari pubspec.yaml (contoh: "1.1.0+4")
  static String get baseVersion => _baseVersion;

  /// Nomor patch Shorebird aktif (null jika masih base APK / debug)
  static int? get patchNumber => _patchNumber;

  /// Label singkat status patch untuk tampilan Info Profile
  static String get patchLabel =>
      _patchNumber != null ? 'Patch $_patchNumber' : 'Base';

  /// Versi lengkap untuk payload backend / integrasi API (contoh: "1.1.0+4-p12")
  static String get version => formatBackendVersion(
        baseVersion: _baseVersion,
        patchNumber: _patchNumber,
      );
  static String get versionProd => version;

  /// Versi + Patch (+ label Environment jika non-PROD) untuk tampilan UI
  static String get displayVersion => formatDisplayVersion(
        baseVersion: _baseVersion,
        patchNumber: _patchNumber,
        env: currentEnv,
      );

  static String get versionDev => displayVersion;
}
