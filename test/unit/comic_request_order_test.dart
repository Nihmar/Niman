// Which waiting page the comic's worker serves next (#1420): the pages the
// reader is on, nearest the first one first, else the newest asked for.
import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_messages.dart';
import 'package:niman/src/comic/comic_request_order.dart';

void main() {
  Queue<ComicPageRequest> asked(List<int> pages) => Queue.of([
    for (var i = 0; i < pages.length; i++) ComicPageRequest(i, pages[i]),
  ]);

  List<int> order(List<int> pages, ({int first, int last})? focus) {
    final waiting = asked(pages);
    final taken = <int>[];
    while (waiting.isNotEmpty) {
      taken.add(takeNextComicRequest(waiting, focus).index);
    }
    return taken;
  }

  test('with no focus the newest is served first', () {
    expect(order([3, 9, 1, 7], null), [7, 1, 9, 3]);
  });

  test('a page in focus goes before any other, however old', () {
    expect(order([5, 1, 2, 3, 4], (first: 5, last: 5)), [5, 4, 3, 2, 1]);
  });

  test('the pages in focus are served nearest the first, then the rest', () {
    expect(order([10, 12, 11, 2, 20, 13], (first: 11, last: 13)), [
      11,
      12,
      13,
      20,
      2,
      10,
    ]);
  });

  test('a focus no waiting page is in leaves the newest first', () {
    expect(order([1, 2, 3], (first: 8, last: 9)), [3, 2, 1]);
  });

  test('the same page asked twice is served once for each ask', () {
    final waiting = asked([4, 4, 7]);
    final taken = [
      for (var i = 0; i < 3; i++)
        takeNextComicRequest(waiting, (first: 4, last: 4)).id,
    ];
    expect(taken, [0, 1, 2]);
  });
}
