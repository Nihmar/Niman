/// The device's battery level, or null where there is no battery to read.
///
/// `battery_plus` reports a missing battery as an error on Android, iOS,
/// macOS and Windows, but on Linux it hands back UPower's display device
/// as it is, and UPower's display device on a machine with no battery is
/// not present, at 0%: read through the plugin, a desktop shows an empty
/// battery. Linux is read here from UPower directly, so the display device's
/// own `IsPresent` decides.
library;

import 'dart:io';

import 'package:battery_plus/battery_plus.dart';
import 'package:upower/upower.dart';

/// The device's battery, made once.
final Battery _battery = Battery();

/// The battery level, 0 to 100, or null where the device has none, or none
/// it can read.
Future<int?> readDeviceBattery() async {
  try {
    if (Platform.isLinux) return await _readUPower();
    return await _battery.batteryLevel;
  } on Object {
    return null;
  }
}

Future<int?> _readUPower() async {
  final client = UPowerClient();
  try {
    await client.connect();
    return upowerBatteryLevel(client.displayDevice);
  } finally {
    await client.close();
  }
}

/// The level UPower's display [device] stands for: null when it holds no
/// battery, which UPower reports at 0%.
int? upowerBatteryLevel(UPowerDevice device) =>
    device.isPresent ? device.percentage.round().clamp(0, 100) : null;
