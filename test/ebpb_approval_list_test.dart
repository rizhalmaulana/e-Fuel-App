import 'package:flutter_test/flutter_test.dart';
import 'package:e_fuel/modules/home/controllers/home_controller.dart';

void main() {
  group('HomeController.filterActivePendingEbpbApprovals', () {
    final nestedApiSample = [
      {
        'no_doc': '01 / E-BPB / AFD TR / 12 / 2026',
        'unit': 'E031',
        'date_inbound': '2026-12-02',
        'approvals': [
          {
            'id': 124,
            'level_approval': 'fuel_level_1',
            'status_approve': 'APPROVED',
            'created_at': '2026-12-03T01:41:31',
          },
          {
            'id': 125,
            'level_approval': 'fuel_level_2',
            'status_approve': 'PENDING',
            'created_at': '2026-12-03T01:41:31',
          },
          {
            'id': 126,
            'level_approval': 'fuel_level_3',
            'status_approve': 'PENDING',
            'created_at': '2026-12-03T01:41:31',
          },
        ],
      },
    ];

    test('shows nested pending approval to active fuel_level_2 (Kasie)', () {
      final res = HomeController.filterActivePendingEbpbApprovals(
        ebpbResult: nestedApiSample,
        userLevel: 'fuel_level_2',
        kodeUnit: 'E031',
      );

      expect(res.length, 1);
      expect(res.first['noBast'], '01 / E-BPB / AFD TR / 12 / 2026');
      expect(res.first['type'], 'EBPB');
      expect(res.first['source'], 'api_ebpb');
    });

    test('hides nested pending approval from fuel_level_3 while fuel_level_2 is pending', () {
      final res = HomeController.filterActivePendingEbpbApprovals(
        ebpbResult: nestedApiSample,
        userLevel: 'fuel_level_3',
        kodeUnit: 'E031',
      );

      expect(res, isEmpty);
    });

    test('shows nested approval to fuel_level_3 once fuel_level_2 is approved', () {
      final afterKasie = [
        {
          'no_doc': '01 / E-BPB / AFD TR / 12 / 2026',
          'unit': 'E031',
          'date_inbound': '2026-12-02',
          'approvals': [
            {'id': 125, 'level_approval': 'fuel_level_2', 'status_approve': 'APPROVED'},
            {'id': 126, 'level_approval': 'fuel_level_3', 'status_approve': 'PENDING'},
          ],
        },
      ];

      final res = HomeController.filterActivePendingEbpbApprovals(
        ebpbResult: afterKasie,
        userLevel: 'fuel_level_3',
        kodeUnit: 'E031',
      );

      expect(res.length, 1);
      expect(res.first['id'], 126);
    });
  });
}
