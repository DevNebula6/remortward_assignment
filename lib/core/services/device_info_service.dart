import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoService {
  const DeviceInfoService(this._plugin);

  final DeviceInfoPlugin _plugin;

  /// Short description of this device, e.g. `Google Pixel 7 · Android 14`.
  Future<String> describe() async {
    try {
      if (Platform.isAndroid) {
        final info = await _plugin.androidInfo;
        final brand = info.manufacturer.isEmpty
            ? ''
            : '${info.manufacturer[0].toUpperCase()}'
                  '${info.manufacturer.substring(1)} ';
        return '$brand${info.model} · Android ${info.version.release}';
      }
      if (Platform.isIOS) {
        final info = await _plugin.iosInfo;
        return '${info.utsname.machine} · iOS ${info.systemVersion}';
      }
    } catch (_) {
      // Device info is a convenience default; the user can type it instead.
    }
    return '';
  }
}
