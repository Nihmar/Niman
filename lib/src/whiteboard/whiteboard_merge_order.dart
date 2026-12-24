/// The order of the merged cards and arrows (#1613), which is what stands
/// over what.
library;

/// The ids of [kept] in one order: [local]'s, or [remote]'s when only that
/// device moved a card over another. An item the leading side does not have
/// goes over the one it was over on its own side.
List<String> mergedOrder({
  required List<String> base,
  required List<String> local,
  required List<String> remote,
  required Set<String> kept,
}) {
  final common = local.toSet().intersection(remote.toSet());
  List<String> shared(List<String> ids, Set<String> of) => [
    for (final id in ids)
      if (of.contains(id)) id,
  ];
  final before = shared(base, common);
  final known = before.toSet();
  final remoteLeads =
      _same(shared(local, known), before) &&
      !_same(shared(remote, known), before);
  final (lead, other) = remoteLeads ? (remote, local) : (local, remote);
  final order = [
    for (final id in lead)
      if (kept.contains(id)) id,
  ];
  final leading = lead.toSet();
  final following = other.toSet();
  // Where each one of the other side goes: after the last one before it that
  // is in the order, and after what the leading side alone put there.
  final after = <String?, List<String>>{};
  String? previous;
  for (final id in other) {
    if (!kept.contains(id)) continue;
    if (leading.contains(id)) {
      previous = id;
    } else {
      (after[previous] ??= []).add(id);
    }
  }
  if (after.isEmpty) return order;
  final out = <String>[];
  String? anchor;
  var waiting = after.remove(null);
  for (final id in order) {
    if (following.contains(id)) {
      out.addAll(waiting ?? const []);
      anchor = id;
      waiting = after.remove(anchor);
    }
    out.add(id);
  }
  return out..addAll(waiting ?? const []);
}

bool _same(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
