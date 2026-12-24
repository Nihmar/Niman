import 'package:niman/src/core/settings/features_introduction.dart';
import 'package:niman/src/todo/reminder_cancellation.dart';
import 'package:niman/src/ui/attachments/attachments_host.dart';
import 'package:niman/src/ui/settings_convert.dart';

/// What the settings ask of the shell around them, given down through the
/// settings the way the transcription models and the spell checker are:
/// the Features screen's reconcile and introduction (#1109), the
/// conversions Import, convert, export starts (#1411).
final class SettingsHost {
  /// A host with the [featureReconcile] of the shell's todo controller, the
  /// [introduction] the Features screen opens with, and the [convert]
  /// Import, convert, export starts.
  const new({
    this.featureReconcile,
    this.introduction = FeaturesIntroduction.none,
    this.convert,
    this.attachments,
  });

  /// The answer to *how many reminders did that cancel*, once the
  /// reminders follow a switch just flipped: the todo controller's
  /// `featureReconcile`. The screen only reads it — the controller listens
  /// to the library's features and reconciles on its own. Null where no
  /// shell is wired (a test of the screen alone): nothing is said.
  final Future<ReminderCancellation> Function()? featureReconcile;

  /// The card above the presets: the introduction a normal open of the
  /// library asked for, or none. Leaving the screen with one up records
  /// that it was seen.
  final FeaturesIntroduction introduction;

  /// The conversions Import, convert, export starts: the note on screen, the
  /// library, books and pages picked. Null where no shell is wired (a test of
  /// the settings alone): the area then has no Convert section.
  final SettingsConvert? convert;

  /// The attachment manager's side of the shell, which Settings opens it with
  /// (#1580). Null where no shell is wired: there is then no way to it here.
  final AttachmentsHost Function()? attachments;

  /// This host with [introduction] set.
  SettingsHost withIntroduction(FeaturesIntroduction introduction) =>
      SettingsHost(
        featureReconcile: featureReconcile,
        introduction: introduction,
        convert: convert,
        attachments: attachments,
      );
}
