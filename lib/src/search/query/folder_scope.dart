/// The text that scopes a search to a folder (#1462).
library;

import 'package:niman/src/search/query/query_filter.dart';

/// The query that searches in the library-relative folder [folder]:
/// `in:Projects/2026 `, with the trailing space the caret goes after.
///
/// There is no second mechanism for a folder's scope: it is the `in:` filter
/// of the grammar, typed for the user, so it shows as a chip, can be taken
/// out, and is saved and recalled as the text it is. A folder with a space or
/// a quote in its name is quoted as [QueryFilter.quote] does, and reads back
/// as that folder. A backslash cannot be told from a separator, as the
/// grammar reads it: a folder named with one is not one `in:` can name.
String inFolderQuery(String folder) => 'in:${QueryFilter.quote(folder)} ';
