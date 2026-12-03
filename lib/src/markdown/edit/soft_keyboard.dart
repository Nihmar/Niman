import 'package:flutter/services.dart';

/// The platform's on-screen keyboard, put away without letting go of the
/// text input connection.
///
/// `TextInputConnection.close` would end the connection; `TextInput.hide`
/// only takes the keyboard off the screen. The editor keeps its focus, its
/// caret and its IME session, and `TextInputConnection.show` — what
/// `SourceInput.attach` does when the connection is already open — brings
/// the same keyboard back (#1413). Android's back button leaves the app in
/// the same state, and the editor already copes with it.
abstract final class SoftKeyboard {
  /// Hides the keyboard, leaving the connection open.
  static Future<void> hide() =>
      SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
}
