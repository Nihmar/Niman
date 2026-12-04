// The battery on Linux comes from UPower's display device, and a machine
// without a battery has one that is not present, at 0%: it reads as no
// battery, not as an empty one.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/device_battery.dart';
import 'package:upower/upower.dart';

final class _DisplayDevice implements UPowerDevice {
  new({required this.isPresent, required this.percentage});

  @override
  final bool isPresent;

  @override
  final double percentage;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a display device with no battery reads as none, not as 0%', () {
    expect(
      upowerBatteryLevel(_DisplayDevice(isPresent: false, percentage: 0)),
      isNull,
    );
  });

  test('a present battery reads its level, rounded', () {
    expect(
      upowerBatteryLevel(_DisplayDevice(isPresent: true, percentage: 72.6)),
      73,
    );
    expect(
      upowerBatteryLevel(_DisplayDevice(isPresent: true, percentage: 0)),
      0,
    );
  });
}
