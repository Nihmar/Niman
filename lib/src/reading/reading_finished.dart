/// Where a file counts as read through (#1473, #1524).
library;

/// How far through a file the reader was (0 to 1) for it to be read through:
/// the last stretch of a book, the last page or two of a PDF or a comic. The
/// Home's *Continue reading* drops a file past it, a tree row shows a check,
/// and the reader arriving there marks the file as finished (#1524).
const double readingFinished = 0.98;
