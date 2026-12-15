import 'package:flutter_test/flutter_test.dart';

import 'package:bibliogenius/services/device_service.dart';

/// Pins the Linux device name used for the default library name and the hub
/// device model:
///  - inside a snap, /etc/os-release belongs to the snap's base (core22), so
///    its PRETTY_NAME ("Ubuntu Core 22") says nothing about the user's
///    machine: a generic "Linux" is reported instead, without reading it
///  - outside a snap (AppImage, dev build), the os-release PRETTY_NAME is
///    kept as before
void main() {
  test('inside a snap, reports "Linux" without reading os-release', () async {
    var loaderCalls = 0;
    final name = await DeviceService.linuxDeviceName(
      environment: const {'SNAP': '/snap/bibliogenius/2'},
      loadPrettyName: () async {
        loaderCalls++;
        return 'Ubuntu Core 22';
      },
    );
    expect(name, 'Linux');
    expect(loaderCalls, 0);
  });

  test('outside a snap, reports the os-release pretty name', () async {
    final name = await DeviceService.linuxDeviceName(
      environment: const {'APPIMAGE': '/home/u/BiblioGenius.AppImage'},
      loadPrettyName: () async => 'Linux Mint 21.3',
    );
    expect(name, 'Linux Mint 21.3');
  });

  test('an empty SNAP variable does not count as a snap', () async {
    final name = await DeviceService.linuxDeviceName(
      environment: const {'SNAP': ''},
      loadPrettyName: () async => 'Ubuntu 22.04.4 LTS',
    );
    expect(name, 'Ubuntu 22.04.4 LTS');
  });
}
