import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FlutterView;

import 'package:flutter/widgets.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/format_panel_tab.dart';

/// Whether the note's format panel is open, which tab it shows, and how much
/// room it takes (#1413).
///
/// The panel takes the soft keyboard's place. The keyboard is put away with
/// the editor's connection kept, and the panel is as tall as
/// the keyboard was: the space under the note is `max(keyboard, panel)`, so
/// one replaces the other without the note moving. The keyboard slides down
/// while the panel grows by the same amount, and the other way round when it
/// comes back — [visibleHeight] is that remainder, frame by frame.
final class NoteFormatPanelState extends ChangeNotifier {
  /// The state of the panel of the editor whose focus is [_focus].
  ///
  /// [_hideKeyboard] puts the soft keyboard away and keeps the connection;
  /// [_showKeyboard] asks for it back.
  new({
    required this._focus,
    required this._hideKeyboard,
    required this._showKeyboard,
    this.log = const AppLogger(name: 'format-panel'),
  }) {
    _focus.addListener(_onFocus);
  }

  /// Where the opening and the closing are told.
  final AppLogger log;

  final FocusNode _focus;
  final VoidCallback _hideKeyboard;
  final VoidCallback _showKeyboard;

  /// How long the keyboard's height must stay put to count as settled.
  static const Duration settleDelay = Duration(milliseconds: 150);

  // The panel's height when no keyboard height is known: a share of the
  // window's, kept between a floor and a ceiling.
  static const double _defaultShare = 0.4;
  static const double _defaultMin = 240;
  static const double _defaultMax = 360;

  /// An inset that moves by less than this has not moved.
  static const double _epsilon = 0.5;

  /// Whether a panel widget is on screen to draw this state: a phone's, a
  /// tablet's. A desktop has none — its panel is the popover — and the panel's
  /// key does nothing here.
  bool hosted = false;

  /// Whether the panel is open: wanted by the user, not yet dismissed.
  bool get isOpen => _open;
  bool _open = false;

  /// Whether the panel is on screen: open, or on its way out while the
  /// keyboard comes back over it.
  bool get showing => _open || _returning;
  bool _returning = false;

  /// The tab on show.
  FormatPanelTab get tab => _tab;
  FormatPanelTab _tab = FormatPanelTab.format;

  /// Where the pages of the tabs are, in tabs: 0 the first, 0.5 half way to
  /// the second. The pages say it as they move, under a finger or on their way
  /// to [tab], and the tabs' pill follows.
  final ValueNotifier<double> position = ValueNotifier(0);

  /// The keyboard's inset now, in logical pixels.
  double get inset => _inset;
  double _inset = 0;

  double _viewHeight = 0;
  bool _landscape = false;
  double _safeBottom = 0;
  double? _floor;
  double? _portraitHeight;
  double? _landscapeHeight;
  Timer? _timer;

  /// The last settled keyboard height in this orientation, or null when no
  /// keyboard has been up in it.
  double? get cachedHeight => _landscape ? _landscapeHeight : _portraitHeight;

  /// The panel's height at rest, with its floor ([floor]) counted in: the
  /// keyboard's last height, or [defaultHeight] when there is none.
  double get height => cachedHeight ?? defaultHeight;

  /// The height of a panel with no keyboard measured behind it: a hardware
  /// keyboard, a floating one.
  double get defaultHeight =>
      (_viewHeight * _defaultShare).clamp(_defaultMin, _defaultMax);

  /// What the shell keeps under the panel when no keyboard is up: a tab bar,
  /// the gesture bar. The panel is measured against it ([floorMeasured]) and
  /// takes the window's bottom inset until it is.
  double get floor => _floor ?? _safeBottom;

  /// How tall the panel's tiles are laid out: the full height less the floor.
  double get contentHeight => math.max(0, height - floor);

  /// How much of the panel shows now: what the keyboard has left of its
  /// height. Zero while the keyboard is all the way up, the whole
  /// [contentHeight] once it is gone.
  double get visibleHeight =>
      showing ? math.max(0, height - math.max(_inset, floor)) : 0;

  /// Shows [tab].
  void select(FormatPanelTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }

  /// The panel button: opens the panel, or closes it and brings the keyboard
  /// back.
  void toggle() => _open ? close(showKeyboard: true) : open();

  /// Opens the panel in the keyboard's place.
  void open() {
    if (_open || !_focus.hasFocus) return;
    if (_inset > 0) _cache(_inset);
    _open = true;
    _returning = false;
    _timer?.cancel();
    _hideKeyboard();
    log.info(
      'open: inset=${_fmt(_inset)} height=${_fmt(height)} '
      '(${cachedHeight == null ? 'default' : 'cached'}) '
      'floor=${_fmt(floor)} landscape=$_landscape',
    );
    notifyListeners();
  }

  /// Closes the panel. With [showKeyboard] the keyboard is asked for, and the
  /// panel stays on screen until it has covered it; without, the panel goes
  /// at once — Back, or the note losing its focus.
  void close({bool showKeyboard = false}) {
    if (!_open) return;
    _open = false;
    log.info(
      'close: keyboard=$showKeyboard inset=${_fmt(_inset)} '
      'height=${_fmt(height)}',
    );
    _returning = showKeyboard && _inset < height - _epsilon;
    if (showKeyboard) {
      _showKeyboard();
      _settleSoon();
    } else {
      _timer?.cancel();
    }
    notifyListeners();
  }

  /// The window's metrics changed: the keyboard moved, or the window turned.
  /// [silent] reads them without telling the listeners — for a widget's first
  /// read, while it is being built.
  void metricsChanged(FlutterView view, {bool silent = false}) {
    final ratio = view.devicePixelRatio;
    final size = view.physicalSize / ratio;
    final inset = view.viewInsets.bottom / ratio;
    final previous = _inset;
    final wasShowing = showing;
    _inset = inset;
    _viewHeight = size.height;
    _landscape = size.width > size.height;
    _safeBottom = view.viewPadding.bottom / ratio;
    if (_open && inset > previous + _epsilon) {
      // Opened by the panel's own button, the keyboard only goes down: a rise
      // is a tap in the note asking for it back.
      _open = false;
      _returning = true;
      log.info(
        'close: the keyboard is coming back, inset=${_fmt(inset)} '
        'height=${_fmt(height)}',
      );
    }
    if (_returning && inset >= height - _epsilon) _returning = false;
    _settleSoon();
    if (!silent && (showing || wasShowing)) notifyListeners();
  }

  /// The space the shell keeps under the panel, measured with no keyboard up.
  void floorMeasured(double floor) {
    final moved = _floor == null || (_floor! - floor).abs() > _epsilon;
    _floor = floor;
    if (moved && showing) notifyListeners();
  }

  /// The note lost its focus: nothing to type into, and no keyboard to bring
  /// back.
  void _onFocus() {
    if (_focus.hasFocus || !showing) return;
    log.info('close: the note lost its focus');
    _open = false;
    _returning = false;
    _timer?.cancel();
    notifyListeners();
  }

  void _settleSoon() {
    _timer?.cancel();
    if (_returning || (!_open && _inset > 0)) {
      _timer = Timer(settleDelay, _settled);
    }
  }

  void _settled() {
    if (_returning) {
      // The keyboard stopped short of the panel — or never came, with a
      // hardware keyboard: the panel is done.
      _returning = false;
      notifyListeners();
    }
    if (!_open && _inset > 0) _cache(_inset);
  }

  void _cache(double height) {
    final known = cachedHeight;
    if (known != null && (known - height).abs() <= _epsilon) return;
    if (_landscape) {
      _landscapeHeight = height;
    } else {
      _portraitHeight = height;
    }
    log.debug('keyboard height: ${_fmt(height)} landscape=$_landscape');
  }

  static String _fmt(double value) => value.toStringAsFixed(1);

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _timer?.cancel();
    position.dispose();
    super.dispose();
  }
}
