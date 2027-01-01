/// How a run ended: 0 for success, 255 for a cancelled one.
final class ReturnCode {
  /// Creates the code with its value.
  const ReturnCode(this._value);

  final int _value;

  /// Whether [returnCode] says the run succeeded.
  static bool isSuccess(ReturnCode? returnCode) => returnCode?._value == 0;

  /// Whether [returnCode] says the run was cancelled.
  static bool isCancel(ReturnCode? returnCode) => returnCode?._value == 255;

  /// The code itself.
  int getValue() => _value;
}
