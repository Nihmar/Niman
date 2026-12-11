/// How an acquisition link says a publication is obtained.
library;

/// The `rel` of an acquisition link, as OPDS 1.2 names them.
enum OpdsAcquisitionKind {
  /// `http://opds-spec.org/acquisition`: the client may fetch it, with no
  /// word on payment.
  generic,

  /// `…/acquisition/open-access`: free, with no account.
  openAccess,

  /// `…/acquisition/borrow`: lent, through the library's own flow.
  borrow,

  /// `…/acquisition/buy`: paid for.
  buy,

  /// `…/acquisition/sample`: an excerpt.
  sample,

  /// `…/acquisition/subscribe`: for subscribers.
  subscribe;

  /// The prefix every acquisition `rel` starts with.
  static const String prefix = 'http://opds-spec.org/acquisition';

  /// The kind [rel] names, or null when it is not an acquisition relation.
  static OpdsAcquisitionKind? fromRel(String? rel) {
    if (rel == null || !rel.startsWith(prefix)) return null;
    return switch (rel.substring(prefix.length)) {
      '' => generic,
      '/open-access' => openAccess,
      '/borrow' => borrow,
      '/buy' => buy,
      '/sample' => sample,
      '/subscribe' => subscribe,
      _ => generic,
    };
  }

  /// Whether the link can be followed straight to the file: no payment, no
  /// loan, no subscription in the way.
  bool get isDirect => this == generic || this == openAccess || this == sample;
}
