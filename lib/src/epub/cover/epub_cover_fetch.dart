/// Downloading a picture to be a book's cover, from its address.
library;

import 'dart:typed_data';

import 'package:niman/src/capture/capture_pictures.dart';
import 'package:niman/src/capture/fetch/page_fetch.dart';
import 'package:niman/src/core/run_apart.dart';

/// The bytes at [url], an http or https address, off the UI isolate: with the
/// redirects and the times of a captured page, and the weight of its
/// pictures.
///
/// What the server says of its type is not asked: what is no picture is found
/// out by its bytes (`prepareEpubCover`). Throws a [PageFetchException].
Future<Uint8List> fetchCoverPicture(Uri url) => runApart(() async {
  final fetched = await fetchWeb(
    url,
    limits: const PageFetchLimits(bytes: maxCapturedPictureBytes),
    accept: 'image/*,*/*;q=0.1',
  );
  return fetched.bytes;
});
