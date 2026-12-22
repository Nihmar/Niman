/// What the settings search weighs of an answer: the words it is looked up
/// by, whoever lists it — the settings themselves, or the command palette
/// (#229).
abstract interface class SettingsSearchable {
  /// What it is called.
  String get title;

  /// The name of the area it is in; an area's own name for an area.
  String get areaTitle;

  /// Words that find it without being its title, in phrases separated by
  /// commas.
  String get keywords;

  /// Whether it is an area rather than a row of one.
  bool get isArea;
}
