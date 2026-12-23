import 'package:flutter/material.dart';
import 'package:niman/src/calendar/calendar_txt_tokens.dart';
import 'package:niman/src/todo/todo_txt_tokens.dart';
import 'package:niman/src/ui/file_family.dart';

/// The icon for a file, chosen by its name or path.
///
/// A note is a document, an image is an image: the icon says what the row
/// opens as, which is the one thing the name does not always make
/// obvious at a glance.
IconData fileIconFor(String name) => fileFamilyOf(name).outline;

/// The filled [fileIconFor], for the row of the current file.
IconData currentFileIconFor(String name) => fileFamilyOf(name).filled;

/// The family of the file [name], by its extension — and, among the `.txt`
/// files, by the names the app reads as its task and event lists.
FileFamily fileFamilyOf(String name) {
  final base = name.substring(name.lastIndexOf('/') + 1);
  final dot = base.lastIndexOf('.');
  final extension = dot <= 0 ? '' : base.substring(dot + 1).toLowerCase();
  return switch (extension) {
    'md' || 'markdown' => FileFamily.note,
    'txt' when isTodoTxtFile(base) => FileFamily.todo,
    'txt' when isCalendarTxtFile(base) => FileFamily.calendar,
    'txt' || 'text' => FileFamily.text,
    'html' || 'htm' || 'xhtml' => FileFamily.web,
    'epub' => FileFamily.book,
    'canvas' => FileFamily.whiteboard,
    'pdf' => FileFamily.pdf,
    'cbz' || 'cbr' || 'cb7' || 'cbt' => FileFamily.comic,
    'png' ||
    'jpg' ||
    'jpeg' ||
    'gif' ||
    'webp' ||
    'bmp' ||
    'svg' ||
    'tif' ||
    'tiff' ||
    'heic' ||
    'avif' => FileFamily.image,
    'mp3' ||
    'wav' ||
    'm4a' ||
    'ogg' ||
    'oga' ||
    'opus' ||
    'aac' ||
    'flac' ||
    '3gp' => FileFamily.audio,
    'mp4' || 'm4v' || 'mov' || 'mkv' || 'webm' || 'avi' => FileFamily.video,
    'zip' || 'gz' || 'tar' || '7z' || 'rar' => FileFamily.archive,
    'csv' || 'tsv' || 'xls' || 'xlsx' || 'ods' => FileFamily.table,
    'json' ||
    'yaml' ||
    'yml' ||
    'toml' ||
    'xml' ||
    'css' ||
    'js' ||
    'ts' ||
    'dart' ||
    'py' ||
    'sh' => FileFamily.code,
    'doc' || 'docx' || 'odt' || 'rtf' => FileFamily.document,
    'ppt' || 'pptx' || 'odp' => FileFamily.slides,
    _ => FileFamily.other,
  };
}
