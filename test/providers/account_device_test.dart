import 'package:flutter_test/flutter_test.dart';
import 'package:bibliogenius/providers/account_sync_provider.dart';

void main() {
  group('AccountDevice.fromJson', () {
    test('reads how many sign-ins a merged row stands for', () {
      final device = AccountDevice.fromJson({
        'device_id': 'phone-3',
        'name': 'android',
        'is_self': false,
        'connection_count': 3,
      });
      expect(device.connectionCount, 3);
      expect(device.deviceId, 'phone-3');
    });

    test('defaults to one sign-in when the backend omits the count', () {
      final device = AccountDevice.fromJson({
        'device_id': 'mac',
        'name': 'mac',
        'is_self': true,
      });
      expect(device.connectionCount, 1);
    });
  });
}
