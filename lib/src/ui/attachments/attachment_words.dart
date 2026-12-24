/// What the attachment manager says of a file (#1580).
library;

import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/ui/shelf/catalog_format_text.dart';
import 'package:niman/src/ui/strings.dart';

/// [bytes] as the manager writes it: `980 KB`, `4.1 MB`, `1.8 GB`.
String attachmentSize(int bytes) => catalogSizeText(bytes);

/// In how many notes [file] is used, in the words of a row ([short] is a
/// tile's). Nothing for a book no note names: it is read, not used.
String attachmentUse(Attachment file, {bool short = false}) => file.uses > 0
    ? short
          ? AppStrings.attachmentNotes(file.uses)
          : AppStrings.attachmentUsedIn(file.uses)
    : file.isBook
    ? ''
    : AppStrings.attachmentNotUsed;

/// [file] in one sentence, for a screen reader.
String attachmentLabel(Attachment file) => [
  file.name,
  if (file.folder.isNotEmpty) file.folder,
  if (attachmentUse(file) case final use when use.isNotEmpty) use,
  attachmentSize(file.size),
].join(', ');
