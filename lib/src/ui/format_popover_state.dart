import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/format_panel_tab.dart';

/// Whether the desktop's format popover is open and which tab it shows
/// (#1413).
///
/// The phone's panel takes the soft keyboard's place and has a state to
/// match (`NoteFormatPanelState`); a desktop has no keyboard to give way, so
/// its panel is a popover under the toolbar's button and this is all it
/// needs. The popover's host registers itself while it is on screen, which is
/// how the panel's key knows which of the two it opens.
final class FormatPopoverState extends ChangeNotifier {
  /// Whether the popover is open.
  bool get isOpen => _open;
  bool _open = false;

  /// The tab on show.
  FormatPanelTab get tab => _tab;
  FormatPanelTab _tab = FormatPanelTab.format;

  /// Whether a host is on screen to draw the popover: the dense toolbar's
  /// button. A phone or a tablet has none, and no popover to open.
  bool get hosted => _hosted;
  bool _hosted = false;

  /// Shows [tab].
  void select(FormatPanelTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }

  /// Opens the popover, or closes it.
  void toggle() => _open ? close() : open();

  /// Opens the popover where there is a host to draw it.
  void open() {
    if (_open || !_hosted) return;
    _open = true;
    notifyListeners();
  }

  /// Closes the popover.
  void close() {
    if (!_open) return;
    _open = false;
    notifyListeners();
  }

  /// The host is on screen.
  void attach() => _hosted = true;

  /// The host left the screen: the popover goes with it, and nobody is left
  /// to tell.
  void detach() {
    _hosted = false;
    _open = false;
  }
}
