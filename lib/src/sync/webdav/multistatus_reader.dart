import 'package:niman/src/sync/webdav/multistatus_response.dart';
import 'package:xml/xml_events.dart';

/// The `DAV:` namespace.
const String davNamespace = 'DAV:';

/// The ownCloud / Nextcloud namespace (`oc:fileid`, `oc:checksums`).
const String ocNamespace = 'http://owncloud.org/ns';

/// Reads the `response` elements of a multistatus document one XML event at
/// a time, with no tree of the document.
///
/// A folder of six thousand files answers with more than two million
/// characters. As a tree that is some hundred thousand nodes, built to be
/// read once and dropped; the events carry the same text and cost a fraction
/// of it (`test/perf/sync_scan_perf_test.dart`).
///
/// It is a walk by depth: `multistatus` / `response` / `propstat` / `prop` /
/// the property / what is in it. An element of another name, or of another
/// namespace, is passed over with everything under it; one with no namespace
/// at all counts as the one expected, as some servers send them.
final class MultistatusReader {
  new _(this._onWrongRoot);

  /// The responses of [body], in order.
  ///
  /// Throws the `XmlException` of a document that does not parse, and calls
  /// [onWrongRoot], which must throw, for one that is not a multistatus.
  static List<MultistatusResponse> read(
    String body, {
    required Never Function(String name) onWrongRoot,
  }) {
    final reader = MultistatusReader._(onWrongRoot);
    parseEvents(
      body,
      validateDocument: true,
      validateNesting: true,
      withNamespace: true,
    ).forEach(reader._visit);
    return reader._responses;
  }

  final Never Function(String name) _onWrongRoot;
  final List<MultistatusResponse> _responses = [];

  /// The properties the sync reads, and the namespace of each.
  static const Map<String, String> _properties = {
    'resourcetype': davNamespace,
    'getetag': davNamespace,
    'getcontentlength': davNamespace,
    'getlastmodified': davNamespace,
    'fileid': ocNamespace,
    'checksums': ocNamespace,
  };

  /// How many elements are open.
  int _depth = 0;

  /// The depth of the element being passed over, or null.
  int? _skipping;

  /// The depth of the element whose text is being kept, or null; what takes
  /// the text when it ends; and the text so far.
  int? _keeping;
  void Function(String text)? _keep;
  final StringBuffer _text = StringBuffer();

  /// The response and the propstat open now, or the last ones.
  late MultistatusResponse _response;
  late MultistatusPropstat _propstat;

  /// The property open now, for the `collection` in a `resourcetype`.
  String? _property;

  void _visit(XmlEvent event) {
    switch (event) {
      case XmlStartElementEvent():
        _depth++;
        if (_skipping == null) _open(event);
        if (event.isSelfClosing) _close();
      case XmlEndElementEvent():
        _close();
      case XmlTextEvent():
        if (_keeping != null) _text.write(event.value);
      case XmlCDATAEvent():
        if (_keeping != null) _text.write(event.value);
    }
  }

  void _open(XmlStartElementEvent element) {
    final name = element.localName;
    switch (_depth) {
      case 1:
        if (!_isIn(element, davNamespace) || name != 'multistatus') {
          _onWrongRoot(name);
        }
      case 2 when name == 'response' && _isIn(element, davNamespace):
        _responses.add(_response = MultistatusResponse());
      case 3 when _isIn(element, davNamespace):
        final response = _response;
        switch (name) {
          case 'href':
            _keepText((text) => response.href ??= text);
          case 'status':
            _keepText((text) => response.status ??= text);
          case 'propstat':
            response.propstats.add(_propstat = MultistatusPropstat());
          default:
            _skipping = _depth;
        }
      case 4 when _isIn(element, davNamespace):
        final propstat = _propstat;
        switch (name) {
          case 'status':
            _keepText((text) => propstat.status ??= text);
          case 'prop':
            break;
          default:
            _skipping = _depth;
        }
      case 5:
        final namespace = _properties[name];
        final properties = _propstat.properties;
        if (namespace == null ||
            !_isIn(element, namespace) ||
            properties.containsKey(name)) {
          _skipping = _depth;
          return;
        }
        _property = name;
        properties[name] = '';
        _keepText((text) => properties[name] = text);
      case 6
          when name == 'collection' &&
              _property == 'resourcetype' &&
              _isIn(element, davNamespace):
        _propstat.isCollection = true;
      case > 5:
        // Inside a property: its text counts, whatever holds it.
        break;
      default:
        _skipping = _depth;
    }
  }

  void _keepText(void Function(String text) keep) {
    _keeping = _depth;
    _keep = keep;
    _text.clear();
  }

  void _close() {
    if (_skipping == _depth) _skipping = null;
    if (_keeping == _depth) {
      _keep!(_text.toString());
      _keeping = null;
      _keep = null;
    }
    _depth--;
  }

  static bool _isIn(XmlStartElementEvent element, String namespace) {
    final uri = element.namespaceUri;
    return uri == namespace || uri == null;
  }
}
