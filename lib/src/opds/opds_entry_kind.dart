/// What an entry of a feed is for.
library;

/// Decided per entry, from its links, never from the feed's own `kind`:
/// the Jellyfin plugin labels its acquisition feeds as navigation.
enum OpdsEntryKind {
  /// A publication: it has at least one acquisition link.
  acquisition,

  /// A door to another feed: it has a link to one, and no acquisition.
  navigation,

  /// Neither: a note, or an entry whose links this client cannot use.
  other,
}
