import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Daftar Material Icons (`Icons.<name>`) yang sudah ikut ter-bundle di dalam
/// `MaterialIcons-Regular.otf` pada APK release dasar `1.1.0+4` (`b5ef9ba`).
///
/// Shorebird OTA Patch hanya memperbarui kode Dart (`libapp.so`), TIDAK
/// memperbarui font asset APK. Menggunakan `Icons.*` di luar daftar ini pada
/// patch `1.1.0+4` akan menyebabkan icon tampil sebagai karakter Mandarin/rusak.
///
/// Catatan: Saat membuat APK release baru (mis. `1.1.1+5`) dengan
/// `--no-tree-shake-icons`, semua Material Icons akan ikut ter-bundle.
const Set<String> kRelease1104BundledMaterialIcons = {
  'access_time',
  'access_time_filled',
  'ad_units_outlined',
  'arrow_back_ios',
  'arrow_downward_rounded',
  'arrow_forward_ios',
  'arrow_forward_ios_rounded',
  'arrow_forward_rounded',
  'arrow_upward_rounded',
  'assignment_outlined',
  'bar_chart_rounded',
  'broken_image',
  'calendar_month',
  'calendar_month_rounded',
  'calendar_today_outlined',
  'camera_alt',
  'camera_alt_outlined',
  'camera_alt_rounded',
  'camera_enhance',
  'cancel',
  'check_circle',
  'check_circle_outline',
  'check_circle_outline_rounded',
  'checklist_rtl_rounded',
  'chevron_right',
  'clear',
  'close',
  'cloud_upload_outlined',
  'compare_arrows_rounded',
  'confirmation_num_outlined',
  'confirmation_number_outlined',
  'date_range',
  'description',
  'description_outlined',
  'directions_bus_outlined',
  'directions_car_filled_rounded',
  'directions_car_outlined',
  'dns_outlined',
  'draw',
  'draw_rounded',
  'edit',
  'edit_note',
  'edit_note_rounded',
  'error_outline',
  'error_outline_rounded',
  'featured_play_list_outlined',
  'filter_alt',
  'filter_alt_off_rounded',
  'filter_alt_outlined',
  'filter_list',
  'folder_off_outlined',
  'gas_meter_sharp',
  'height',
  'history',
  'hourglass_empty',
  'info_outline',
  'info_outline_rounded',
  'keyboard_arrow_down',
  'local_gas_station_outlined',
  'local_gas_station_rounded',
  'local_shipping',
  'local_shipping_outlined',
  'location_on',
  'lock_outline',
  'logout',
  'notifications_none',
  'person',
  'person_2_outlined',
  'person_4_rounded',
  'person_outline',
  'person_pin_circle_rounded',
  'propane_tank',
  'propane_tank_outlined',
  'radio_button_unchecked',
  'receipt_long',
  'receipt_long_outlined',
  'refresh',
  'search',
  'search_off_rounded',
  'sensors_rounded',
  'show_chart',
  'show_chart_rounded',
  'speed_rounded',
  'star_rounded',
  'storage_rounded',
  'store_mall_directory_outlined',
  'straighten',
  'swap_horiz_rounded',
  'sync',
  'visibility_off_outlined',
  'visibility_outlined',
  'warning_amber_rounded',
  'water_drop_outlined',
  'wifi_off',
  'wifi_off_rounded',
};

void main() {
  test('all Material Icons used in lib/ exist in 1.1.0+4 bundled font (Shorebird OTA safe)', () {
    final libDir = Directory('lib');
    expect(libDir.existsSync(), isTrue);

    // Match `Icons.<name>` but NOT `AppIcons.<name>`
    final iconRegex = RegExp(r'(?<![A-Za-z0-9_])Icons\.([a-zA-Z0-9_]+)');
    final violations = <String>[];

    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final content = entity.readAsStringSync();
      for (final match in iconRegex.allMatches(content)) {
        final iconName = match.group(1)!;
        if (!kRelease1104BundledMaterialIcons.contains(iconName)) {
          violations.add('${entity.path}: Icons.$iconName');
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Ditemukan Material Icons yang tidak ada di font APK 1.1.0+4 (akan tampil rusak/Mandarin di Shorebird OTA):\n${violations.join('\n')}',
    );
  });
}
