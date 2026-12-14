/// A look kept on this device that a screen puts over the library's while it
/// is up (#281, #1420, #1526).
library;

/// The device's own look for books or comics read outside a library's: shown
/// when the screen opens, taken away when it goes.
abstract interface class DeviceLook {
  /// Puts the device's look over the library's.
  Future<void> show();

  /// Takes it away: the library's shows again.
  void hide();
}
