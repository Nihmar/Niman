import 'package:flutter/services.dart';
import 'package:niman/src/ui/selection_bar/text_app.dart';

/// Where the apps that take a selection's text come from.
///
/// An interface so a test lists its own.
abstract interface class TextAppSource {
  /// The apps installed now that take text.
  Future<List<TextApp>> list();

  /// Hands [text] to [app], which reads it and gives nothing back; false when
  /// it is gone, or will not take it.
  Future<bool> open(TextApp app, String text);
}

/// Android's apps, over the runner's channel (`ProcessTextBridge.kt`).
final class ChannelTextAppSource implements TextAppSource {
  /// A source over `niman/process_text`.
  const new([this._channel = const MethodChannel('niman/process_text')]);

  final MethodChannel _channel;

  @override
  Future<List<TextApp>> list() async {
    final found = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'list',
    );
    return [
      for (final map in found ?? const <Map<Object?, Object?>>[])
        ?TextApp.fromMap(map),
    ];
  }

  @override
  Future<bool> open(TextApp app, String text) async {
    try {
      return await _channel.invokeMethod<bool>('open', {
            'package': app.package,
            'activity': app.activity,
            'text': text,
          }) ??
          false;
    } on PlatformException {
      return false;
    }
  }
}
