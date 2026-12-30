import 'package:e_fuel/configs/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig version & Shorebird patch formatting', () {
    test('formats backend version with and without patch number', () {
      expect(
        AppConfig.formatBackendVersion(baseVersion: '1.1.0+4', patchNumber: 12),
        '1.1.0+4-p12',
      );
      expect(
        AppConfig.formatBackendVersion(baseVersion: '1.1.0+4', patchNumber: null),
        '1.1.0+4',
      );
    });

    test('formats UI display version cleanly for PROD, DEV, and LOKAL', () {
      expect(
        AppConfig.formatDisplayVersion(
          baseVersion: '1.1.0+4',
          patchNumber: 12,
          env: EnvironmentType.prod,
        ),
        '1.1.0+4 • Patch 12',
      );
      expect(
        AppConfig.formatDisplayVersion(
          baseVersion: '1.1.0+4',
          patchNumber: null,
          env: EnvironmentType.prod,
        ),
        '1.1.0+4',
      );
      expect(
        AppConfig.formatDisplayVersion(
          baseVersion: '1.1.0+4',
          patchNumber: 7,
          env: EnvironmentType.dev,
        ),
        '1.1.0+4 • Patch 7 (DEV)',
      );
      expect(
        AppConfig.formatDisplayVersion(
          baseVersion: '1.1.0+4',
          patchNumber: null,
          env: EnvironmentType.lokal,
        ),
        '1.1.0+4 (LOKAL)',
      );
    });

    test('exposes baseVersion, patchNumber, patchLabel, versionProd, and displayVersion', () {
      AppConfig.setVersionForTesting(baseVersion: '1.1.0+4', patchNumber: 15);
      expect(AppConfig.baseVersion, '1.1.0+4');
      expect(AppConfig.patchNumber, 15);
      expect(AppConfig.patchLabel, 'Patch 15');
      expect(AppConfig.version, '1.1.0+4-p15');
      expect(AppConfig.versionProd, '1.1.0+4-p15');
      expect(AppConfig.displayVersion, contains('1.1.0+4 • Patch 15'));

      AppConfig.setVersionForTesting(baseVersion: '1.1.0+4', patchNumber: null);
      expect(AppConfig.patchLabel, 'Base');
      expect(AppConfig.version, '1.1.0+4');
    });
  });
}
