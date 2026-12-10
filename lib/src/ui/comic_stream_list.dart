/// The scrolling list of a comic read as a stream (#1420): a [ListView] in
/// all but the sliver, which is a [ComicStreamSliver]. It says how many pages
/// there are to a screen reader, as a [ListView.builder] does for its items
/// (#1440).
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/comic_stream_geometry.dart';
import 'package:niman/src/ui/comic_stream_sliver.dart';

/// The pages [itemBuilder] builds, scrolled, where [stream] puts them.
final class ComicStreamList extends BoxScrollView {
  /// The [stream]'s pages, each built by [itemBuilder].
  new({
    required this.stream,
    required this.itemBuilder,
    super.controller,
    super.physics,
    super.scrollCacheExtent,
    super.key,
  }) : super(semanticChildCount: stream.pageCount);

  /// Where each page starts, and how high the column is.
  final ComicStreamGeometry stream;

  /// Builds the page it is given, counted from 0.
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget buildChildLayout(BuildContext context) => ComicStreamSliver(
    stream: stream,
    delegate: SliverChildBuilderDelegate(
      itemBuilder,
      childCount: stream.pageCount,
      addAutomaticKeepAlives: false,
    ),
  );
}
