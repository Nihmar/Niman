import 'dart:ffi';

/// CoreFoundation's `CFRange`: a `location` and a `length`, in UTF-16 units
/// for a string (#1403).
final class CfRange extends Struct {
  /// Where the range starts.
  @IntPtr()
  external int location;

  /// How many units it spans.
  @IntPtr()
  external int length;
}
