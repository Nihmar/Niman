// The Japanese strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: missing_whitespace_between_adjacent_strings,
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class JapaneseStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    '1月',
    '2月',
    '3月',
    '4月',
    '5月',
    '6月',
    '7月',
    '8月',
    '9月',
    '10月',
    '11月',
    '12月',
  ];
  @override
  List<String> get monthNamesShort => const [
    '1月',
    '2月',
    '3月',
    '4月',
    '5月',
    '6月',
    '7月',
    '8月',
    '9月',
    '10月',
    '11月',
    '12月',
  ];
  @override
  List<String> get weekdayNames => const [
    '月曜日',
    '火曜日',
    '水曜日',
    '木曜日',
    '金曜日',
    '土曜日',
    '日曜日',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    '月',
    '火',
    '水',
    '木',
    '金',
    '土',
    '日',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'ごみ箱';
  @override
  String get trashOpenTitle => 'ごみ箱を開く';
  @override
  String get trashUseTitle => 'ごみ箱を使う';
  @override
  String get trashSubtitle => 'オフにすると、削除は元に戻せません';
  @override
  String get trashAutoEmptyTitle => 'ごみ箱の自動削除';
  @override
  String get trashAutoEmptySubtitle => 'ライブラリを開くと、古い削除は完全に消えます';
  @override
  String trashAutoEmptyValue(int days) => days == 0 ? 'しない' : '$days 日';
  @override
  String get debugLogsTitle => 'デバッグログ';
  @override
  String get debugLogsSubtitle => 'アプリのイベントをメモリ上のバッファに記録する';
  @override
  String get lineNumbersTitle => '行番号';
  @override
  String get lineNumbersSubtitle => 'エディタに行番号の列を表示する';
  @override
  String get readableLineLengthTitle => '読みやすい行の長さ';
  @override
  String get readableLineLengthSubtitle => 'ノートの本文をウィンドウの全幅ではなく中央の列に収める';
  @override
  String get noteColumnWidthTitle => '列の幅';
  @override
  String get noteColumnWidthSubtitle => 'ノートの列の幅（100% が既定）';
  @override
  String get keyboardOnOpenTitle => '開いたときのキーボード';
  @override
  String get keyboardOnOpenSubtitle =>
      'ノートを開くとすぐにキーボードを表示します。オフのときは最初のタップで表示します。';
  @override
  String get editorKindSource => 'Markdown ソース';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle => '# や ** などの記号も見えるテキスト';
  @override
  String get editorKindWysiwygSubtitle => 'その場で編集する整形済みテキスト';
  @override
  String get editorKindLastOn => '少なくとも 1 つのエディターはオンのままにします';
  @override
  String get settingsFolderToCreate => '未作成';
  @override
  String get settingsFolderOnUse => 'ないフォルダーは、最初に必要になったときに作られます。';
  @override
  String get settingsFolderIsFile => '同じ名前のファイルがあります';
  @override
  String get settingsFolderUnreadable => '読み取れません';
  @override
  String get settingsSearchHint => '設定を検索';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1件の設定が見つかりました' : '$count件の設定が見つかりました';
  @override
  String get settingsSearchNothing => 'この名前の設定はありません。短い言葉で試すか、次を開いてください:';
  @override
  String get settingsSearchFeaturesHint => 'オンにできるものすべて';
  @override
  String get settingsWordsThemes => 'ダークモード, ライト, 暗い, 夜, 色, 配色';
  @override
  String get settingsWordsTextSize => '大きい文字, 小さい文字, ズーム, 拡大, フォントサイズ';
  @override
  String get settingsWordsSpelling => 'スペル, つづり, 誤字, 間違い, 赤い下線';
  @override
  String get settingsWordsSync => 'バックアップ, クラウド, パスワード, アカウント, 他の端末';
  @override
  String get settingsWordsShortcuts => 'キー, キーの組み合わせ, ホットキー';
  @override
  String get settingsWordsFolders => '場所, 保存先, ディレクトリ';
  @override
  String get settingsWordsClock => '時計, 時間';
  @override
  String get settingsWordsTray => '最小化, バックグラウンド, アイコン, 閉じるボタン';
  @override
  String get settingsWordsFeatures => 'プリセット, オンにする, オフにする, 隠す, シンプル';
  @override
  String get settingsWordsAbout => 'このアプリについて, バージョン, 情報, ヘルプ, 問題を報告';
  @override
  String get settingsWordsProperties => 'メタデータ, ヘッダー, 項目';
  @override
  String get settingsWordsOcr => 'スキャン, 写真, 画像の文字';
  @override
  String get settingsWordsTranscription => '音声, 口述, 音声入力, 録音';
  @override
  String get settingsWordsTrash => '復元, 元に戻す, 削除したノート, 以前のバージョン';
  @override
  String get settingsWordsReminders => '通知, お知らせ, アラーム';
  @override
  String get settingsWordsNavigation => '下のバー, タブ, メニュー, 開始ページ';
  @override
  String get settingsWordsStudy => '単語カード, 間隔反復, デッキ, 復習';
  @override
  String get settingsWordsIndex => '修復, ノートが見つからない, 検索できない';
  @override
  String get settingsWordsDictionaries => '意味, 定義, 単語を調べる, 語彙';
  @override
  String get settingsToggleOn => 'オン';
  @override
  String get settingsToggleOff => 'オフ';
  @override
  String settingTurnOnFirst(String setting) => '先に「$setting」をオンにしてください';
  @override
  String get switchToWysiwygTooltip => 'WYSIWYG エディタに切り替え';
  @override
  String get switchToSourceTooltip => 'Markdown ソースに切り替え';
  @override
  String get switchToSourceLabel => 'ソース';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => '外観と読書';
  @override
  String get settingsSectionEditor => 'エディタ';
  @override
  String get settingsEditorLook => 'エディタの見た目';
  @override
  String get settingsEditorTidy => 'Markdown の整形';
  @override
  String get settingsSectionReminders => 'リマインダー';
  @override
  String get keyboardShortcutsTitle => 'キーボードショートカット';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'ライブラリ $name';
  @override
  String get settingsGroupLibraryHint => 'このライブラリにのみ適用';
  @override
  String get settingsGroupAppHint => 'すべてのライブラリに適用';
  @override
  String get settingsAreaGeneral => '一般';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? '言語、通知領域、アップデート' : '言語、アップデート';
  @override
  String get settingsAreaHelp => 'ヘルプと情報';
  @override
  String get settingsHelpHint => 'コマンド、Markdown チートシート、変更履歴、診断';
  @override
  String get settingsAppearanceHint => 'テキスト、本、コミック';
  @override
  String get settingsSectionDiagnostics => '診断';
  @override
  String get settingsAreaJournal => '日記とカレンダー';
  @override
  String get settingsJournalHint => 'エントリ、予定、リマインダー';
  @override
  String get settingsAreaIndex => 'インデックスと検索';
  @override
  String get settingsIndexHint => 'PDF と本、インデックスの修復';
  @override
  String get settingsSectionSearchMisses => '検索でノートが見つからないとき';
  @override
  String get reindexSubtitle => 'ディスクからノートを読み直します。まずこちらを試してください。';
  @override
  String get rebuildIndexSubtitle => '最初から作り直します。ノートには手を加えません。';
  @override
  String get settingsAreaTransfer => '読み込み、変換、エクスポート';
  @override
  String get settingsSectionImport => '読み込み';
  @override
  String get settingsSectionConvert => '変換';
  @override
  String get settingsSectionCalendars => 'カレンダー';
  @override
  String get settingsScopeDevice => 'このデバイスのみ';
  @override
  String get settingsScopeLibrary => 'このライブラリ用、すべてのデバイスで共通';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'フォルダとパス';
  @override
  String get settingsAreaTrashHistory => 'ごみ箱と履歴';
  @override
  String get settingsAreaKeyboardDisabled => '接続された物理キーボードが必要です';
  @override
  String get settingsSectionUpdates => 'アップデート';
  @override
  String get autoUpdateTitle => '自動アップデート';
  @override
  String get autoUpdateSubtitle => '起動時と 6 時間ごとに GitHub Releases を確認';
  @override
  String get checkForUpdatesTitle => 'アップデートを確認';
  @override
  String updateAvailableMessage(Object version) => 'Niman $version が利用可能です';
  @override
  String get updateUpToDate => 'Niman は最新です';
  @override
  String get updateNoneFound => '新しいバージョンはまだ見つかっていません';
  @override
  String get updateCheckFailed => 'アップデートの確認に失敗しました';
  @override
  String get updateInstallerStarted => 'インストーラーを起動しました';
  @override
  String updateDownloading(Object percent) => 'ダウンロード中… $percent%';
  @override
  String get updateLater => '後で';
  @override
  String get updateInstallPermissionTitle => 'アップデートのインストールを許可';
  @override
  String get updateInstallPermissionBody =>
      'Niman が自身のアップデートをインストールする前に、Android が一度だけ確認します。Niman '
      'の「この提供元のアプリを許可」をオンにして戻ると、インストールが続きます。';
  @override
  String get updateOpenSettings => '設定を開く';
  @override
  String get updateInstallerFailed => 'インストーラーを開けませんでした';
  @override
  String get updateInstallPermissionMissing =>
      'Niman にアプリのインストールが許可されるまで、アッ'
      'プデートはインストールできません。ダウンロードしたファイ'
      'ルは保持されています。「ダウンロード」を押すと、再ダウン'
      'ロードせずにインストールします。';
  @override
  String get updateReleasePage => 'リリースページ';
  @override
  String get updateTestingBuild => 'テスト版は自動で更新されません。次の版は手動でインストールしてください。';
  @override
  String get updateFromAppStore => 'App Store が Niman を最新に保ちます。';
  @override
  String get updateFromReleasePage =>
      'パソコンでは Niman は自動で更新されません。新しいバージョンを GitHub '
      'からダウンロードし、このバージョンと同じ方法でインストールしてください。';
  @override
  String get settingsSpellCheckTitle => 'スペルチェック';
  @override
  String get settingsSpellCheckSubtitle => '入力しながらスペルミスに下線をつけます。';
  @override
  String get spellCheckDictionaryTitle => '辞書';
  @override
  String get spellCheckDictionarySystem => 'システム既定';
  @override
  String get spellCheckDictionaryChoiceTitle => '辞書を選択';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'このライブラリに使われる各言語を選択してください。単語は選択した辞書のどれかに存在すれば正しく、選択がなければシステム言語が判断します。';
  @override
  String get spellCheckNoDictionaries => 'このシステムで辞書が見つかりませんでした。';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'スペルチェック';
  @override
  String get spellCheckTitle => 'スペル';
  @override
  String get spellCheckEmpty => 'スペルミスはありません。';
  @override
  String get spellLanguageLabel => 'このノートの言語';
  @override
  String get spellLanguageAuto => 'ライブラリの言語';
  @override
  String get spellLanguageMissing => 'この言語の辞書がないため、ノートはチェックされません。';
  @override
  String get spellCheckUnavailable => 'hunspell がこのシステムにインストールされていません。';
  @override
  String get spellCheckNoSuggestions => '候補なし';
  @override
  String spellCheckCount(int count) => '未確認 $count 件';
  @override
  String spellCheckLine(int line) => '$line 行目';
  @override
  String get addWordToDictionary => '辞書に追加';
  @override
  String get spellCheckIgnore => '無視';

  @override
  String indentWidthValue(int spaces) => 'スペース $spaces 個';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => '明度';
  @override
  String get themeBrightnessSubtitle => 'ライト、ダーク、またはデバイスの設定に従う';
  @override
  String get themeBrightnessSystem => 'システム';
  @override
  String get themeBrightnessDay => 'ライト';
  @override
  String get themeBrightnessNight => 'ダーク';
  @override
  String get themeTitle => 'テーマ';
  @override
  String get themePaletteSystem => 'システム';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'テーマ';
  @override
  String get themesInUse => '使用中';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => '新しいテーマ';
  @override
  String get themeNewName => '名前';
  @override
  String get themeNewStartFrom => '開始元';
  @override
  String get themeNewRandom => 'ランダムな色';
  @override
  String get themeNameTaken => '同じ名前のテーマがすでにあります';
  @override
  String themeDeleteBody(String name) => '「$name」を削除しますか?色は元に戻せません。';
  @override
  String get themeDuplicate => '複製';
  @override
  String get themeMenuTooltip => 'テーマの操作';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => '編集';
  @override
  String get themeEditorTitle => 'テーマを編集';
  @override
  String get themeEditorChrome => 'インターフェース';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'タスクリスト (todo.txt)';
  @override
  String get themeEditorCalendar => 'カレンダー';
  @override
  String get calendarNewEvent => '新しい予定';
  @override
  String get calendarAdd => '追加';
  @override
  String get calendarEndOptional => '終了（任意）';
  @override
  String get calendarRemindMe => 'リマインド';
  @override
  String calendarRemindBefore(int minutes) => '$minutes分前';
  @override
  String get calendarLinePreview => '書き込まれる行';
  @override
  String get calendarAddEvent => '予定を追加';
  @override
  String get calendarOpenInFile => 'calendar.txt で開く';
  @override
  String calendarReminderAt(String time) => '$time にリマインド';
  @override
  String get calendarEndsNever => '終了しない';
  @override
  String calendarEndsOn(String date) => '$date に終了';
  @override
  String get calendarSkipAction => 'スキップ';
  @override
  String get calendarScopeEditTitle => '繰り返す予定を編集';
  @override
  String get calendarScopeDeleteTitle => '繰り返す予定を削除';
  @override
  String get calendarScopeThis => 'この予定のみ';
  @override
  String get calendarScopeFollowing => 'この予定以降すべて';
  @override
  String get calendarScopeAll => 'すべての予定';
  @override
  String get calendarEventDay => '日';
  @override
  String get journalCalendarTitle => 'カレンダー';
  @override
  String get journalCalendarNewTabTitle => 'エントリを新しいタブで開く';
  @override
  String get journalCalendarNewTabSubtitle =>
      'カレンダーから開いたエントリは、開いているノートと置き換わらずに専用のタブで開きます。スマートフォンでは、どのノートも常に開いたままです。';
  @override
  String get journalEventTimesTitle => '予定の時刻';
  @override
  String get journalEventTimesSubtitle => 'ファイルに書かれたまま、またはあなたの地域の時計で';
  @override
  String get journalEventTimesWritten => '書かれたまま';
  @override
  String get journalEventTimesClock => '時計';
  @override
  String get themeEditorRolesHint => '各色の名前は書き出したファイルと同じです';
  @override
  String get themeEditorDiscardTitle => '変更を破棄';
  @override
  String get themeEditorDiscardBody => '変更した色は保存されません';
  @override
  String get themeEditorDiscard => '破棄';
  @override
  String get themeEditorBadColor => '#RRGGBB の形式で入力';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => '書き出す';
  @override
  String themeExportDone(String where) => '$where に書き出しました';
  @override
  String themeFileFailed(String error) => 'テーマを移動できませんでした: $error';
  @override
  String get themeImport => '読み込む';
  @override
  String get themeImportInvalid => 'このファイルは Niman のテーマではありません';
  @override
  String themeImportVersion(int version) =>
      'このテーマは新しい Niman のものです (バージョン $version)';
  @override
  String themeImportBadRole(String role) => '「$role」の色がファイルにありません';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'UI の文字サイズ';
  @override
  String get uiTextScaleSubtitle => 'ツリー、タブ、ダイアログ; システム設定の上に重ねます';
  @override
  String get noteTextScaleTitle => 'ノートの文字サイズ';
  @override
  String get noteTextScaleSubtitle => 'エディタとプレビューは常に同じです';
  @override
  String get sourceFontTitle => 'ソースエディタのフォント';
  @override
  String get sourceFontSubtitle => 'ソースペインの書体。プレビューはノート自身の書体を保ちます';
  @override
  String get sourceFontMonospace => '等幅';
  @override
  String get sourceFontSansSerif => 'サンセリフ';
  @override
  String get sourceFontSerif => 'セリフ';
  @override
  String get epubLookTitle => '本の表示';
  @override
  String get epubLookSubtitle => 'EPUB の本のテーマ、フォント、文字サイズ（ノートとは別）';
  @override
  String get epubSameAsApp => 'アプリと同じ';
  @override
  String get epubFontTitle => 'フォント';
  @override
  String get epubFontSerif => '明朝体';
  @override
  String get epubFontSans => 'ゴシック体';
  @override
  String get epubFontMono => '等幅';
  @override
  String get epubTextSizeTitle => '文字サイズ';
  @override
  String get epubScopeThis => 'この本';
  @override
  String get epubScopeAll => 'すべての本';
  @override
  String get epubScopeThisHint => 'ここでの変更はこの本だけに適用されます';
  @override
  String get epubScopeAllHint => '独自の設定がない本に適用されます';
  @override
  String get epubUseSharedLook => 'すべての本の値を使う';
  @override
  String get epubThemeForAll => 'このタブはすべての本に適用されます';
  @override
  String get epubTwoPagesTitle => '広い画面で2ページ表示';
  @override
  String get epubHyphenateTitle => 'ハイフネーション';
  @override
  String get epubHyphenateMissing => 'この本の言語では使えません';
  @override
  String get epubIndentTitle => '最初の行の字下げ';
  @override
  String get epubWeightTitle => '文字の太さ';
  @override
  String get epubWeightOnlyLiterata => 'Literata のみ';
  @override
  String get epubTabText => '文字';
  @override
  String get epubTabParagraphs => '段落';
  @override
  String get epubTabPage => 'ページ';
  @override
  String get epubLetterSpacingTitle => '文字の間隔';
  @override
  String get epubWordSpacingTitle => '単語の間隔';
  @override
  String get epubLineSpacingTitle => '行間';
  @override
  String get epubParagraphSpacingTitle => '段落の間隔';
  @override
  String get epubMarginTitle => '余白';
  @override
  String get epubColumnAsNotes => 'ノートと同じ';
  @override
  String get epubJustifyTitle => '両端揃え';
  @override
  String get epubSpacingNone => 'なし';
  @override
  String get epubResetTab => 'このタブをリセット';
  @override
  String get epubColumnFull => '文字はすでに画面いっぱいです';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '本の $percent% · 全 $chapters 章中 第 $chapter 章';
  @override
  String epubProgressTime(String chapter, String book) =>
      '章 ≈ $chapter · 本 ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes 分' : '$hours 時間 $minutes 分';
  @override
  String get epubProgressShowBook => '本の進み具合を表示';
  @override
  String get epubProgressShowTime => '残り時間を表示';
  @override
  String get epubProgressShowChapter => '章の進み具合を表示';
  @override
  String get epubMoreTooltip => 'この本のその他の操作';

  @override
  String get epubEditAction => 'テキストを編集';

  @override
  String get epubEditFromHere => 'ここから編集';

  @override
  String get epubEditPreviousChapter => '前の章';

  @override
  String get epubEditNextChapter => '次の章';

  @override
  String get epubEditChecking => 'この本を編集できるか確認しています…';

  @override
  String get epubEditNeedsLibrary => '編集するには、本をライブラリに追加してください。';

  @override
  String get epubEditProtected => 'この本は保護されています（DRM）：編集できません。';

  @override
  String get epubEditSigned => 'この本は出版社の署名が付いています：変更すると署名が壊れます。';

  @override
  String get epubEditUnsupportedZip => 'この本のファイルは、安全に書き換えられない構造になっています。';

  @override
  String get epubEditNotABook => 'このファイルは EPUB の本ではありません。';

  @override
  String get epubEditUnreadable => '確認のためにこの本を読み込めませんでした。';

  @override
  String epubEditLocked(String reason) => '読み取り専用：$reason';

  @override
  String epubEditChapterLocked(String reason) => 'この章は編集できません：$reason';

  @override
  String epubEditChanged(int count) => count == 0 ? '変更なし' : '$count 段落を変更';

  @override
  String get epubEditDraftKept => '下書きをこの端末に保存しました';

  @override
  String epubEditStrip(int count) => '$count 段落が未保存';

  @override
  String get epubEditStripMerged =>
      'この変更を書いた後に、本が更新されました。テキストが同じ箇所には、変更をもう一度適用しました。';

  @override
  String get epubEditContinue => '編集を続ける';

  @override
  String get epubEditDiscard => '破棄';

  @override
  String get epubEditDiscardTitle => '変更を破棄しますか？';

  @override
  String get epubEditDiscardBody => 'この本の未保存の変更は失われます。元に戻すことはできません。';

  @override
  String epubEditUnplacedBanner(int count) => '変更された本に配置できなかった段落が $count 件あります';

  @override
  String get epubEditShow => '表示';

  @override
  String get epubEditUnplacedTitle => '配置できなかった段落';

  @override
  String get epubEditUnplacedBody =>
      'これらを書いた後に、本が更新されました。正しい位置に戻すか、破棄するまで、ここに保管されます。';

  @override
  String get epubEditCopy => 'コピー';

  @override
  String get epubEditDismiss => '破棄';

  @override
  String get epubEditBookChanged => 'この本は、開いた後にディスク上で変更されました。読み込み直しています。';

  @override
  String get epubEditLoadFailed => 'この章を編集用に開けませんでした。';

  @override
  String epubEditEditorLabel(String chapter) => '$chapter を編集中';

  @override
  String get epubEditLineBreak => '段落内の改行';

  @override
  String get epubEditNewParagraph => '新しい段落';

  @override
  String get epubEditLeaveTitle => '未保存の変更を残して閉じますか？';

  @override
  String get epubEditLeaveBody =>
      'この本にはまだ保存されていない変更があります。後で続けられるよう、この端末に下書きとして残すか、破棄してください。破棄は元に戻せません。';

  @override
  String get epubEditLeaveKeep => '下書きを残して閉じる';

  @override
  String get epubEditPreviousChange => '前の変更';

  @override
  String get epubEditNextChange => '次の変更';

  @override
  String get epubEditNoChangeToShow => '本文に表示できるものはありません。残っている変更は、削除した段落です。';

  @override
  String get epubEditReadTooltip => '閲覧に戻ります。変更はこの端末に下書きとして残ります。';

  @override
  String get epubEditSaveTooltip => '変更を確認してから、本に保存します';

  @override
  String get epubEditCancelTooltip => '編集を終了します。変更がある場合は、その扱いを選べます。';

  @override
  String get epubReplaceTitle => '本の中で置換';

  @override
  String epubReplaceFound(int hits, int chapters) => '$chapters 章に $hits 件';

  @override
  String epubReplaceChosen(int count) => '$count 件を選択';

  @override
  String get epubReplaceChooseAll => 'すべての結果を選択';

  @override
  String get epubReplaceScope => '見出し、段落、リスト項目、引用、脚注を検索します。表とコードは検索しません。';

  @override
  String epubReplaceButton(int count) => '選択した $count 件を置換';

  @override
  String epubReplaceRow(String before, String after) => '「$before」を「$after」に';

  @override
  String epubReplaceDone(int count) => '置換: $count 件。';

  @override
  String epubReplaceLeft(int count) => '未置換: $count 件';

  @override
  String get epubReplaceWhyLocked => '編集できないテキストの中';

  @override
  String get epubReplaceWhyChanged => 'その間にテキストが変わりました';

  @override
  String get epubReplaceWhyEmpties => '段落に何も残らなくなります';

  @override
  String get epubReplaceWhyLink => 'リンクのテキストがなくなります';

  @override
  String get epubReplaceWhyUnwritable => 'その場所には書き込めません';

  @override
  String get epubReplaceWhyUnopened => '章を開けませんでした';

  @override
  String get epubLockBytes => '本文をバイト単位で元どおりに書き戻せない';

  @override
  String get epubLockNotXml => '章の構造が正しくない';

  @override
  String get epubLockNoBody => '章に本文がない';

  @override
  String get epubLockNotTraced => '本の中での位置が見つからなかった';

  @override
  String get epubLockSeveralElements => '本の複数の要素でできている';

  @override
  String get epubLockMergedCells => 'セルを結合した表';

  @override
  String get epubLockNestedTable => '表の中の表';

  @override
  String get epubLockUnevenRows => '行ごとにセル数が異なる表';

  @override
  String get epubLockSvg => 'ベクター図';

  @override
  String get epubLockFormula => '数式';

  @override
  String get epubLockForeign => 'テキストでは保持できない要素を含んでいる';

  @override
  String get epubLockMissingPicture => '本にない画像';

  @override
  String get epubLockCode => 'コード';

  @override
  String get epubLockTerm => '定義リストの用語';

  @override
  String get epubLockCallout => 'コールアウトまたは図';

  @override
  String get epubLockTextAfterList => '入れ子のリストの後の語句';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML ブロック';

  @override
  String get epubLockLinkDefinition => 'リンク定義';

  @override
  String get epubLockColumns => '列';

  @override
  String get epubLockAppBlock => '本が保持できないブロック';

  @override
  String get epubLockContents => '本の目次';

  @override
  String epubFailNotStorable(String what) => '本にはこれを保存できません：$what。';

  @override
  String get epubFailNoteAdded => '脚注は追加できません：章の脚注は本全体のものです。';

  @override
  String get epubFailNoteStillCited => '章がまだ引用している脚注の本文が取り除かれました。';

  @override
  String get epubFailDanglingNote => '存在しない脚注への参照があります。';

  @override
  String get epubFailTableColumns => '表の列は追加も削除もできません。';

  @override
  String get epubFailTableAlignment => '表の列に配置は設定できません。';

  @override
  String get epubFailTaskBox => 'リスト項目にチェックボックスを追加したり外したりすることはできません。';

  @override
  String get epubFailKindChange => 'ブロックをこの種類のブロックにはできません。';

  @override
  String get epubFailNoPlace => '章にこのブロックを置く場所がありません。';

  @override
  String get epubFailFormatting => 'この段落の書式は変更できません。';

  @override
  String get epubFailRunsMerge => 'これを取り除くと、前後のテキストが1つの段落につながってしまいます。';

  @override
  String get epubFailItemShape => 'リスト項目または脚注に入れられるブロックは1つだけです。';

  @override
  String get epubFailEmptyChapter => '章に本文が残らなくなります。';

  @override
  String get epubFailUnreadable => '本のブロックを安全に読み取れませんでした。';

  @override
  String get epubFailMismatch => '章が書いたとおりに読み戻せなくなります。';

  @override
  String get epubFailMalformed => '章の構造が正しくなくなります。';

  @override
  String get epubEditElsewhere => 'この本は別の場所で編集されています。';

  @override
  String epubReviewTitleIn(int count, String book) => '「$book」で $count 段落を変更';

  @override
  String get epubReviewWorking => '変更を読み込んでいます…';

  @override
  String get epubReviewKindChanged => '変更';

  @override
  String get epubReviewKindReformatted => '書式を変更';

  @override
  String get epubReviewKindAdded => '追加';

  @override
  String get epubReviewKindRemoved => '削除';

  @override
  String get epubReviewKindMoved => '移動';

  @override
  String get epubReviewBefore => '変更前';

  @override
  String get epubReviewAfter => '変更後';

  @override
  String get epubReviewUndo => 'この変更を元に戻す';

  @override
  String epubReviewHintFollow(int count) => 'ノート内の $count 個のマークを更新します';

  @override
  String epubReviewHintLost(int count) =>
      '$count 個のマークはノートに残りますが、本の中には場所がなくなります';

  @override
  String epubReviewHighlights(int count) => '$count 件のハイライトがテキストに追従します';

  @override
  String epubReviewAnnotations(int count) => '$count 件の注釈がテキストに追従します';

  @override
  String epubReviewBookmarks(int count) => '$count 件のブックマークがテキストに追従します';

  @override
  String epubReviewLinks(int count) => 'この本へのリンク $count 件を更新します';

  @override
  String epubReviewLost(int count) =>
      '$count 箇所は本の中に場所がなくなりました。そのハイライトはノートに残ります。';

  @override
  String epubReviewLostItem(String note, String quote) => '$note：「$quote」';

  @override
  String epubReviewQuotesKept(int count) => 'ノートで変更した引用 $count 件はそのまま残します。';

  @override
  String epubReviewUnread(int count) => '$count 件のノートを読み取れませんでした。保存時にもう一度試します。';

  @override
  String get epubReviewTrash => '元の本はごみ箱に入り、そこから復元できます。';

  @override
  String epubReviewSyncSize(String size) => '同期でファイル全体を再送信します（$size）。';

  @override
  String get epubReviewNoTrash => 'ごみ箱がオフです：元の本に戻す方法はありません。';

  @override
  String get epubReviewNoTrashConfirm => '戻せない状態で保存';

  @override
  String get epubReviewCannot => 'この段落は書き込めません';

  @override
  String get epubReviewGoTo => '段落へ移動';

  @override
  String get epubReviewSave => '本に保存';

  @override
  String get epubReviewDiscardAll => 'すべて破棄';

  @override
  String get epubReviewKeepWriting => '書き続ける';

  @override
  String get epubCoverMenu => '表紙を設定…';

  @override
  String get epubCoverTitle => '表紙を設定';

  @override
  String get epubCoverCurrent => '現在の表紙';

  @override
  String get epubCoverNew => '新しい表紙';

  @override
  String get epubCoverChoose => '画像を選択…';

  @override
  String get epubCoverFromLibrary => 'ライブラリから…';

  @override
  String get epubCoverPaste => '画像を貼り付け';

  @override
  String get epubCoverLink => '画像のアドレス';

  @override
  String get epubCoverClipboardEmpty => 'クリップボードに画像がありません。';

  @override
  String get epubCoverNotAPicture => 'Niman で読み込める画像ではありません。';

  @override
  String get epubCoverTooLarge => 'この画像は大きすぎます。';

  @override
  String get epubRewriteUnsaved =>
      'この本は編集中か、未保存の変更があります。保存または破棄してから、もう一度お試しください。';

  @override
  String get epubRewriteChangedOnDisk =>
      'その間に本がディスク上で変更されたため、何も書き込まれませんでした。もう一度お試しください。';

  @override
  String get epubCoverSet => '表紙を設定しました。';

  @override
  String get epubCoverSetTrash => '表紙を設定しました。元の本はゴミ箱にあります。';

  @override
  String get epubDetailsMenu => '詳細を編集…';

  @override
  String get epubDetailsTitle => '詳細を編集';

  @override
  String get epubDetailsTitleMissing => '本にはタイトルが必要です。';

  @override
  String get epubDetailsAddAuthor => '著者を追加';

  @override
  String get epubDetailsSortedAs => '並べ替え用の名前';

  @override
  String get epubDetailsNumber => '巻数';

  @override
  String get epubDetailsNumberWrong => '3 や 2.5 のような数字を入力してください。';

  @override
  String get epubDetailsYear => '出版年';

  @override
  String get epubDetailsYearWrong => '1923 のように年を数字で入力してください。';

  @override
  String get epubDetailsPublisher => '出版社';

  @override
  String get epubDetailsLanguageWrong => 'ja、en、pt-BR のような言語コードを入力してください。';

  @override
  String epubDetailsIdentifier(String id) => '識別子: $id';

  @override
  String get epubDetailsSubjects => '件名';

  @override
  String get epubDetailsAddSubject => '件名を追加';

  @override
  String get epubDetailsDescriptionNote => 'この説明には書式があり、変更すると失われます。';

  @override
  String get epubDetailsSavedTrash => '本に保存しました。元の本はゴミ箱にあります。';

  @override
  String get epubContentsDamaged => 'この本の目次は誤りのあるファイルに入っているため、編集できません。';

  @override
  String get epubContentsEdit => '目次を編集';

  @override
  String get epubContentsNone => 'この本には目次がありません。';

  @override
  String get epubContentsAddHere => 'ここに項目を追加';

  @override
  String get epubContentsFind => '本文の見出しを探す';

  @override
  String get epubContentsNoHeadings => '目次にまだない見出しは本文にありません。';

  @override
  String get epubContentsNote => '項目を削除しても章は削除されません。本文、ハイライト、リンクは元の場所に残ります。';

  @override
  String get epubContentsNotShown => '読書中は表示されません：タイトルがないか、開く場所がありません。';

  @override
  String get epubContentsFromText => '本文から';

  @override
  String get epubContentsDiffers =>
      'この本には新しいリーダー用と古いリーダー用の2つの目次があり、内容が一致していません。保存すると同じになります。';

  @override
  String get epubContentsOnlyStart => 'この章の中には印を付けられないため、項目は章の先頭を開きます。';

  @override
  String get epubContentsEmpty => '目次には少なくとも1つの項目が必要です。';

  @override
  String epubContentsLevel(int level) => 'レベル $level';

  @override
  String get shelfDescriptionMore => 'もっと見る';

  @override
  String get shelfDescriptionLess => '折りたたむ';

  @override
  String get epubReviewUnplacedNote => '未配置：下書きに残ります';

  @override
  String get epubReviewEmpty => '保存するものがありません。';

  @override
  String get epubReviewBroken => '変更を確認できませんでした。';

  @override
  String get epubReviewBrokenChanged =>
      '本がディスク上で変更されました。エディターに戻ってください：本を読み込み直します。';

  @override
  String get epubSaving => '保存しています…';

  @override
  String get epubSaved => '本に保存しました。';

  @override
  String get epubSaveChanged =>
      '書いている間に、本がディスク上で変更されました。変更は新しいテキストに適用されました：確認して、もう一度保存してください。';

  @override
  String get epubSaveUnverified => '新しい本が元の本と一致しなかったため、何も変更されませんでした。';

  @override
  String get epubSaveRefused => 'この本はもう編集できないため、何も変更されませんでした。';

  @override
  String get epubSaveUnwritable => '本を書き込めませんでした：空き容量または権限がありません。何も変更されませんでした。';

  @override
  String get epubSaveStale => '変更の確認中にテキストが変わりました。確認して、もう一度保存してください。';

  @override
  String epubSavedNotesFailed(int count) =>
      '本を保存しましたが、$count 件のノートを更新できませんでした。';

  @override
  String get epubSaveTryAgain => '再試行';

  @override
  String get epubSaveUnexpected => '本を保存できませんでした。何も変更されていません。詳細はログにあります。';

  @override
  String get epubShowControlsHint => 'コントロールを表示';
  @override
  String get epubStatusClockTitle => '全画面の時刻';
  @override
  String get epubStatusBatteryTitle => '全画面のバッテリー';
  @override
  String get epubStatusSubtitle => '本を全画面で読んでいるとき';

  // Books: read aloud (#1276).
  @override
  String get readAloud => '読み上げ';
  @override
  String get readAloudFromHere => 'ここから読み上げ';
  @override
  String get readAloudStop => '読み上げを停止';
  @override
  String get readAloudPrevious => '前の段落';
  @override
  String get readAloudNext => '次の段落';
  @override
  String get readAloudPause => '一時停止';
  @override
  String get readAloudResume => '再開';
  @override
  String readAloudSpeed(String speed) => '速度 $speed';
  @override
  String get readAloudSpeedTitle => '速度';
  @override
  String get readAloudVoice => '音声';
  @override
  String get readAloudVoiceTitle => '音声と速度';
  @override
  String readAloudVoiceNumber(int n) => '音声 $n';
  @override
  String get readAloudDefault => 'デフォルトの音声';
  @override
  String get readAloudLanguage => '言語';
  @override
  String get readAloudFromBook => '本から';
  @override
  String get readAloudOnDevice => '端末内';
  @override
  String get readAloudNeedsNetwork => 'ネットワークが必要';
  @override
  String readAloudListen(String voice) => '試聴: $voice';
  @override
  String get readAloudSettings => 'テキスト読み上げの設定';
  @override
  String get readAloudBackToVoice => '読み上げ位置に戻る';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · 段落 $paragraph/$paragraphs';
  @override
  String get readAloudPaused => '一時停止中';
  @override
  String get readAloudDeviceVoice => '端末の音声';
  @override
  String readAloudNoVoiceTitle(String language) => '$language の音声がありません';
  @override
  String readAloudNoVoiceBody(String language) =>
      'この本は $language '
      'ですが、端末にこの言語の音声がありません。システムのテキスト読み上げの設定で音声をインストールするか、デフォルトの音声で読み上げてください。';
  @override
  String get readAloudUseDefault => 'デフォルトの音声を使う';
  @override
  String get readAloudInstallVoice => '音声をインストール';
  @override
  String get readAloudSample => 'この音声はこのように読み上げます。';
  @override
  String get readAloudChannel => '読み上げ';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'リンクの形式';
  @override
  String get linkTypeSubtitle => 'エディタのリンクボタンが挿入するもの';
  @override
  String get linkTypeWikilink => 'ウィキリンク';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => '名前変更・移動後にリンクを更新';
  @override
  String get linkUpdateSubtitle => '名前を変更または移動したノートやフォルダを指すリンクの扱い';
  @override
  String get linkUpdateAutomatic => '自動';
  @override
  String get linkUpdateAsk => '毎回確認';
  @override
  String get linkUpdateNever => '更新しない';
  @override
  String get linkUpdateAskTitle => 'リンクを更新しますか？';
  @override
  String linkUpdateAskBody(int notes) =>
      '移動したものへリンクしているノート: $notes 件。リンクを更新しますか？';
  @override
  String get linkUpdateConfirm => '更新';
  @override
  String get linkUpdateKeep => 'そのままにする';
  @override
  String get newItemLocationTitle => '新しいノートとフォルダを作成する場所';
  @override
  String get newItemLocationRoot => 'ライブラリルート';
  @override
  String get newItemLocationOpenNote => '開いているノートのフォルダ';
  @override
  String get indentWidthTitle => 'インデント幅';
  @override
  String get indentWidthSubtitle => 'エディタでインデント 1 段あたりのスペース数';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => '言語';
  @override
  String get languageSubtitle => 'アプリ自身のテキストの言語';
  @override
  String get languageSystem => 'システム';
  @override
  String get weekStartTitle => '週の始まり';
  @override
  String get weekStartSubtitle =>
      'カレンダーが週を始める曜日。既定はシステムの設定。ここで選んだ曜日はライブラリのすべてのデバイスで使われます。';
  @override
  String get weekStartSystem => 'システム';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => '項目を追加';
  @override
  String get listAddTooltip => '項目を追加';
  @override
  String get listEmpty => 'まだ項目がありません';
  @override
  String get listDragHandleLabel => '項目を並べ替え';
  @override
  String get shoppingListName => '買い物リスト';
  @override
  String get checklistName => 'チェックリスト';
  @override
  String get shoppingQuantityLabel => '数量';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => '録音はまだありません';
  @override
  String get audioRecord => '録音';
  @override
  String get audioStop => '停止';
  @override
  String get audioPlay => '再生';
  @override
  String get audioDelete => '録音を削除';
  @override
  String get audioImport => '音声ファイルをインポート';
  @override
  String get audioRecording => '録音中…';
  @override
  String get audioPermissionDenied => 'マイクの権限がありません — 録音に必要です。';
  @override
  String get newAudioNoteTitle => '新しい音声ノート';
  @override
  String get newAudioNoteDefault => '録音';
  @override
  String get showAudioTooltip => '録音を表示';
  @override
  String get audioMessageHint => 'メモを入力…';
  @override
  String get audioSend => '送信';
  @override
  String get audioRename => '録音の名前を変更';
  @override
  String get audioDescriptionHint => 'この録音の説明を入力…';
  @override
  String get audioEditDescription => '説明を編集';
  @override
  String get audioCopyDescription => '説明をコピー';
  @override
  String get audioDescriptionCopied => '説明をコピーしました';
  @override
  String get audioDeleteNote => 'メモを削除';
  @override
  String get audioEditNote => 'メモを編集';
  @override
  String get audioPause => '一時停止';
  @override
  String get audioSpeed => '再生速度';
  @override
  String get audioEditTitle => 'タイトルを編集';
  @override
  String get audioTitleHint => 'この録音のタイトル…';
  @override
  String audioUntitled(int n) => '録音 $n';
  @override
  String get audioMoreActions => 'その他の操作';
  @override
  String get audioDiscardRecording => '録音を破棄';
  @override
  String get audioPauseRecording => '録音を一時停止';
  @override
  String get audioResumeRecording => '録音を再開';
  @override
  String get audioRecordingPaused => '一時停止中';
  @override
  String get audioSavingRecording => '保存中…';

  @override
  String get audioSlideUpToLock => '上にスライドしてロック';
  @override
  String get audioPlayFailed => '音声を再生できませんでした';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'クイックノート';
  @override
  String get trayOpen => 'Niman を開く';
  @override
  String get trayQuit => '終了';
  @override
  String get closeToTrayTitle => '閉じるとトレイに入れる';
  @override
  String get closeToTraySubtitle =>
      'ウィンドウの × で Niman を隠し、実行したままにします。リマインダーはそのまま届きます。終了はトレイのメニューから。';
  @override
  String get shortcutNewTodo => '新しい TODO';
  @override
  String get shortcutNewNote => '新しいノート';
  @override
  String get shortcutNewList => '新しいリスト';
  @override
  String get shortcutNewAudio => '新しい音声ノート';
  @override
  String get shortcutToggleSidebar => 'ファイルツリーの表示 / 非表示';
  @override
  String get shortcutCloseTab => '現在のノートを閉じる';
  @override
  String get shortcutReopenTab => '閉じたタブを開き直す';
  @override
  String get shortcutNextTab => '次の開いているノート';
  @override
  String get shortcutPreviousTab => '前の開いているノート';
  @override
  String get shortcutNoteBack => '戻る';
  @override
  String get shortcutNoteForward => '進む';
  @override
  String get shortcutEditorSection => 'エディタ内';
  @override
  String get shortcutFormatSection => '書式';
  @override
  String get shortcutCursorSection => 'カーソルと選択';
  @override
  String get cursorWordLeft => '単語の左へ';
  @override
  String get cursorWordRight => '単語の右へ';
  @override
  String get cursorRowStart => '表示行の先頭';
  @override
  String get cursorRowEnd => '表示行の末尾';
  @override
  String get cursorLineStart => '行の先頭';
  @override
  String get cursorLineEnd => '行の末尾';
  @override
  String get cursorNoteStart => 'ノートの先頭';
  @override
  String get cursorNoteEnd => 'ノートの末尾';
  @override
  String get cursorParagraphUp => '前の段落';
  @override
  String get cursorParagraphDown => '次の段落';
  @override
  String get cursorPageUp => 'ページアップ';
  @override
  String get cursorPageDown => 'ページダウン';
  @override
  String get cursorDeleteWordBefore => '前の単語を削除';
  @override
  String get cursorDeleteWordAfter => '次の単語を削除';
  @override
  String get cursorDeleteToLineStart => '行頭まで削除';
  @override
  String get cursorDeleteToLineEnd => '行末まで削除';
  @override
  String cursorSelect(String what) => '選択: $what';
  @override
  String get shortcutFind => '検索';
  @override
  String get shortcutReplace => '検索して置換';
  @override
  String get shortcutSavingNote => '変更は自動保存されます: 保存のショートカットはありません。';

  // Editor status bar.
  @override
  String get noteStatusLoading => '読み込み中…';
  @override
  String get noteStatusSaving => '保存中…';
  @override
  String get noteStatusUnsaved => '未保存';
  @override
  String get noteStatusSaved => '保存済み';
  @override
  String get noteStatusError => 'エラー';
  @override
  String get noteStatusSaveFailed => '保存できません · 再試行';
  @override
  String get noteSaveFailedSnack => 'このノートを保存できませんでした。Niman は再試行します。';
  @override
  String get noteStatusGone => 'ディスクにありません · 再保存';
  @override
  String get noteGoneSnack =>
      'このノートはもうディスク上にありません。テキストはここに保持されています。ステータスをタップすると再保存できます。';
  @override
  String noteHeldSaveFailed(String name) =>
      '「$name」を保存できませんでした。テキストはメモリに保持されています。';
  @override
  String get noteChangedOnDisk => '別のプログラムがこのノートを変更しました。その版は履歴に残してあります。';
  @override
  String get noteNotText => 'このファイルはテキストのノートではないため、Niman ではここに表示できません。';
  @override
  String get noteReadAsWindows1252 =>
      'このファイルは UTF-8 ではないため、Windows-1252 として読み込みました。保存すると UTF-8 で書き込まれます。';
  @override
  String get noteLoadFailed => 'このノートを開けませんでした。';
  @override
  String get noteLoadMissing => 'このノートのファイルはディスク上にありません。';
  @override
  String get noteLoadDenied => 'Niman にはこのノートを読み取る権限がありません。';
  @override
  String get noteLoadLocked => '別のプログラムがこのノートを使用しています。少し待ってからもう一度お試しください。';
  @override
  String wordCount(int count) => '$count 語';
  @override
  String wordGoalTooltip(int count, int goal) => '語数の目標: $count / $goal';
  @override
  String get outlineTooltip => 'アウトライン';
  @override
  String get outlineNoHeadings => '見出しなし';
  @override
  String get outlineNoTitle => '（無題）';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => '太字';
  @override
  String get toolbarItalic => '斜体';
  @override
  String get toolbarStrikethrough => '取り消し線';

  @override
  String get toolbarHighlight => 'ハイライト';
  @override
  String get toolbarSuperscript => '上付き文字';
  @override
  String get toolbarUnderline => '下線';
  @override
  String get toolbarLink => 'リンク';
  @override
  String get toolbarCode => 'コードブロック';
  @override
  String get toolbarImage => '画像の挿入';
  @override
  String get toolbarTable => '表';

  @override
  String get toolbarColumns => '段組み';

  @override
  String get columnsLeft => '左の段';

  @override
  String get columnsRight => '右の段';
  @override
  String get tableRow => '行';
  @override
  String get tableColumn => '列';
  @override
  String get tableAddRowAbove => '上に行を挿入';
  @override
  String get tableAddRowBelow => '下に行を挿入';
  @override
  String get tableMoveRowUp => '行を上へ移動';
  @override
  String get tableMoveRowDown => '行を下へ移動';
  @override
  String get tableDuplicateRow => '行を複製';
  @override
  String get tableDeleteRow => '行を削除';
  @override
  String get tableAddColumnLeft => '左に列を挿入';
  @override
  String get tableAddColumnRight => '右に列を挿入';
  @override
  String get tableMoveColumnLeft => '列を左へ移動';
  @override
  String get tableMoveColumnRight => '列を右へ移動';
  @override
  String get tableAlignLeft => '左揃え';
  @override
  String get tableAlignCenter => '中央揃え';
  @override
  String get tableAlignRight => '右揃え';
  @override
  String get tableDuplicateColumn => '列を複製';
  @override
  String get tableDeleteColumn => '列を削除';
  @override
  String get tableSortAscending => '列で並べ替え (A → Z)';
  @override
  String get tableSortDescending => '列で並べ替え (Z → A)';
  @override
  String get tableAddRow => '行を追加';
  @override
  String get tableAddColumn => '列を追加';
  @override
  String get cheatsheetTitle => 'Markdown チートシート';
  @override
  String get cheatsheetCopy => 'コピー';
  @override
  String get cheatsheetCopied => 'コピーしました';
  @override
  String get copyCode => 'コードをコピー';
  @override
  String get codeCopied => 'コードをコピーしました';
  @override
  String get cheatsheetInsert => 'ノートに挿入';
  @override
  String get cheatHeadings => '見出し';
  @override
  String get cheatEmphasis => '太字・斜体・取り消し線';
  @override
  String get cheatHtmlFormats => '下線・上付き・下付き';
  @override
  String get cheatLists => 'リスト';
  @override
  String get cheatChecklists => 'チェックリスト';
  @override
  String get cheatQuotes => '引用';

  @override
  String get cheatCallouts => 'コールアウト';
  @override
  String get cheatLinks => 'リンク';
  @override
  String get cheatWikilinks => 'ノートへのリンク';
  @override
  String get cheatEmbeds => '画像と埋め込み';
  @override
  String get cheatTags => 'タグ';
  @override
  String get cheatInlineCode => '文中のコード';
  @override
  String get cheatCodeBlocks => 'コードブロック';
  @override
  String get cheatMath => '数式';
  @override
  String get cheatTables => '表';

  @override
  String get cheatColumns => '段組み';
  @override
  String get cheatFootnotes => '脚注';
  @override
  String get cheatRule => '水平線';
  @override
  String get cheatFrontmatter => 'フロントマター';
  @override
  String get cheatEpubMetadata => 'EPUB メタデータ';
  @override
  String get cheatTemplates => 'テンプレートのプレースホルダー';
  @override
  String get menuAddLink => 'リンクを追加';
  @override
  String get menuAddExternalLink => '外部リンクを追加';
  @override
  String get menuOpenLink => 'リンクを開く';
  @override
  String get menuCopyLink => 'リンクをコピー';
  @override
  String get menuFormat => '書式';
  @override
  String get menuParagraph => '段落';
  @override
  String get menuInsert => '挿入';
  @override
  String get menuBody => '本文';
  @override
  String get formatSubscript => '下付き';
  @override
  String get formatInlineCode => 'コード';
  @override
  String get insertFootnote => '脚注';
  @override
  String get insertCallout => 'コールアウト';
  @override
  String get insertRule => '水平線';
  @override
  String get insertCodeBlock => 'コードブロック';
  @override
  String get insertMathBlock => '数式ブロック';
  @override
  String get menuHeadingWord => '見出し';
  @override
  String get toolbarHeading => '見出し';
  @override
  String get toolbarList => 'リスト';
  @override
  String get toolbarOrderedList => '番号付きリスト';
  @override
  String get toolbarChecklist => 'チェックリスト';
  @override
  String get toolbarQuote => '引用';
  @override
  String get toolbarIndent => 'インデントを拡大';
  @override
  String get toolbarOutdent => 'インデントを縮小';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'ツール';
  @override
  String get formatPanelOpen => '書式パネル';
  @override
  String get toolbarInlineMath => 'インライン数式';
  @override
  String get toolbarEmbedNote => 'ノートを埋め込む';
  @override
  String get formatPanelBack => 'キーボードに戻る';
  @override
  String get formatPanelBody => '本文';
  @override
  String get formatPanelImage => '画像';
  @override
  String get formatPanelNoImage => 'ライブラリ外では画像のコピー先がありません';
  @override
  String get editorToolsTitle => 'エディタのツール';
  @override
  String get toolCountListTitle => 'リストを集計';
  @override
  String get toolCountListSubtitle => '各行が挙げているものを合計し、チェックリストにします';
  @override
  String get toolCountListNeedsList => 'このノートには集計できるリストがありません';
  @override
  String get tallySourceLabel => 'リスト';
  @override
  String get tallyCutLabel => '各行の読み方';
  @override
  String get tallyCutDash => '名前 - 値';
  @override
  String get tallyCutColon => '名前: 値';
  @override
  String get tallyCutCommas => 'カンマ区切りの値';
  @override
  String get tallyCutWhole => '行全体を1つの値として';
  @override
  String get tallySortLabel => '並び順';
  @override
  String get tallySortCount => '多い順';
  @override
  String get tallySortAlphabetical => '名前順';
  @override
  String get tallySortFirstSeen => 'リストの順';
  @override
  String get tallyInsert => '挿入';
  @override
  String get tallyUpdate => '更新';
  @override
  String get tallyNothingToCount => 'ここには集計するものがありません';
  @override
  String get headingDialogTitle => '見出しレベル';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'エディタツールバー';
  @override
  String get toolbarSettingsHint => 'ドラッグして並べ替え、目アイコンでボタンを表示 / 非表示にします。';
  @override
  String get toolbarShowButton => '表示';
  @override
  String get toolbarHideButton => '非表示';
  @override
  String get toolbarResetOrder => '既定に戻す';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'プレビューを表示';
  @override
  String get showEditorTooltip => 'エディタを表示';
  @override
  String get noteModeEdit => '編集';
  @override
  String get noteModeRead => '閲覧';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'ノートを検索';
  @override
  String get searchModeWords => '単語';
  @override
  String get searchModeContains => '含む';
  @override
  String get searchEmptyHint =>
      '入力してライブラリを検索します。#タグ、in:フォルダ、status:draft などのフィルターを追加できます。? ボタンで構文を表示します';
  @override
  String get searchTooShortHint => '少なくとも 2 文字入力してください';
  @override
  String get searchBooksTitle => 'PDF や本の中を検索';
  @override
  String get searchBooksSubtitle =>
      'ライブラリの PDF と EPUB '
      'の本文をバックグラウンドで読み取り、検索で見つけられるようにします。数分から数時間かかり、単語はこの端末上のファイルにのみ保存されます。';
  @override
  String searchBooksProgress(int done, int total) => '読み取り済みの本: $done / $total';
  @override
  String searchBooksUnreadable(int count) => '読み取れなかったもの: $count';
  @override
  String get searchBooksNone => 'ライブラリに PDF や EPUB がありません';
  @override
  String get searchNoMatches => '一致はありません';
  @override
  String get searchLoadMore => 'もっと表示';
  @override
  String get searchFiltersTooltip => 'フィルター';
  @override
  String get searchFilterTag => 'タグ';
  @override
  String get searchFilterFolder => 'フォルダ';
  @override
  String get searchFilterModifiedSince => '変更日が以降';
  @override
  String get searchFilterModifiedBefore => '変更日が以前';
  @override
  String get searchFilterCreatedSince => '作成日が以降';
  @override
  String get searchFilterCreatedBefore => '作成日が以前';
  @override
  String get searchFilterHasLinks => 'リンクあり';
  @override
  String get searchFilterHasTasks => '未完了のタスクあり';
  @override
  String get searchFilterType => 'ノートの種類';
  @override
  String get searchFilterLinksTo => 'リンク先';
  @override
  String get searchOrderRelevance => '関連度';
  @override
  String get searchHelpTitle => '検索構文';
  @override
  String get searchHelpWords => '両方の語。最後の語は語頭としても一致';
  @override
  String get searchHelpPhrase => '完全一致のフレーズ';
  @override
  String get searchHelpNot => 'その語を含まない';
  @override
  String get searchHelpOr => 'どちらか（ORは大文字）';
  @override
  String get searchHelpTag => 'そのタグがある';
  @override
  String get searchHelpField => 'フロントマターのフィールド（status = draft も可）';
  @override
  String get searchHelpFolder => 'フォルダ内';
  @override
  String get searchHelpDates => '変更日または作成日：年・月・日。> < >= <= が使えます';
  @override
  String get searchHelpCompare => 'プロパティの数や日付で絞ったノート。18..30 も使えます';
  @override
  String get searchHelpSort => 'プロパティの順。マイナスを付けると大きい順';
  @override
  String get searchHelpLinks => '他のノートへのリンクがある';
  @override
  String get searchHelpType => 'その種類のノート';
  @override
  String get searchHelpLinksTo => 'そのノートへリンクしているノート';
  @override
  String get searchHelpNotes =>
      'OR は語と語、またはフィルターとフィルターをつなぎます。語とフィルターの間では、ただの語 OR です。';
  @override
  String get searchInFolderAction => 'このフォルダ内を検索';
  @override
  String get searchRecentTitle => '最近の検索';
  @override
  String get searchSavedTitle => '保存した検索';
  @override
  String get searchRemoveRecent => '最近の検索から削除';
  @override
  String get searchSaveQuery => 'この検索を保存';
  @override
  String get searchUnsaveQuery => '保存した検索から削除';
  @override
  String get searchSavedMoveToTop => '先頭に移動';
  @override
  String get searchStop => '停止';
  @override
  String searchScanning(int scanned, int total) =>
      '検索中… $scanned / $total 件のノート';
  @override
  String searchShowingFirst(int shown, int total) => '先頭の$shown件を表示（全$total件）';
  @override
  String searchTasksAndEvents(int count) => 'タスクと予定 · $count';
  @override
  String searchInBooks(int count) => '本の中 · $count';
  @override
  String searchBookPage(String page) => '$page ページ';
  @override
  String searchNotes(int count) => 'ノート · $count';
  @override
  String searchMatches(int count) => '$count 件の一致';
  @override
  String searchMatchesAtLeast(int count) => '$count 件以上の一致';
  @override
  String get searchMatchesFurther => 'この先にも一致あり';
  @override
  String get searchLookingInIndex => 'インデックスの語を検索中…';
  @override
  String get searchInsideWords => '完全一致する語がないため、語の内部での一致を表示しています';
  @override
  String get searchNoWholeWords => '完全一致する語がありません';
  @override
  String get searchInsideWordsScan => '語の内部を検索（すべてのノートを読み込みます）';
  @override
  String searchDidYouMean(String text) => '$text のことですか？';
  @override
  String searchGoal(String scope) => '$scopeの目標';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => '置換…';
  @override
  String get replaceInNoteAction => 'このノートで置換…';
  @override
  String get replaceInThisNote => 'このノートで置換';
  @override
  String get replaceWithLabel => '置換先のテキスト';
  @override
  String get replaceCaseSensitive => '大文字 / 小文字を区別';
  @override
  String get replaceWholeWordsHint => '完全一致の語のみ置換されます';
  @override
  String get replaceConfirm => '置換';
  @override
  String get replaceCancel => '閉じる';
  @override
  String get replaceUnavailable => '現在置換は利用できません';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint => 'テキストのすべての出現を置換します（単語の途中も含む）';
  @override
  String get replaceRegexHint => r'式は 1 行ずつ読まれます。$1 でグループを挿入します';
  @override
  String replaceRegexInvalid(String message) => '正しい式ではありません: $message';

  @override
  String get replaceRegexEmpty =>
      '式が空の文字列にもマッチし得るため、あらゆる場所を置換してしまいます。何らかの文字列にマッチする式にしてください';
  @override
  String replaceScopeCapped(int count) =>
      '見つかった最初の $count 件のノートで: プレビューはここで止まりますが、置換はすべてのノートに及びます';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'ノート内で検索';
  @override
  String get editorFindHint => '検索';
  @override
  String get editorReplaceHint => '置換';
  @override
  String get editorFindCaseTooltip => '大文字 / 小文字を区別';
  @override
  String get editorFindWholeWordTooltip => '単語単位';
  @override
  String get editorFindRegexTooltip => '正規表現';
  @override
  String get editorFindInSelectionTooltip => '選択範囲内';
  @override
  String get editorFindPreserveCaseTooltip => '大文字 / 小文字を保持';
  @override
  String get editorFindInvalidPattern => '無効なパターン';
  @override
  String get editorFindPreviousTooltip => '前の一致';
  @override
  String get editorFindNextTooltip => '次の一致';
  @override
  String get editorFindCloseTooltip => '検索を閉じる';
  @override
  String get readerFindListTooltip => 'すべての一致';
  @override
  String get readerContentsFilter => 'タイトルを絞り込む';
  @override
  String get editorFindReplaceModeTooltip => '置換モード';
  @override
  String get editorReplaceOneTooltip => 'この一致を置換';
  @override
  String get editorReplaceAllTooltip => 'すべて置換';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'タグ';
  @override
  String get tagsTitle => 'タグ';
  @override
  String get tagsEmpty => 'まだタグがありません — #tag またはフロントマターのタグを追加してください';
  @override
  String get tagsBackTooltip => '検索に戻る';
  @override
  String get tagsNotesEmpty => 'このタグのノートはありません';
  @override
  String tagsNotesCapped(int limit) => '最初の $limit 件のみ表示 — タグを検索して絞り込みしてください';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'タグ名を変更';
  @override
  String get tagRenameField => '新しい名前';
  @override
  String tagRenameCount(int notes) => '$notes 件のノートが書き換えられます';
  @override
  String tagRenameMerge(String tag) => '#$tag は既にあります。2 つのタグが統合されます';
  @override
  String get tagRenameMergeAction => '統合';
  @override
  String get tagRenameInvalid => 'タグは文字、数字、_、- で構成し、階層は / で区切ります';
  @override
  String tagRenameDone(String tag, int notes) => '$notes 件のノートで #$tag に変更しました';
  @override
  String tagRenameFailed(int failed) => '（$failed 件は書き込めませんでした）';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      '見出し「$from」は「$to」になりました。$notes 件のノートのリンクを更新しますか？';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings 件の見出しが変更されました。$notes 件のノートのリンクを更新しますか？';
  @override
  String get headingLinksUpdate => 'リンクを更新';
  @override
  String headingLinksDone(int notes) => '$notes 件のノートのリンクを更新しました';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'リンクのない言及';
  @override
  String get unlinkedMentionsEmpty => 'リンクなしでこのノートの名前を書いている他のノートはありません';
  @override
  String get unlinkedMentionsLink => 'リンクする';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'リンク先が見つかりません';
  @override
  String get headingNotFoundTitle => '見出しが見つかりません';
  @override
  String get blockNotFoundTitle => 'ブロックが見つかりません';
  @override
  String get ambiguousLinkTitle => '複数のノートが一致します';
  @override
  String get linksToNoteTitle => 'このノートへのリンク';
  @override
  String get linksToNoteEmpty => 'このノートにリンクしているノートはまだありません';
  @override
  String get linksToNoteEmbed => '埋め込み';
  @override
  String get linksToNoteFurther => '下の方で言及';
  @override
  String linksUpdating(int done, int total) => 'リンクを更新中: $done / $total';
  @override
  String get openLinkFailed => 'リンクを開けませんでした';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'ノートが存在しません';
  @override
  String missingNoteDialogBody(String path) => '"$path" を作成しますか？';

  // Task lists (T-TD-04).
  @override
  String get todoDone => '完了済み';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'すべての日付';
  @override
  String get todoFilter => '絞り込み';
  @override
  String get todoNoTokens => 'このリストにトークンはありません';
  @override
  String get todoEmptyOpen => 'まだ未完了タスクがありません';
  @override
  String get todoEmptyFiltered => '該当するタスクがありません';
  @override
  String get todoTitle => 'タスク';
  @override
  String get todoAddTooltip => 'タスクを追加';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt フォーマット';
  @override
  String get todoHelpTooltip => 'フォーマット解説';
  @override
  String get todoHelpIntro =>
      'タスクはプレーンテキストの 1 つのファイルで、1 行 1 タスクです。'
      'Niman は文法を書き込みますが、何も隠しません: どのエディタでも'
      '編集でき、Niman はそれを再読み込みします。';
  @override
  String get todoHelpFilesTitle => '2 つのファイル';
  @override
  String get todoHelpFilesBody =>
      '未完了タスクはライブラリ直下の todo.txt にあります。完了すると行は '
      'done.txt に移動し、todo.txt を短く保ちます。完了済みの行が todo.txt '
      'に戻ると、次の読み取り時に Niman がアーカイブします。';
  @override
  String get todoHelpLineTitle => '1 行の構成';
  @override
  String get todoHelpLineBody => '説明より前の中身はすべて任意で、この順序で並べます:';
  @override
  String get todoHelpDoneBody => 'タスクを完了とマークします。チェックボックスにチェックすると Niman が書きます。';
  @override
  String get todoHelpPriority => '(A) から (Z) まで';
  @override
  String get todoHelpPriorityBody => '優先度。A が最高。リストにバッジとして表示されます。';
  @override
  String get todoHelpDatesBody =>
      '完了日、それから作成日。日付が 1 つの場合は作成日を指し、行が x '
      'で始まる場合を除きます。';
  @override
  String get todoHelpTokensTitle => 'プロジェクト、コンテキスト、タグ';
  @override
  String get todoHelpTokensBody =>
      '説明のどこでも、これらのプレフィックス付きの単語は絞り込み可能なチップになります。'
      '何も予約されていません: 書いた瞬間にトークンとして存在します。';
  @override
  String get todoHelpProjectBody => 'タスクが属するもの。例: +キッチン や +論文。';
  @override
  String get todoHelpContextBody => 'どこで / どのようにやるか。例: @自宅 や @電話。';
  @override
  String get todoHelpHashtagBody => '上記 2 つで足りないものを扱う自由なラベル。';
  @override
  String get todoHelpTagsTitle => '日付とリマインダー';
  @override
  String get todoHelpTagsBody =>
      'これらは key:value のタグです。Niman はタスクのダイアログから書き込み、'
      '行のどこに書いてあっても読み込みます。';
  @override
  String get todoHelpDueBody => '期限日。色のバッジと日付の絞り込みを司ります。';
  @override
  String get todoHelpRemBody => '通知を送る時刻（ローカル時間）。画面をロックしてアプリを閉じていても発火します。';
  @override
  String get todoHelpRemDesktop =>
      'デスクトップでは、時刻に達した時点で Niman が起動していないといけない: '
      'リマインダーはアプリが開いている間のみ表示され、閉じているときは発火しません。';
  @override
  String get todoHelpOtherBody =>
      '他の todo.txt アプリのタグが行き来に耐えるよう、書いたままに保存されます。'
      'Niman はこれらに対応しません。rec: を含む: 繰り返しタスクはまだ繰り返しになりません。';
  @override
  String get todoHelpEditTitle => 'Niman の外で編集する';
  @override
  String get todoHelpEditBody =>
      '触っていないタスクは、変なスペースも含めバイト単位でそのまま書き戻されます。'
      '1 行を編集すると、Niman は正規形にしてその行だけを書き直し、'
      'ファイルの残りはそのままにします。';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'タスクを追加';
  @override
  String get todoEditTitle => 'タスクを編集';
  @override
  String get todoDescriptionHint => '説明';
  @override
  String get todoCancel => 'キャンセル';
  @override
  String get todoSave => '保存';
  @override
  String get todoEditAction => '編集';
  @override
  String get todoDeleteAction => '削除';
  @override
  String get todoSetDue => '期限を設定';
  @override
  String get todoDueTomorrow => '明日';
  @override
  String get todoDueNextWeek => '1週間後';
  @override
  String get todoPickDate => '日付を選択…';
  @override
  String get todoQuickAddHint => 'タスクを追加 — +プロジェクト @コンテキスト due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => '期限超過';
  @override
  String get todoDueToday => '今日';
  @override
  String get todoDueNext7 => '今後 7 日間';
  @override
  String get todoDueNoDate => '日付なし';
  @override
  String get todoSectionLater => '後で';
  @override
  String todoSectionPriority(String letter) => '優先度 $letter';
  @override
  String get todoSectionNoPriority => '優先度なし';
  @override
  String get todoClearFilters => 'クリア';
  @override
  String todoFilteredCount(int shown, int total) => '$total件中$shown件';
  @override
  String todoFilterActive(int count) => '絞り込み · $count';
  @override
  String todoDoneOn(String date) => '完了 $date';
  @override
  String get todoRowDue => '期限';
  @override
  String get todoRowDueToday => '今日の期限';
  @override
  String get todoSortTooltip => '並び替え';
  @override
  String get todoSortDue => '期限日';
  @override
  String get todoSortPriority => '優先度';
  @override
  String get todoSortCreation => '作成日';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'なし';
  @override
  String get todoMorePriorities => 'もっと…';
  @override
  String get todoPriorityTitle => '優先度';
  @override
  String get todoNoDueDate => '期限日なし';
  @override
  String get todoNoReminder => 'リマインダーなし';
  @override
  String get todoAddProject => '+ プロジェクト';
  @override
  String get todoAddContext => '@ コンテキスト';
  @override
  String get todoAddHashtag => '# タグ';
  @override
  String get todoColumnProjects => 'プロジェクト';
  @override
  String get todoColumnContexts => 'コンテキスト';
  @override
  String get todoColumnTags => 'タグ';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'タスクのリマインダー';
  @override
  String get todoReminderChannelDescription => 'リマインダー時刻付きのタスクへのスケジュール通知。';
  @override
  String get todoReminderBody => 'タスクのリマインダー';
  @override
  String get todoReminderFallbackTitle => 'タスクのリマインダー';
  @override
  String get todoReminderBlocked => '通知がオフなので、リマインダーは表示されません。';
  @override
  String get todoReminderBattery =>
      'Niman のバッテリー最適化が有効です。システムがアプリをスリープさせ、'
      '保留中のリマインダーを失わせる可能性があります。';
  @override
  String get todoReminderInexact =>
      'このデバイスは精密なアラームを許さないので、画面ロック中にもリマインダーは数分遅れて届くことがあります。';
  @override
  String get reminderShowTokensTitle => 'リマインダー通知にタグを含める';
  @override
  String get reminderShowTokensSubtitle =>
      '通知に +プロジェクト、@コンテキスト、#タグ を残します。オフのときはタスクの本文だけです。';
  @override
  String get todoReminderFixAction => '設定を開く';
  @override
  String get todoReminderDismissAction => '破棄';
  @override
  String get todoReminderDue => '期限';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'キャンセル';
  @override
  String get actionDownload => 'ダウンロード';
  @override
  String get actionCreate => '作成';
  @override
  String get actionNew => '新規';
  @override
  String get actionSave => '保存';
  @override
  String get actionClear => 'クリア';
  @override
  String get actionChoose => '選択';
  @override
  String get actionDelete => '削除';
  @override
  String get actionRename => '名前変更';
  @override
  String get renameNameInvalid => 'ファイルシステムで使えない文字が名前に含まれています。';
  @override
  String renameNameTaken(String name) => 'このフォルダーにはすでに「$name」があります。';
  @override
  String get actionMove => '移動';
  @override
  String get actionDuplicate => '複製';
  @override
  String get saveAndClose => '保存して閉じる';
  @override
  String get closeUnsavedTitle => '未保存の変更があります';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '「${names.first}」にはまだ保存されていない変更があります。'
          '閉じる前に保存しますか?';
    }
    return '$names.length 件のノートにまだ保存されていない変更があります。'
        '閉じる前に保存しますか?';
  }

  @override
  String get closeSaveFailed => '保存できません; ノートは開いたままにします。';
  @override
  String get actionRestore => '復元';
  @override
  String get actionEmpty => '全削除';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'サイドバーを非表示';
  @override
  String get showSidebarTooltip => 'サイドバーを表示';
  @override
  String get windowMinimizeTooltip => '最小化';
  @override
  String get windowMaximizeTooltip => '最大化';
  @override
  String get windowRestoreTooltip => '元に戻す';
  @override
  String get windowCloseTooltip => '閉じる';
  @override
  String get tabFiles => 'ノート';
  @override
  String get tabSearch => '検索';
  @override
  String get tabSettings => '設定';
  @override
  String get quickNoteTitle => 'クイックノート';
  @override
  String get treeEmpty => 'まだノートがありません';
  @override
  String get railHidePlace => 'バーから非表示にする';
  @override
  String get emptyLibraryTitle => 'ここにはまだ何もありません';
  @override
  String get emptyLibraryBody => 'ノートはすべて、選んだフォルダー内の Markdown ファイルです。';
  @override
  String get emptyLibraryWrite => '最初のノートを書く';
  @override
  String get emptyLibraryWriteHint => '名前を付けて書き始める';
  @override
  String get emptyLibraryImportFolderHint => 'Obsidian の保管庫も読み込めます';
  @override
  String get emptyLibraryImportNotion => 'Notion から読み込む';
  @override
  String get emptyLibraryImportNotionHint => 'エクスポートしたファイルから';
  @override
  String get selectANote => 'ノートを選択してください';
  @override
  String get showListTooltip => 'リストを表示';
  @override
  String get editRawTooltip => 'ソースを編集';

  @override
  String get sortLastModified => '最終更新';

  @override
  String get sortDateCreated => '作成日';

  @override
  String get sortSize => 'サイズ';

  @override
  String get sortAscending => '昇順';

  @override
  String get sortDescending => '降順';
  @override
  String get viewList => 'リスト';
  @override
  String get viewGrid => 'グリッド';
  @override
  String get viewGroup => '表示';
  @override
  String get folderUpTooltip => '上へ (Alt+上)';
  @override
  String get breadcrumbMoreTooltip => 'その他のフォルダ';
  @override
  String get libraryCrumb => 'ライブラリ';
  @override
  String folderEmpty(String name) => '$name にはまだ何もありません';
  @override
  String get folderEmptyHint => 'ここでノートやフォルダを作るには + をタップ。';
  @override
  String get newNoteTitle => '新しいノート';
  @override
  String get newItemTooltip => '新規';
  @override
  String get closeMenuTooltip => '閉じる';
  @override
  String get shellActionFailed => '操作を完了できませんでした';
  @override
  String get newFolderTitle => '新しいフォルダ';
  @override
  String get newNoteSameFolder => '同じフォルダーに新規ノート';
  @override
  String get newFromTemplateSameFolder => '同じフォルダーにテンプレートから作成';
  @override
  String trashOriginalPath(String path) => '元の場所: $path';
  @override
  String get trashOriginalRoot => 'ライブラリのルートにあった';
  @override
  String trashItemCount(int count) => count == 1 ? '1\u4ef6' : '$count\u4ef6';
  @override
  String get newNoteHere => 'ここに新しいノート';
  @override
  String get newAudioNoteHere => 'ここに新しい音声ノート';
  @override
  String get newSlidesHere => 'ここに新しいスライド';
  @override
  String get newFlashcardsHere => 'ここに新しいフラッシュカード';
  @override
  String get newFolderHere => 'ここに新しいフォルダ';
  @override
  String get newListNoteTitle => '新しいリストノート';
  @override
  String get newListNoteDefault => 'マイリスト';
  @override
  String get setAsQuickNote => 'クイックノートに設定';
  @override
  String get currentQuickNote => '現在のクイックノート';
  @override
  String pinnedSectionCount(int count) => 'ピン留め · $count';
  @override
  String get templateFolderTitle => 'テンプレートフォルダ';
  @override
  String get newFromTemplateTitle => 'テンプレートから新規作成';
  @override
  String get newFromTemplateHere => 'ここにテンプレートから新規作成';
  @override
  String get templateOpenFailed => 'テンプレートを開けませんでした';
  @override
  String get templateFormTitle => 'テンプレートを埋める';
  @override
  String get templateFormBacklink => 'バックリンク元';
  @override
  String get templateFormNoNote => 'ノートなし';
  @override
  String get templateFormPickNote => 'ノートを選ぶ';
  @override
  String get templateHelpTitle => 'テンプレートのプレースホルダー';
  @override
  String get templateHelpSubtitle => '日付、タイトル、その他の入力値';
  @override
  String get quickNoteSubtitle => 'クイックノートタブが開くノート';
  @override
  String get listFolderSubtitle => '新しいタスクリスト';
  @override
  String get templateFolderSubtitle => 'テンプレートから新規の供給元';
  @override
  String get attachmentsFolderSubtitle => 'ノートに挿入された画像と音声';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpIntro =>
      'テンプレートは穴だらけの普通のノートです。テンプレートからノートを作ると'
      'そのテキストをコピーして穴を埋めます。';
  @override
  String get templateHelpUnknown =>
      'Niman が知らないプレースホルダーは書いたままにされます。'
      'タイプミスをノート内で顕在化させ、1 行を静かに飲み込まないようにするためです。';
  @override
  String get templateHelpValuesTitle => '値';
  @override
  String get templateHelpTitleBody => 'ノートを作成するときの名前。';
  @override
  String get templateHelpDateBody =>
      '今日、そして現在の時刻。どちらもフォーマットを受け入れます: '
      '{{date:YYYY-MM-DD}}。';
  @override
  String get templateHelpNowBody => '日付と時刻を合わせます。';
  @override
  String get templateHelpUuidBody => '毎回違う新しい識別子。';
  @override
  String get templateHelpCounterBody =>
      '名前ごとに増え、再起動を跨っても保持される数字: 最初のノートは 1、'
      '次は 2 を書きます。同じノート内の同名は同じ数を書きます; '
      '|pad:3 と組み合わせられます。';
  @override
  String get templateHelpCursorBody =>
      'ノートを作成するときにここにカーソルを置きます; マーカー自体は書きません。'
      '最初のマーカーが優先され、フィルターはありません、新規ノートのみです — '
      'オートフォーカスがオフでもキーボードが開きます。';
  @override
  String get templateHelpDatesTitle => '日付の書き方';
  @override
  String get templateHelpDatesBody =>
      'これらはフォーマット内の日付の一部を表します。それ以外はすべてリテラルです、'
      '単一引用符でくくったテキストも同様です。月や曜日の名前はアプリの言語に従います。';
  @override
  String get templateHelpYear => '年: 2026, 26';
  @override
  String get templateHelpMonth => '月: 03, 3, 3月, 03月';
  @override
  String get templateHelpDay => '日: 09, 9, 水曜日, 水';
  @override
  String get templateHelpTime => '時, 分, 秒';
  @override
  String get templateHelpWeek => 'ISO 週と四半期: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'フィルター';
  @override
  String get templateHelpFiltersBody => '値の後ろにフィルターを付けられます。左から右へ適用されます。';
  @override
  String get templateHelpCaseBody =>
      '大文字、小文字、各語の頭文字を大文字に — '
      '自分で大文字にした語はそのままにします。';
  @override
  String get templateHelpSlugBody => 'テキストのリンク用形式。ウィキリンクを作るのに使います。';
  @override
  String get templateHelpPadBody => '両端のスペースを削除; 幅までゼロ埋め; 値が空ならフォールバックを使います。';
  @override
  String get templateHelpShiftBody => '日付を日・週・月・年でずらす — 来週の授業、先月のアーカイブ。';
  @override
  String get templateHelpSnapBody => '日付をその週・月・年の始まりまたは終わりに合わせます。';
  @override
  String get templateHelpAskTitle => 'あなたに何かを尋ねる';
  @override
  String get templateHelpAskBody =>
      'ノートを作る前にフォームが表示され、質問ごとに 1 つの入力枠です — '
      'テンプレートが必要ならバックリンクの項目もあります。'
      '同じラベルを 2 回書くのは質問が 1 つで、その答えはすべての出現箇所 — '
      'フォルダ名やファイル名も含む — に埋められます。';
  @override
  String get templateHelpAskFieldBody => '入力するための枠です; 二重コロンの後ろのテキストが開始値です。';
  @override
  String get templateHelpChoiceBody => 'カンマ区切りのリストから選ぶ。';
  @override
  String get templateHelpWhereTitle => 'ノートの行き先';
  @override
  String get templateHelpWhereBody =>
      'これらはテキストではありません: 指示です、テンプレートのフロントマターの '
      'niman: ブロックの中に置きます。ブロックは実行された後に削除され、'
      'ノートに現れません。その値にはプレースホルダーを含められます。';
  @override
  String get templateHelpFolderBody =>
      'ノートを作成するフォルダ; 存在しなければ作成されます。'
      'ない場合はノートが現在の場所に置かれます。';
  @override
  String get templateHelpFilenameBody =>
      'ノートの名前です; それを宣言したテンプレートには名前を聞かれなくなります。';
  @override
  String get templateHelpAppendBody =>
      'ノートがすでに存在する場合は 2 番目に作成せず追加します。'
      '1 ヶ月の会議を 1 ファイルにするのはこれです。';
  @override
  String get templateHelpOpenBody =>
      'ノートがすでに存在するとき、何をするか: エディタ（既定）、プレビュー、'
      'または何もしない — ノートは保存され、あなたは現在の場所にとどまります。';
  @override
  String get templateHelpAroundTitle => 'どこから来ているか';
  @override
  String get templateHelpParentBody =>
      'フォームで選ぶノート; 画面に映っているものを提案します; '
      '[[{{parent}}]] と書くとバックリンクになります。';
  @override
  String get templateHelpFolderValueBody => 'ノートの行き先になったフォルダ。';
  @override
  String get templateHelpProjectBody => 'ノートを作るプロジェクトのフォルダー。プロジェクトの外では空です。';
  @override
  String get templateHelpClipboardBody =>
      'クリップボードの中身と、ノートが別のノートから始まったときのエディタの選択範囲。';
  @override
  String get templateHelpIncludeTitle => '部分を再利用する';
  @override
  String get templateHelpIncludeBody =>
      '別のテンプレートを貼り付け、10 個のテンプレートが 1 つのチェックリストを共有できるようにします。'
      'まずテンプレートフォルダで検索し、.md を省略できます。'
      'そのテンプレート自身の質問は同じフォームに合流します。';
  @override
  String get templateHelpExampleTitle => 'すべてを合わせて';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ テンプレート「$path」がありません';
  @override
  String includeCycle(String path) => '⚠ 「$path」は自分自身を含んでいます';
  @override
  String includeTooDeep(String path) => '⚠ 「$path」のネストが深すぎます';
  @override
  String get frontmatterTitle => 'プロパティ';
  @override
  String get frontmatterPanelTitle => 'プロパティパネル';
  @override
  String get frontmatterPanelSubtitle => 'ノートのプロパティを上に表示します。開くまで閉じています。';

  @override
  String get frontmatterPanelInSourceTitle => 'ソースモードのプロパティパネル';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'frontmatter ブロックがすでに見えているソーステキストの上にも表示します。';

  @override
  String get convertHtmlOnPasteTitle => '貼り付け時に HTML を変換';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Web ページからコピーしたテキストを Markdown として貼り付けます。このとき「Markdown '
      'として貼り付け」コマンドはプレーンテキストを貼り付けます。';
  @override
  String get smartTypographyTitle => 'スマートタイポグラフィ';
  @override
  String get smartTypographySubtitle =>
      '入力中に、直線の引用符がノートの言語に合った引用符に、-- がエヌダッシュに、--- がエムダッシュに、... '
      'が三点リーダーに変わります。コード・数式・プロパティの中では変わりません。';
  @override
  String get frontmatterShowRaw => '生の YAML';
  @override
  String get frontmatterShowFields => 'フィールド';
  @override
  String get frontmatterAddField => 'プロパティを追加';
  @override
  String get frontmatterNewField => '新しいプロパティ';
  @override
  String get frontmatterEditField => 'プロパティを編集';
  @override
  String get frontmatterKeyLabel => 'キー';
  @override
  String get frontmatterValueLabel => '値';
  @override
  String get frontmatterTypeLabel => '型';
  @override
  String get frontmatterListHint => '項目はカンマで区切ります';
  @override
  String get frontmatterRemoveField => 'プロパティを削除';
  @override
  String get frontmatterNoFields => 'プロパティはありません';
  @override
  String get frontmatterKeyUnavailable => 'このプロパティはすでに存在し、ここでは編集できません。';
  @override
  String get frontmatterTypeText => 'テキスト';
  @override
  String get frontmatterTypeNumber => '数値';
  @override
  String get frontmatterTypeDate => '日付';
  @override
  String get frontmatterTypeBoolean => '真偽値';
  @override
  String get frontmatterTypeList => 'リスト';
  @override
  String frontmatterInvalid(String reason) => 'フロントマターを読み込めませんでした: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      '「$template」のフロントマターを読み込めなかったため、'
      'そのフォルダやファイル名は何も効果がありません: $reason';
  @override
  String get templatePickerTitle => 'テンプレートを選ぶ';
  @override
  String templatePickerEmpty(String folder) =>
      'まだテンプレートはありません。$folder/ にノートを入れるとテンプレートになります。';

  // Tree actions.
  @override
  String get actionPin => 'ピン留め';
  @override
  String get actionUnpin => 'ピン留めを解除';
  @override
  String get pinToWidget => 'ホームウィジェットにピン留め';
  @override
  String get pinnedForWidget => 'ピン留めしました: ノートウィジェットをホーム画面に配置してください';
  @override
  String get pinWidgetUnavailable => 'ホーム画面のウィジェットはAndroidで利用できます';

  @override
  String get widgetOffTodo => 'このライブラリではタスクがオフです';
  @override
  String get widgetOffStudy => 'このライブラリでは学習がオフです';
  @override
  String get widgetOffWidgets => 'このライブラリではホーム画面のウィジェットがオフです';
  @override
  String get widgetOpenFeatures => '機能を開く';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'ファイルマネージャーで表示';
  @override
  String get openInDefaultApp => '既定のアプリで開く';
  @override
  String get newTab => '新しいタブ';
  @override
  String get launcherRecent => '最近のノート';
  @override
  String get openNotesTooltip => '開いているノート';
  @override
  String get closeTabTooltip => '閉じる';
  @override
  String get openInNewTab => '新しいタブで開く';
  @override
  String get splitRight => '右に分割';
  @override
  String get splitDown => '下に分割';
  @override
  String get moveToOtherPane => 'もう一方のペインへ移動';
  @override
  String get openBeside => '横に開く';
  @override
  String get actionOpen => '開く';
  @override
  String get revealInTree => 'ツリーで表示';
  @override
  String get closeAllNotes => 'すべて閉じる';
  @override
  String get tabCloseOthers => '他を閉じる';
  @override
  String get tabCloseToRight => '右側を閉じる';
  @override
  String get copyPathAction => 'パスをコピー';
  @override
  String get copyAsWikilinkAction => 'ウィキリンクとしてコピー';
  @override
  String get sidePanelTooltip => 'サイドパネルの表示・非表示';
  @override
  String get historyAllVersions => 'すべてのバージョン';
  @override
  String get commandPaletteTitle => 'コマンドパレット';
  @override
  String get goToNoteTitle => 'ノートへ移動';
  @override
  String get paletteGroupNote => 'ノート';
  @override
  String get paletteGroupEditor => 'エディタ';
  @override
  String get paletteGroupView => '表示';
  @override
  String get paletteGroupLibrary => 'ライブラリ';
  @override
  String get paletteGroupGoTo => '移動';
  @override
  String get appMenuTooltip => 'メニュー';
  @override
  String get appMenuHelp => 'ヘルプ';
  @override
  String get macMenuWindow => 'ウインドウ';
  @override
  String get paletteGroupJournal => '日記';
  @override
  String get journalToday => '今日のエントリ';
  @override
  String get journalPrevious => '前のエントリ';
  @override
  String get journalNext => '次のエントリ';
  @override
  String get commandNeedJournalEntry => '日記のエントリを開いている必要があります';
  @override
  String journalCreateAsk(String day) => '$day のエントリはまだありません。作成しますか？';
  @override
  String journalTemplateMissing(String path) =>
      '日記テンプレート $path を読み込めませんでした。テンプレートなしでエントリを作成しました。';
  @override
  String get journalIntro =>
      '1 日 1 ノート。その日を初めて開いたときにテンプレートから作成されます。これらの設定はライブラリと一緒に移動します。';
  @override
  String get journalFolderTitle => '日記フォルダー';
  @override
  String get journalFolderSubtitle => 'エントリの保存先';
  @override
  String get journalEntryNameTitle => 'エントリ名';
  @override
  String get journalEntryNameSubtitle =>
      "日付は YYYY、MM または M、DD または D。/ でフォルダー。'引用符' 内の文字はそのまま";
  @override
  String journalEntryNamePreview(String path) => '今日のエントリ: $path';
  @override
  String get journalEntryNameInvalid =>
      'YYYY、月（MM または M）、日（DD または D）が必要で、ファイル名に使えない文字は使えません';
  @override
  String get journalTemplateTitle => 'テンプレート';
  @override
  String get journalTemplateSubtitle => '新しいエントリの始まり';
  @override
  String get journalTemplateNone => 'なし: 日付の見出し';
  @override
  String get journalDayStartTitle => '新しい日の始まり';
  @override
  String get journalDayStartSubtitle => '夜更かし? 04:00 にすると夜は前日のままです';
  @override
  String get journalRecent => '最近';
  @override
  String journalStreak(int days) => '連続日数: $days';
  @override
  String get journalOnThisDay => 'この日';
  @override
  String get journalWeeklyReview => '週間レビュー';
  @override
  String get journalTasksDone => '完了したタスク';
  @override
  String get journalWeekEmpty => '今週は何もありません';
  @override
  String get journalNoEntry => 'この日のエントリはありません';
  @override
  String get journalOpenEntry => '開く';
  @override
  String get journalNewEntry => '新しい日記エントリ';
  @override
  String get journalShowCalendar => 'カレンダーを表示';
  @override
  String get journalFabToday => '今日の日記エントリ';
  @override
  String get journalEvents => 'イベント';
  @override
  String get journalDayEntry => 'その日のエントリ';
  @override
  String get journalDayTasks => 'その日のタスク';
  @override
  String journalWeek(int week) => '第$week週';
  @override
  String journalDueOn(String day) => '$day が期限';
  @override
  String get commandsTitle => 'コマンド';
  @override
  String get commandsIntro =>
      'コマンドパレットには、いまいる場所で実行できるコマンドだけが表示されます。ここにはすべてのコマンドと、それぞれが表示される条件があります。';
  @override
  String get commandsKeysNote =>
      'ここでは何も変更されません。キーはキーボードショートカットで設定されたもので、そこでの変更にすべて従います。';
  @override
  String get commandsOpenShortcuts => 'キーボードショートカットでキーを変更';
  @override
  String get commandsChangeKeyTooltip => 'キーボードショートカットで変更';
  @override
  String get commandsSubtitle => 'コマンドパレットで実行できるものと、その表示条件';
  @override
  String get keyboardShortcutsSubtitle => '各コマンドのキーを変更';
  @override
  String get commandNeedNone => '常に利用可能';
  @override
  String get commandNeedOpenNote => 'ノートを開いている必要があります';
  @override
  String get commandNeedTextNote => 'テキストのノートを開いている必要があります';
  @override
  String get commandNeedProseNote => '散文のノートが必要';
  @override
  String get commandNeedWideWindow => '広いウィンドウのみ';
  @override
  String get commandNeedDesktop => 'デスクトップのみ';
  @override
  String get commandNeedNotInZen => '禅モード以外';
  @override
  String get commandNeedZenRoom => 'デスクトップで、タブにノートを開いているとき';
  @override
  String get commandNeedPreview => 'プレビューが有効で、テキストノートのとき';
  @override
  String get commandNeedTwoEditors => '両方のエディターが有効なとき';
  @override
  String get searchBoxLabel => '検索または実行';
  @override
  String get searchCloseTooltip => '検索を閉じる';
  @override
  String get paletteAll => 'すべて';
  @override
  String get paletteShowAllBeside => '検索結果をすべて横に表示';
  @override
  String get paletteShowAll => '検索結果をすべて表示';
  @override
  String paletteNewNote(String text) => '新しいノート「$text」';
  @override
  String get paletteFilterFooter => 'tab で絞り込み';
  @override
  String get paletteHint => 'ノート、タスク、コマンドを検索';
  @override
  String get paletteNoResults => '一致するものがありません';
  @override
  String get paletteCommands => 'コマンド';
  @override
  String get paletteNotes => 'ノート';
  @override
  String get paletteFooter => '↑↓ で移動 · ↵ で実行 · esc で閉じる';
  @override
  String get paletteFooterTouch => 'タップで実行 · ピンで上に固定';
  @override
  String get palettePinned => 'ピン留め';
  @override
  String get palettePin => 'ピン留め';
  @override
  String get paletteUnpin => '解除';
  @override
  String get palettePinFooter => 'alt+P でピン留め';
  @override
  String get spellCheckScanning => 'ノートを確認中…';
  @override
  String get spellCheckAgain => 'もう一度確認';
  @override
  String spellCheckCapped(int count) =>
      '最初の $count 件を表示しています。いくつか直してから、残りのためにもう一度確認してください';
  @override
  String get dropHint => 'Markdown ファイルをドロップして開くか、フォルダーをドロップして読み込みます';
  @override
  String get dropNothing => 'そのドロップでデスクトップからファイルは渡されませんでした。';
  @override
  String get importFolderAction => '読み込む';
  @override
  String get notionImportTitle => 'Notion エクスポートを読み込む';
  @override
  String get notionImportFailed => 'Notion のエクスポートを読み込めませんでした';
  @override
  String get icsImportTitle => '.ics ファイルからイベントを読み込む';
  @override
  String get icsExportTitle => 'イベントを .ics ファイルに書き出す';
  @override
  String icsImported(int count) => '読み込んだイベント: $count';
  @override
  String icsDuplicates(int count) => 'すでにカレンダーにある: $count';
  @override
  String icsExpanded(int events, int lines) =>
      '日ごとに書き出した繰り返しイベント: $events（$lines 件のイベント）';
  @override
  String icsUnsupported(int count) => '最初の日だけ残した繰り返しイベント: $count';
  @override
  String icsSkipped(int count) => '除外: $count';
  @override
  String get icsImportFailed => 'そのファイルを読み込めませんでした';
  @override
  String icsExported(int count) => '書き出したイベント: $count';
  @override
  String get icsExportAll => 'すべてのイベント';
  @override
  String get icsExportRange => '期間を選ぶ…';
  @override
  String get icsExportQuestion => 'どのイベントを書き出しますか?';
  @override
  String dropRejected(String names) =>
      'ここで開けるのは Markdown ファイル、EPUB の本、フォルダーだけです：$names';
  @override
  String importFolderTitle(String name) => '「$name」を読み込みますか？';
  @override
  String importFolderBody(int count) =>
      'その Markdown ファイル（$count）がライブラリの新しいフォルダーにコピーされます。ドロップしたフォルダーはそのままです。';
  @override
  String importFolderDone(String folder) => '$folder に読み込みました';
  @override
  String importFolderEmpty(String name) => '$name に Markdown ファイルはありません';
  @override
  String get importFolderSettingsTitle => 'フォルダーを読み込む';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'その Markdown ファイル（$notes）はコピーされ、'
      'ウェブページ（$pages）はノートに変換されて、'
      'ライブラリの新しいフォルダーに入ります。元のフォルダーはそのままです。';
  @override
  String get importFolderTooLarge => 'このフォルダーは大きすぎて読み込めません';
  @override
  String get importFolderFailed => 'フォルダーを読み込めませんでした';
  @override
  String get importFolderReading => 'フォルダーを読み込み中…';
  @override
  String importFolderSkipped(String folder, int count) =>
      '$folder に読み込みました（除外したファイル：$count 件）';
  @override
  String get epubConvertCommand => 'EPUB を Markdown に変換…';
  @override
  String get epubConvertSettingsTitle => 'EPUB を Markdown に変換';
  @override
  String get epubConvertReading => '本を読み込んでいます…';
  @override
  String get convertPerChapter => '章ごとに1つのノート';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'ノート：$notes · フォルダー：$folders';
  @override
  String get convertOneNote => '1つのノート';
  @override
  String get convertOneNoteDetail => '本全体を1つのノートに';
  @override
  String get convertInto => '保存先';
  @override
  String get convertTargetNote => 'Markdownノート';
  @override
  String get convertStart => '変換';
  @override
  String convertProgress(int done, int total) => '$total 件中 $done 件を書き込み中';
  @override
  String convertDone(String made, int notes, int pictures) =>
      '$made に変換しました（ノート：$notes、画像：$pictures）';
  @override
  String get epubConvertProtected => 'この本は保護されています（DRM）：本文を変換できません';
  @override
  String epubConvertNotABook(String name) => '「$name」 は読み込める EPUB ではありません';
  @override
  String get epubConvertTooLarge => 'この本は大きすぎて変換できません';
  @override
  String get addBookToLibrary => 'ライブラリに追加';
  @override
  String addBookFailed(String name) => '$name をライブラリに追加できませんでした';
  @override
  String get convertChapterName => '第{n}章';
  @override
  String get convertOpening => '前付け';
  @override
  String get convertContents => '目次';
  @override
  String get epubConvertPickTitle => '変換する EPUB を選択';
  @override
  String get htmlConvertCommand => 'HTML を Markdown に変換…';
  @override
  String get htmlConvertSettingsTitle => 'HTML ファイルを Markdown に変換';
  @override
  String get htmlConvertPickTitle => '変換する HTML ファイルを選択';
  @override
  String get htmlConvertReading => 'ページを読み込み中…';
  @override
  String htmlConvertMany(int count) => 'HTML ファイル：$count 件';
  @override
  String htmlConvertUnreadable(String name) => '「$name」 を読み込めませんでした';
  @override
  String get htmlConvertTooLarge => 'このページは大きすぎて変換できません';
  @override
  String get htmlConvertCharset => 'このページの文字エンコーディングには対応していません';
  @override
  String get htmlDropTitle => 'ドロップした HTML をどうしますか？';
  @override
  String get htmlDropConvertDetail => 'ページを画像付きでノートにします';
  @override
  String get htmlDropAttach => '添付';
  @override
  String get htmlDropAttachDetail => '開いているノートにファイルをそのまま添付します';
  @override
  String get htmlDropBoth => '添付して変換';
  @override
  String get htmlDropBothDetail => '開いているノートにファイルを添付し、ページをノートにします';
  @override
  String get htmlDropNeedsNote => '添付するにはライブラリでノートを開いておく必要があります';
  @override
  String get openFileTitle => 'ファイルを開く';
  @override
  String get outsideFileNote => 'ライブラリ外：その場所に保存。索引なし、履歴なし、リンクはたどりません';
  @override
  String get typewriterOn => 'タイプライターモードをオンにする';
  @override
  String get typewriterOff => 'タイプライターモードをオフにする';
  @override
  String get typewriterTitle => 'タイプライターモード';
  @override
  String get formatNoteTitle => 'Markdown を整える';
  @override
  String get formatNoteDone => 'ノートを整えました。';
  @override
  String get exportTitle => 'エクスポート';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'アプリの外';
  @override
  String get exportDestinationOutsideDetail => '選んだ場所に、システムのダイアログで保存します';
  @override
  String get exportDestinationLibrary => 'ライブラリ内';
  @override
  String get exportDestinationLibraryDetail => 'このライブラリのフォルダに書き込みます';
  @override
  String exportDestinationWhat(String format, String name) =>
      '「$name」を$formatとしてエクスポート';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'エクスポート';
  @override
  String get pdfPaperTitle => 'PDF の用紙';
  @override
  String get pdfPaperSubtitle => 'エクスポートした PDF を印刷する用紙（すべてのライブラリに共通）';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => '$place に書き出しました';
  @override
  String exportFailed(Object error) => 'エクスポートに失敗しました: $error';
  @override
  String get exportSelectionName => '選択';
  @override
  String get exportLibraryTitle => 'ライブラリをエクスポート…';
  @override
  String get exportNoteTitle => 'ノートをエクスポート…';
  @override
  String get exportNoteOpenOne => 'ノートを開くとエクスポートできます';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'メタデータのない本';
  @override
  String get exportEpubNoIndex =>
      'このフォルダーのルートに index.md がありません。本の名前はフォルダー名になり、著者・表紙・シリーズは付きません。';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md に frontmatter がありません。本の名前はフォルダー名になり、著者・表紙・シリーズは付きません。';
  @override
  String get exportAnyway => 'それでも書き出す';
  @override
  String get exportPdfPicture => 'PDF はページの画像です。ブラウザーをインストールするとテキストを選択できます。';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF エンジンが失敗しました（$reason）: ノートは画像として描画されました。';

  @override
  String get exportPdfNoEngineTitle => 'PDF を画像として';

  @override
  String get exportPdfNoEngine =>
      'このマシンにはブラウザーが見つかりませんでした。ノートはページの画像として描画されるため、テキストの選択も検索もできず、'
      '長いノートほど時間がかかります。';
  @override
  String get lintFixAll => 'すべて修正';
  @override
  String get lintTooLong => 'このノートは長すぎて、ここではチェックできません。';
  @override
  String get formatNoteAlreadyTidy => 'ノートはすでに整っていました。';
  @override
  String get lintRulesTitle => 'Markdown ルール';
  @override
  String get lintRulesSubtitle =>
      '整える内容: リストの空行、タスクのチェックボックス、マーカー後の空白、コードブロック。';
  @override
  String get lintRulesReset => '既定に戻す';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'すべて（$all）' : '$on / $all';
  @override
  String get lintRuleTightLists => '詰めたリスト';
  @override
  String get lintRuleTaskMarker => 'タスクのチェック';
  @override
  String get lintRuleListSpacing => 'リストの空白';
  @override
  String get lintRuleClosingFence => 'コードブロックの閉じ';
  @override
  String get lintRuleFenceLanguage => 'コードブロックの言語';
  @override
  String get lintRuleJoinWrappedItems => '折り返したリスト項目を1行にまとめる';
  @override
  String get lintRuleJoinParagraphLines => '折り返した段落を1行にまとめる';
  @override
  String get lintRuleSplitParagraphLines => '行ごとに段落を分ける';
  @override
  String get lintRuleHardBreaksAsParagraphs => '強制改行を段落に変える';
  @override
  String get tidyOnCloseTitle => '閉じるときに Markdown を整える';
  @override
  String get tidyOnCloseSubtitle =>
      '編集したノートを閉じると、「Markdown を整える」コマンドと同じように Markdown が整えられます。4 MB '
      'を超えるノートはそのままです。';
  @override
  String get typewriterSubtitle => '書いている行をエディタの中央に保つ';
  @override
  String get zenMode => 'Zen モード';
  @override
  String get zoomIn => '拡大';
  @override
  String get zoomOut => '縮小';
  @override
  String get zoomReset => 'ズームをリセット';
  @override
  String get zenModeEnter => 'Zen モードに入る';
  @override
  String get zenModeLeave => 'Zen モードを終了';
  @override
  String get keySpace => 'Space';
  @override
  String get keyEnter => 'Enter';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Backspace';
  @override
  String get keyDelete => 'Delete';
  @override
  String get keyArrowUp => '上';
  @override
  String get keyArrowDown => '下';
  @override
  String get keyArrowLeft => '左';
  @override
  String get keyArrowRight => '右';
  @override
  String get keyHome => 'Home';
  @override
  String get keyEnd => 'End';
  @override
  String get keyPageUp => 'Page Up';
  @override
  String get keyPageDown => 'Page Down';
  @override
  String get keyInsert => 'Insert';
  @override
  String get shortcutNone => 'ショートカットなし';
  @override
  String get shortcutRestoreDefaults => '既定に戻す';
  @override
  String get shortcutRestoreDefaultsConfirm => 'すべてのショートカットを Niman の既定に戻しますか？';
  @override
  String get shortcutRevert => '既定に戻す';
  @override
  String get shortcutClear => 'ショートカットを削除';
  @override
  String get shortcutCapturePrompt =>
      'キーを押してください。Esc と Tab も記録されます。終了は「キャンセル」で。';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Ctrl、Alt、Meta のいずれかを加えてください。単独のキーは入力用です。';
  @override
  String get shortcutMove => '移動する';
  @override
  String get shortcutUseAnyway => 'それでも使う';
  @override
  String get shortcutUndo => '元に戻す';
  @override
  String get shortcutRedo => 'やり直す';
  @override
  String shortcutCaptureTitle(String command) => '「$command」のキー';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys はすでに「$other」に割り当てられています。ここへ移動しますか？「$other」はショートカットなしになります。';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys はテキスト欄とエディタでは「$what」でもあります。そこでもあなたのコマンドが優先されます。';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys はテキスト欄とエディタでは「$what」でもあります。そこでもこのカーソルキーが優先されます。';
  @override
  String get openFileMissing => 'このノートのファイルがディスクにありません';
  @override
  String get openFileFailed => 'このノートを Niman の外で開けませんでした';
  @override
  String get attachmentUnreadable => 'このファイルを表示できませんでした。';
  @override
  String get attachmentMissing => 'このファイルはディスクにありません。';
  @override
  String get attachmentOpenFailed => 'このファイルを Niman の外で開けませんでした。';
  @override
  String get pictureEditAction => '回転とトリミング';
  @override
  String get pictureRotateLeft => '左に回転';
  @override
  String get pictureRotateRight => '右に回転';
  @override
  String get pictureSaveCopy => 'コピーとして保存';
  @override
  String get pictureReplace => '元の画像を置き換える';
  @override
  String pictureSaved(String name) => '$name として保存しました';
  @override
  String get pictureReplaced => '置き換えました。元の画像はゴミ箱にあります。';
  @override
  String get pictureEditFailed => '画像を保存できませんでした。';
  @override
  String get copyPlaceLink => 'この位置へのリンクをコピー';
  @override
  String get placeLinkCopied => 'リンクをコピーしました';
  @override
  String pdfPageLabel(String name, int page) => '$name、$page ページ';
  @override
  String get annotationsFolderTitle => '注釈フォルダー';
  @override
  String get annotationsFolderSubtitle => 'PDF や本に注釈を付けるノート';
  @override
  String get captureFolderTitle => 'ウェブ取り込みフォルダー';
  @override
  String get captureFolderSubtitle => '新しいノートとして取り込んだウェブページと引用';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'エクスポート先フォルダー';
  @override
  String get exportOpensInSubtitle => 'エクスポートの保存ダイアログを開く場所';
  @override
  String get exportOpensInSystem => 'システムが開く場所';
  @override
  String get exportOpensInLibrary => 'このライブラリのフォルダー';
  @override
  String get annotationNoteSuffix => '注釈';
  @override
  String get annotateAction => '注釈を付ける';
  @override
  String get annotationCommentHint => 'コメント';
  @override
  String get annotationSaved => '注釈を保存しました';
  @override
  String get annotationOpenNote => 'ノートを開く';
  @override
  String get annotationFailed => '注釈を保存できませんでした';

  @override
  String get bookmarks => 'ブックマーク';

  @override
  String get bookmark => 'ブックマーク';

  @override
  String get bookmarkAdd => 'ここにブックマークを付ける';

  @override
  String get bookmarkRemove => 'ブックマークを外す';

  @override
  String get bookmarkRemoved => 'ブックマークを外しました';

  @override
  String get bookmarkFailed => 'ブックマークを保存できませんでした';

  @override
  String get bookmarkNeedsLibrary => 'ブックマークを付けるには、ライブラリに追加してください。';

  // Reading in incognito.
  @override
  String get incognitoRead => 'シークレットモードで読む';

  @override
  String get incognitoStop => 'シークレットモードをオフにする';

  @override
  String get incognitoOn => 'シークレットモード：読書位置は保存されません';

  @override
  String get incognitoTurnOff => 'オフにする';

  @override
  String get incognitoAsk =>
      '保存された位置に戻りますか、それともここから続けますか？続けると、ここが保存された位置になります。';

  @override
  String get incognitoGoBack => '保存された位置に戻る';

  @override
  String get incognitoGoOn => 'ここから続ける';

  @override
  String get bookmarksFilter => 'ブックマークを絞り込む';

  @override
  String get bookmarksEmpty => 'まだブックマークはありません。ブックマークボタンで、読んでいる場所を残せます。';

  @override
  String get bookmarkRename => 'ブックマークの名前を変更';

  @override
  String get movedToTrash => 'ごみ箱に移動しました';
  @override
  String get movedMessage => '移動しました';
  @override
  String treeMarkedCount(int count) => '選択中: $count';
  @override
  String get holidaysTitle => '祝祭日';
  @override
  String get holidaysShownTitle => '祝祭日の飾り';
  @override
  String get holidaysShownSubtitle => '祝祭日にホームへ絵を飾ります。ノートには表示しません';
  @override
  String get holidaysMotionTitle => 'アニメーション';
  @override
  String get holidaysMotionSubtitle => '1日1回、3秒未満';
  @override
  String get holidaysDaysTitle => '日';
  @override
  String get holidaysDaysSubtitle => '最初は使用言語に合わせた日です。1つずつ選べます';
  @override
  String holidaysDaysValue(int on, int all) => '$all件中$on件';
  @override
  String get holidaysForEveryone => 'すべての人';
  @override
  String get holidaysForLanguage => '使用言語';
  @override
  String get holidaysOthers => 'その他';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => '新年',
    Holiday.valentine => 'バレンタインデー',
    Holiday.easter => 'イースター',
    Holiday.bookDay => '世界本の日',
    Holiday.halloween => 'ハロウィン',
    Holiday.christmas => 'クリスマス',
    Holiday.epiphany => '公現祭',
    Holiday.lunarNewYear => '旧正月',
    Holiday.carnival => 'カーニバル',
    Holiday.firstMarch => '3月1日(マルツィショール)',
    Holiday.midsummer => '夏至祭',
    Holiday.diwali => 'ディワリ',
    Holiday.saintNicholas => '聖ニコラウスの日',
  };
  @override
  String get treeBoxesTitle => 'チェックボックスを常に表示';
  @override
  String get treeBoxesSubtitle =>
      'ファイル一覧の各行の右端にチェックボックスを表示し、クリックで選択できます。ノートを開いても選択は残ります。デスクトップのみ。';
  @override
  String get selectRowAction => '選択';
  @override
  String get selectAllInFolderAction => 'フォルダ内のファイルをすべて選択';
  @override
  String get deselectInFolderAction => 'フォルダ内のファイルの選択を解除';
  @override
  String get selectionCloseTooltip => 'すべての選択を解除';
  @override
  String get deletedMessage => '削除しました';
  @override
  String deleteForeverConfirm(String name) => '$name を完全に削除します';

  @override
  String deleteNotesToo(int count) => '関連するノート$count件も削除';

  @override
  String get deleteFileOnly => 'ファイルのみ削除';
  @override
  String get chooseDestination => '移動先を選ぶ';
  @override
  String get libraryRoot => 'ライブラリのルート';
  @override
  String moveTitle(String name) => '$name を移動';
  @override
  String headingLevelLabel(int level) => '見出しレベル $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'まだクイックノートがありません。既存のノートを選ぶか新規作成してください — '
      'クイックノートはここで開きます。';
  @override
  String get quickNoteChooseAction => 'ノートを選ぶ…';
  @override
  String get quickNoteCreateAction => '新しいノートを作成…';
  @override
  String get quickNoteNewTitle => '新しいクイックノート';
  @override
  String get quickNotePickerTitle => 'クイックノートを選ぶ';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => '新しいフォルダ';
  @override
  String get folderPickerEmpty => 'まだフォルダがありません';
  @override
  String get folderPickerFilter => 'フォルダを絞り込む';
  @override
  String get listFolderTitle => 'リストフォルダ';
  @override
  String get attachmentsFolderTitle => '添付ファイルフォルダ';

  // Trash (M1).
  @override
  String get trashEmpty => 'ごみ箱は空です';
  @override
  String get trashFilterHint => '名前で絞り込む';
  @override
  String get trashNoMatches => '一致するものはありません';
  @override
  String get trashEmptyAction => 'ごみ箱を空にする';
  @override
  String get trashEmptyConfirm =>
      'ごみ箱フォルダの中身をすべて完全に削除します。'
      'Niman がそこに置かなかった項目も含みます。';
  @override
  String trashDeleteConfirm(String name) => '$name を完全に削除します（復元できません）';
  @override
  String get trashDeletePermanently => '完全に削除';
  @override
  String get trashActionFailed => 'ノートを復元または削除できませんでした';
  @override
  String get trashEmptyFailed => 'ごみ箱を空にできませんでした';

  // The open/create library screen.
  @override
  String get openLibraryIntro => 'Markdown ノートのフォルダをライブラリとして開く';
  @override
  String get openLibraryExisting => '既存のを開く';
  @override
  String get openLibraryCreate => '新規作成';
  @override
  String get openLibraryCreateTitle => '新しいライブラリを作成';
  @override
  String get openLibraryFolderName => 'フォルダ名';
  @override
  String get openLibraryChooseFolder => 'ライブラリのフォルダを選ぶ';
  @override
  String get openLibraryNoneInDocuments => 'ここにはまだライブラリがありません。作成してください。';
  @override
  String get openLibraryChooseParent => 'ライブラリを作成するフォルダを選ぶ';
  @override
  String get openLibraryUnsupported =>
      'そのフォルダはサポートされていません。デバイス保存内のフォルダを選んでください。';
  @override
  String get indexingTitle => 'インデックス作成中…';
  @override
  String get indexingPartial => 'インデックスを作成中です。結果が不完全な場合があります。';
  @override
  String indexingCount(int done, int total) => '$done / $total 件のノート';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'あなたのライブラリ';
  @override
  String get libraryUnreachable => 'アクセスできません';
  @override
  String get libraryOpenedToday => '今日開いた';
  @override
  String get libraryOpenedYesterday => '昨日開いた';
  @override
  String libraryOpenedDaysAgo(int days) => '$days 日前に開いた';
  @override
  String libraryOpenedOn(DateTime when) =>
      '${when.year} 年 ${when.month} 月 ${when.day} 日に開いた';
  @override
  String get libraryOpenNow => '今開く';
  @override
  String get switchLibraryTitle => 'ライブラリを切り替え';
  @override
  String get libraryForget => '忘れる';
  @override
  String libraryForgetTitle(String name) => '「$name」を忘れませんか?';
  @override
  String get libraryForgetExplained =>
      'このリストから消えます。フォルダ、ノート、ライブラリ設定はそのままに、'
      '再度開くと戻ります。';

  @override
  String get libraryForgetOpenExplained =>
      'このライブラリは現在開いています。先に閉じてからリストから外れます。'
      '中のフォルダー、ノート、ライブラリ設定はそのまま残り、もう一度開けば戻ってきます。';

  // Android storage access.
  @override
  String get storageAccessAction => 'ファイルアクセスを許可';
  @override
  String get storageAccessNeeded =>
      '「すべてのファイルへのアクセス」がないと、Niman はあなたのノートを読み取れません。'
      'ライブラリを開くため許可してください。';
  @override
  String get storageAccessExplained =>
      'Niman はノートを普通のファイルとして読むため、Android にすべてのファイルへのアクセスを許可する必要があります。'
      '何もアップロードされず、選択したライブラリフォルダのみが読み取られます。';
  @override
  String folderAccessDenied(Object error) =>
      'システムがフォルダへのアクセスを許可しませんでした: $error';
  @override
  String folderPickFailed(Object error) => 'フォルダの選択に失敗しました: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'ライブラリのパス';
  @override
  String get reindexTitle => '今すぐ再インデックス';
  @override
  String get reindexDone => '再インデックス完了';
  @override
  String get reindexFailed => 'ライブラリを再読み込みできませんでした';
  @override
  String get closeLibraryTitle => 'ライブラリを閉じる';
  @override
  String get exportLogTitle => 'デバッグログをエクスポート';
  @override
  String get exportLogSubtitle => '記録されたイベントを選択したファイルに保存';
  @override
  String get exportLogEmpty => 'デバッグログバッファは空です';
  @override
  String get quickNoteUnset => '未設定';
  @override
  String exportLogDone(Object target) => 'デバッグログを $target にエクスポートしました';
  @override
  String exportLogFailed(Object error) => 'エクスポートに失敗しました: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) => '語全体として「$term」が見つかりません';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      '「$term」の $occurrences 箇所を $notes 件のノートに置換しました';
  @override
  String replaceSkipped(int skipped) => '（$skipped 件の開いているノートをスキップ）';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      '語全体「$term」の完全一致はありません'
      '${only == null ? '' : ' — $only 内には'}';
  @override
  String get replaceScopeWholeLibrary => 'ライブラリ全体';
  @override
  String replaceScopeNote(String note) => '$note 内';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'ノート 1 件' : 'ノート $count 件';
  @override
  String replaceWriteFailed(int count) =>
      count == 1 ? '（ノート 1 件を書き込めませんでした）' : '（$count 件のノートを書き込めませんでした）';

  // About (issue #80).
  @override
  String get versionTitle => 'バージョン';
  @override
  String get changelogTitle => '変更履歴';
  @override
  String get changelogEmpty => '変更履歴の項目がありません';
  @override
  String get changelogProjectsNotice =>
      'プロジェクトは現在、活発に開発中です。'
      '今後のアップデートで動作が変わることがあります。';

  @override
  String changelogWhatsNew(String version) => 'バージョン $version の新機能';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => '履歴';
  @override
  String get noteMenuTooltip => 'ノートの操作';
  @override
  String get historyCurrentVersion => '現在のバージョン';
  @override
  String get historyCurrentSubtitle => '現在のノートの内容';
  @override
  String get historyToday => '今日';
  @override
  String get historyYesterday => '昨日';
  @override
  String get historyReasonSession => '編集前';
  @override
  String get historyReasonInterval => '編集中';
  @override
  String get historyReasonRestore => '復元前';
  @override
  String get historyReasonSync => '同期前';
  @override
  String get historyReasonReplace => '置換前';
  @override
  String get historyReasonExternal => 'Niman の外で変更';
  @override
  String get historyReasonUnknown => '回復';
  @override
  String get historySyncBase => '同期ベース';
  @override
  String get historyEmpty =>
      'まだバージョンはありません。Niman はノートの編集を始めたときに '
      '1 つ保存し、その後は入力中に数分ごとに最大 1 つ保存します。';
  @override
  String historyKept(int kept, int limit) => '$limit 件中 $kept 件のバージョンを保持';
  @override
  String get historyBaseKept => '同期ベースは上限を超えても保持されます。';
  @override
  String get historyOff => 'このライブラリでは履歴がオフです（設定、ごみ箱と履歴）。';
  @override
  String get historyKeepAction => 'このバージョンを保持…';
  @override
  String get historyKeepTitle => 'このバージョンの名前';
  @override
  String historyKeptDone(String name) => '「$name」として保持しました';
  @override
  String get historyReasonKept => '手動で保持';
  @override
  String get historyKeptRelease => '保持をやめる';
  @override
  String get historyCompareTooltip => '2 つのバージョンを比較';
  @override
  String get historyCompareAction => '比較';
  @override
  String get historyComparePick => '比較する 2 つのバージョンを選んでください';
  @override
  String get historyCompareVersionsSubtitle => '古いバージョンから新しいバージョンへの変更点';
  @override
  String get historyLoadFailed => '履歴を読み込めませんでした';
  @override
  String get historyCompareSubtitle => '現在のバージョンとの比較';
  @override
  String get historyTabChanges => '変更点';
  @override
  String get historyTabVersion => 'バージョン';
  @override
  String get historyNoChanges => '現在のバージョンと同じテキストです。';
  @override
  String get historyRestoreAction => 'このバージョンを復元';
  @override
  String historyRestoreConfirmTitle(String when) => '$when のバージョンを復元しますか？';
  @override
  String get historyRestoreConfirmBody => '現在のテキストは先に履歴へ保存されるため、いつでも元に戻せます。';
  @override
  String get historyRestoreConfirm => '復元';
  @override
  String historyRestored(String when) => '$when のバージョンを復元しました';
  @override
  String get historyRestoreFailed => 'バージョンを復元できませんでした';
  @override
  String get actionUndo => '元に戻す';
  @override
  String diffLineRange(int start, int end) => '$start–$end 行目';
  @override
  String diffLineSingle(int line) => '$line 行目';
  @override
  String diffUnchanged(int count) => '変更のない $count 行';
  @override
  String get historyTakeHunk => 'ここを復元';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? '1 件の変更を復元' : '$count 件の変更を復元';
  @override
  String get historyRestoreSelectedConfirmBody =>
      '選んだ変更はこのバージョンの文章に戻ります。現在のノートはまずバージョンとして保存されるので、元に戻せます。';
  @override
  String get historyNoteChangedReloaded => 'ここにいる間にノートが変更されました — 比較を更新しました。';
  @override
  String get historyVersionsTitle => '保持するバージョン数';
  @override
  String get historyVersionsSubtitle => 'ノートごと';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'なし' : '$count';
  @override
  String get historyIntervalTitle => '新しいバージョンの最短間隔';
  @override
  String get historyIntervalSubtitle => '入力中に適用。ノートの編集を始めたときは必ず 1 つ保存されます';
  @override
  String get historyIntervalOff => 'バージョンは保存されていません';
  @override
  String historyIntervalValue(int minutes) => '$minutes 分';
  @override
  String get settingsSectionTranscription => '文字起こし';
  @override
  String get transcriptionModelTitle => 'モデル';
  @override
  String get transcriptionModelNone => 'なし';
  @override
  String get transcriptionLanguageTitle => '言語';
  @override
  String get transcriptionLanguageSubtitle =>
      '録音で話されている言語です。自動検出より指定したほうが正確です。';
  @override
  String transcriptionLanguageApp(String language) => 'アプリと同じ（$language）';
  @override
  String get transcriptionLanguageDetect => '自動検出';
  @override
  String get transcriptionModelsTitle => '文字起こしモデル';
  @override
  String transcriptionModelsUsed(String size) => '$size 使用中';
  @override
  String get transcriptionModelsInstalled => 'ダウンロード済み';
  @override
  String get transcriptionModelsDownloading => 'ダウンロード中';
  @override
  String get transcriptionModelsAvailable => '利用可能';
  @override
  String get transcriptionModelsFooter =>
      'モデルはこのデバイスのアプリ用ストレージに保存されます。ライブラリにはコピーも同期もされません。';
  @override
  String get transcriptionModelDefault => 'デフォルト';
  @override
  String get transcriptionModelSlow => '低速';
  @override
  String get transcriptionModelHintTiny => '最速、精度は最も低い';
  @override
  String get transcriptionModelHintBase => '速度と精度のバランスが良い';
  @override
  String get transcriptionModelHintSmall => 'より正確、約 3 倍遅い';
  @override
  String get transcriptionModelHintMedium => 'とても正確、スマートフォンでは遅い';
  @override
  String get transcriptionModelHintLarge => '最も正確、大量のメモリが必要';
  @override
  String transcriptionModelDeleteTitle(String model) => '$model モデルを削除しますか？';
  @override
  String transcriptionModelDeleteBody(String size) =>
      '$size が解放されます。モデルは後でもう一度ダウンロードできます。';
  @override
  String get downloadFailed => 'ダウンロードに失敗しました。接続を確認してもう一度お試しください。';
  @override
  String get actionRetry => '再試行';
  @override
  String get decimalSeparator => '.';
  @override
  String get downloadRetrying => '接続が切れました。再試行しています…';
  @override
  String downloadPaused(String progress) => '一時停止中：$progress';
  @override
  String get actionResume => '再開';
  @override
  String get audioTranscribe => '文字起こし';
  @override
  String get audioTrim => 'トリミング';
  @override
  String get audioTrimWavOnly => 'トリミングできるのはWAVクリップだけです';
  @override
  String get audioTrimFailed => 'クリップをトリミングできませんでした。';
  @override
  String get audioTrimReplaced => '置き換えました。元のクリップはゴミ箱にあります。';
  @override
  String get audioTranscriptNote => '文字起こしをノートとして保存';
  @override
  String audioTranscriptNoteExists(String name) => '$name はすでにあります。置き換えますか？';
  @override
  String get audioTranscriptNoteFailed => 'ノートを保存できませんでした。';
  @override
  String get audioTranscribeUnsupported => 'このデバイスでは WAV 録音のみ対応';
  @override
  String get transcriptionQueued => '待機中';
  @override
  String get transcriptionPreparing => '音声を準備しています…';
  @override
  String transcriptionRunning(int percent) => '文字起こし中… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      '$model をダウンロード中 · $percent%';
  @override
  String get transcriptionSaved => '文字起こしを説明に追加しました';
  @override
  String get transcriptionNoSpeech => 'この録音では音声が認識されませんでした';
  @override
  String get transcriptionFailed => '文字起こしに失敗しました';
  @override
  String get transcriptionPickModelTitle => 'モデルを選択';
  @override
  String get transcriptionPickModelBody =>
      '文字起こしはこのデバイス上で行われ、録音がアップロードされることはありません。モデルのダウンロードは一度だけです。';
  @override
  String get transcriptionPickModelAction => 'ダウンロードして文字起こし';
  @override
  String get transcriptionModelRecommended => 'おすすめ';
  @override
  String get transcriptionExistingTitle => 'この録音にはすでに説明があります';
  @override
  String get transcriptionExistingBody => '文字起こしで置き換えますか、それとも下に追加しますか？';
  @override
  String get transcriptionAppend => '下に追加';
  @override
  String get transcriptionReplace => '置き換え';
  @override
  String get settingsSectionSync => '同期';
  @override
  String get syncNotConfigured => 'このライブラリでは未設定';
  @override
  String get syncNeverSynced => 'まだ同期していません';
  @override
  String syncLastSynced(String when) => '$when に同期';
  @override
  String get syncRunning => '同期中…';
  @override
  String syncScreenSubtitle(String library) => 'ライブラリ $library';
  @override
  String get syncUrlLabel => 'フォルダのアドレス';
  @override
  String get syncUrlRequired => 'サーバーのアドレスを入力';
  @override
  String get syncUrlHint => 'フォルダは作成済みである必要があります。サーバーに表示されるとおりにアドレスをコピーしてください。';
  @override
  String get syncBackendWebdav => 'WebDAV サーバー';
  @override
  String get syncBackendFolder => 'ローカルフォルダ';
  @override
  String get syncFolderLabel => 'フォルダ';
  @override
  String get syncFolderChoose => 'フォルダを選ぶ…';
  @override
  String get syncFolderHint =>
      'このデバイス上のフォルダで、別のツール（Syncthing、Dropbox、OneDrive、Google '
      'Drive）が同期を保っているもの。ライブラリはサーバーと同じようにこのフォルダと同期します。';
  @override
  String get syncFolderRequired => '先にフォルダを選んでください';
  @override
  String get syncHttpWarning => '暗号化されていない接続です。VPN 経由またはローカルネットワーク内なら問題ありません。';
  @override
  String get syncUserLabel => 'ユーザー';
  @override
  String get syncUserHint => 'サーバーが認証情報を求めない場合は空欄のままにします。';
  @override
  String get syncPasswordLabel => 'パスワード';
  @override
  String get syncPasswordHint => 'このデバイスのキーチェーンに保存され、ライブラリのファイルには保存されません。';
  @override
  String get syncPasswordKeepHint => '保存済みのパスワードを使う場合は空欄のままにします。';
  @override
  String get syncShowPassword => 'パスワードを表示';
  @override
  String get syncHidePassword => 'パスワードを隠す';
  @override
  String get syncTestAction => '接続をテスト';
  @override
  String get syncTesting => 'テスト中…';
  @override
  String get syncRetargetWarning => 'アドレスまたはユーザーを変えると、次回の同期は初回同期としてやり直しになります。';
  @override
  String get syncTestOk => '接続できました';
  @override
  String get syncModeFull => 'フルモード';
  @override
  String get syncModeCompatible => '互換モード';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => '読み取り、書き込み、削除';
  @override
  String get syncCapEtags => 'ファイルの指紋（ETag）';
  @override
  String get syncCapNoEtags => 'ファイルの指紋（ETag）なし';
  @override
  String get syncCapNoEtagsDetail => 'サイズと日付で比較し、不確かなときは再ダウンロードします';
  @override
  String get syncCapGuarded => '保護された書き込み';
  @override
  String get syncCapUnguarded => '保護されない書き込み';
  @override
  String get syncCapUnguardedDetail => '書き込む直前にサーバー上のファイルを確認します';
  @override
  String get syncCapMove => '再アップロードせずに名前変更';
  @override
  String get syncCapNoMove => 'サーバー上での名前変更なし';
  @override
  String get syncCapNoMoveDetail => '名前変更は削除と新規アップロードになります';
  @override
  String get syncCompatibleNote => '互換モードでも同期は同じように動作し、リクエストが少し増えるだけです。';
  @override
  String get syncTestInvalidUrl => '無効なアドレスです';
  @override
  String get syncTestInvalidUrlHint =>
      'http:// または https:// のアドレスを、ユーザーやパスワードを含めずに入力してください。';
  @override
  String get syncTestOffline => 'サーバーに接続できません';
  @override
  String get syncTestOfflineHint =>
      'VPN はオンですか？ 10.x や 192.168.x のアドレスは同じネットワークからしか使えません。';
  @override
  String get syncTestAuth => 'ユーザーまたはパスワードが拒否されました';
  @override
  String get syncTestAuthHint => '確認してから、もう一度テストしてください。';
  @override
  String get syncTestNotFound => 'フォルダが存在しません';
  @override
  String get syncTestNotFoundHint => 'サーバー上で作成するか、アドレスを修正してください。';
  @override
  String get syncTestUnsupported => 'WebDAV フォルダではありません';
  @override
  String get syncTestUnsupportedHint => 'サーバーは応答していますが、WebDAV としてではありません。';
  @override
  String get syncTestFailed => 'テストに失敗しました';
  @override
  String get syncSaveFailed => '設定は保存されませんでした：パスワードをここに保存できませんでした。';
  @override
  String get syncTestCertificate => '証明書は信頼されていません';
  @override
  String get syncTestCertificateHint =>
      '証明書を検証できません。指紋がサーバーの示すものと一致する場合にのみ信頼してください。';
  @override
  String get syncCertTrustTitle => 'この証明書を信頼しますか？';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      '$host の証明書を検証できません。\n\nSHA-256 '
      'フィンガープリント:\n$fingerprint\n\nこれが想定した証明書である場合にのみ信頼してください。Niman '
      'はこの接続先について、この証明書だけを受け入れ、ほかの証明書は受け入れません。';
  @override
  String get syncCertTrustAction => 'この証明書を信頼する';
  @override
  String get syncCertTrustedTitle => '証明書を信頼しました';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'この証明書を忘れますか？';
  @override
  String get syncCertForgetBody =>
      'この接続先はデバイスの証明書ストアに対して再び検証され、自己署名証明書はもう一度確認が必要になります。ほかに変わるものはありません。';
  @override
  String get syncCertForgetAction => '忘れる';
  @override
  String get syncNowAction => '今すぐ同期';
  @override
  String get syncSectionServer => 'サーバー';
  @override
  String get syncServerRow => 'アドレス、ユーザー、パスワード';
  @override
  String get syncRetestTitle => 'サーバーを再テスト';
  @override
  String syncProbedAgo(String when) => '最終テスト: $when';
  @override
  String get syncDisconnectTitle => 'このライブラリの接続を解除';
  @override
  String get syncDisconnectSubtitle => 'ファイルはここにもサーバーにも残ります';
  @override
  String get syncDisconnectConfirmTitle => '同期の接続を解除しますか？';
  @override
  String get syncDisconnectConfirmBody =>
      'このデバイスでのこのライブラリの同期を停止します。'
      'ファイルはここでもサーバーでも削除されません。'
      '再度接続すると、初回同期からやり直しになります。';
  @override
  String get syncDisconnectConfirm => '接続を解除';
  @override
  String get syncFirstTitle => '初回同期';
  @override
  String get syncFirstIntro => 'ライブラリとサーバー上のフォルダを比較しました：';
  @override
  String get syncFirstUpload => 'アップロード';
  @override
  String get syncFirstDownload => 'ダウンロード';
  @override
  String get syncFirstBoth => '両方にある';
  @override
  String get syncFirstBothHint => '同一なら転送なし。異なる場合は解決が必要';
  @override
  String get syncFirstNoDelete => '初回同期では、ここでもサーバーでも何も削除しません。';
  @override
  String get syncStartAction => '開始';
  @override
  String syncMassTrashTitle(int count) => 'ファイル $count 件をごみ箱に移動しますか？';
  @override
  String syncMassTrashBody(int count, int total) =>
      '同期済みの $total 件のファイルのうち $count '
      '件がサーバーにありません。通常は、アドレスの誤り、NAS '
      'ディスクの未マウント、または誤って空にされたフォルダが原因です。';
  @override
  String get syncMassTrashHint => '別のデバイスで本当に削除した場合は確定してください。ここではごみ箱に移動されます。';
  @override
  String get syncMassTrashConfirm => 'ごみ箱に移動';
  @override
  String syncMassDeleteTitle(int count) => 'サーバーからファイル $count 件を削除しますか？';
  @override
  String syncMassDeleteBody(int count, int total) =>
      '同期済みの $total 件のファイルのうち $count '
      '件がここにありません。削除していない場合は、キャンセルしてライブラリのフォルダを確認してください。';
  @override
  String get syncMassDeleteConfirm => 'サーバーから削除';
  @override
  String get syncStageConnecting => 'サーバーに接続中…';
  @override
  String get syncStageComparing => 'サーバーと比較中…';
  @override
  String syncStageApplying(int done, int total) => '同期中 · $done / $total';
  @override
  String get syncStatusWarnings => '同期完了（警告あり）';
  @override
  String syncConflictsHeader(int count) => 'ここでもサーバーでも変更 · $count';
  @override
  String get syncConflictHint => 'どちらのバージョンも変更していません';
  @override
  String get syncResolveAction => '解決';
  @override
  String syncFailuresHeader(int count) => '未同期 · $count';
  @override
  String get syncFailuresHint => '次回の同期で再試行します';
  @override
  String get syncAbortAuth => 'サーバーがパスワードを拒否しました';
  @override
  String get syncAbortMissingPassword => 'パスワードが保存されていません';
  @override
  String get syncAbortOffline => 'サーバーに接続できません';
  @override
  String get syncAbortRemoteMissing => 'サーバー上のフォルダがなくなりました';
  @override
  String get syncAbortUnsupported => 'サーバーが WebDAV として動作しなくなりました';
  @override
  String get syncAbortFailed => '同期に失敗しました';
  @override
  String get syncAbortNotConfirmed => '同期をキャンセルしました';
  @override
  String get syncAbortNothingTouched =>
      'ファイルは一切変更していません。変更内容は次回の同期が成功するまでここに残ります。';
  @override
  String syncLastSuccess(String when) => '最後に成功した同期: $when';
  @override
  String get syncNoSuccessYet => '成功した同期はまだありません';
  @override
  String get syncUpdatePasswordAction => 'パスワードを更新';
  @override
  String get syncRetryAction => '再試行';
  @override
  String get syncOpenSettingsAction => '設定';
  @override
  String syncTrashedSnack(int count) =>
      '同期しました · 他の場所で削除されたファイル $count 件がごみ箱にあります';
  @override
  String syncConflictsSnack(int count) => '同期しました · 解決が必要な競合が $count 件あります';
  @override
  String get syncShowAction => '表示';
  @override
  String get syncConflictTitle => '競合を解決';
  @override
  String get syncConflictBinary => 'テキストファイルではありません。残すコピーを選んでください。';
  @override
  String get syncConflictKeepNote => '残さなかったコピーはノートの履歴に保存されます。';
  @override
  String get syncKeepLocal => 'このデバイスの内容を残す';
  @override
  String get syncKeepRemote => 'サーバーの内容を残す';
  @override
  String get syncConflictLoadFailed => '両方のバージョンを読み込めませんでした';
  @override
  String get syncResolveFailed => '競合を解決できませんでした';
  @override
  String get syncResolved => '競合を解決しました';
  @override
  String get syncConflictMoved =>
      'その間に一方のバージョンが変更されたため、競合を読み直しました。もう一度選んでください。';
  @override
  String get syncSectionWhen => '同期のタイミング';
  @override
  String get syncAutoTitle => '自動';
  @override
  String get syncAutoSubtitle => '編集後、起動時、一定の間隔で';
  @override
  String get syncIntervalTitle => 'サーバーの確認間隔';
  @override
  String get syncIntervalSubtitle => 'アプリを開いている間のみ';
  @override
  String get syncIntervalDialogBody =>
      'アプリを開いている間に、他のデバイスで行われた変更を確認するためのものです。「しない」の場合は、編集後と起動時のみ同期します。';
  @override
  String syncIntervalMinutes(int count) => '$count 分';
  @override
  String get syncIntervalNever => 'しない';
  @override
  String get syncWifiOnlyTitle => 'Wi-Fi のみ';
  @override
  String get syncWifiOnlySubtitle => 'モバイルデータ通信では手動でのみ同期';
  @override
  String syncPendingChanges(int count) => '$count 件の変更が待機中';
  @override
  String syncRetryIn(String wait) => '$wait後に再試行';
  @override
  String syncWaitSeconds(int seconds) => '$seconds 秒';
  @override
  String syncWaitMinutes(int minutes) => '$minutes 分';
  @override
  String get syncWaitingForWifi => 'Wi-Fi を待機中';
  @override
  String get syncWaitingForNetwork => '接続を待機中';
  @override
  String get syncMobileDataHint => '「今すぐ同期」はモバイルデータ通信でも同期します。';
  @override
  String get syncQueueKeptHint => '変更はアプリを閉じてもここに残り、サーバーが応答すると自動的に送信されます。';
  @override
  String get syncAutoPaused => '自動同期は一時停止中';
  @override
  String get syncPausedAuthHint => 'パスワードを更新するか手動で同期すると再開します。';
  @override
  String get syncPausedServerHint => 'アドレスを修正するか手動で同期すると再開します。';
  @override
  String get syncPausedConfirmHint => '「今すぐ同期」では、削除される内容が表示され、先に確認を求められます。';
  @override
  String get syncNeedsConfirmation => '確認を待っています';
  @override
  String get syncMergeIntro => '重ならない編集はすでに統合されています。重なっている箇所は、どちらを残すか選んでください。';
  @override
  String get syncMergeClean => '2 つのバージョンはそのまま統合できます。重なりはありません。';
  @override
  String get syncMergeNoBase => '統合の元になる共通のバージョンがありません。2つのコピーが異なる箇所ごとに選んでください。';
  @override
  String syncMergeOverlap(int index, int total) => '重なり $index / $total';
  @override
  String get syncMergeFromLocal => 'このデバイスから';
  @override
  String get syncMergeFromRemote => 'サーバーから';
  @override
  String get syncMergeRemovedLines => '削除された行';
  @override
  String get syncMergeAbsentLines => 'このコピーにはありません';
  @override
  String get syncMergeKeepLocal => 'このデバイス';
  @override
  String get syncMergeKeepRemote => 'サーバー';
  @override
  String get syncMergeKeepBoth => '両方';
  @override
  String get syncMergeSave => '統合を保存';
  @override
  String get syncMergeKeepWhole => 'または、どちらか一方をまるごと残す';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'スキップ';
  @override
  String get welcomeNext => '次へ';
  @override
  String get welcomeBack => '戻る';
  @override
  String get welcomeStart => '書き始める';
  @override
  String get welcomeClose => '閉じる';
  @override
  String get welcomeNotesTitle => 'ノートはファイルです';
  @override
  String get welcomeNotesBody =>
      '1 つのノートは、選んだフォルダのなかの 1 つの .md ファ'
      'イルです。アカウントも独自形式もありません。Niman がなくて'
      'もあなたのもので、自分のサーバーと同期できます。';
  @override
  String get welcomeModesTitle => '好きなように書く';
  @override
  String get welcomeModesBody =>
      '書きながら整った見た目で確かめることも、Markdown のまま'
      '書くこともできます。[[ で別のノートにリンクし、数式と図は自動'
      'で描かれます。';
  @override
  String get welcomeKindsTitle => 'ノートはそれだけではない';
  @override
  String get welcomeKindsBody =>
      '買い物リスト、ボード、カードの束、プレゼンテーション。変わるのは'
      '見え方だけで、ファイルはノートのままです。';
  @override
  String get welcomeWorkTitle => '大きな仕事に取り組む';
  @override
  String get welcomeWorkBody =>
      'プロジェクトは、小説、講座、論文、ソフトウェアをひとつにまとめま'
      'す。ホワイトボードではノートや画像を並べ、矢印でつなぎます。';
  @override
  String get welcomeReadTitle => '読んで学ぶ';
  @override
  String get welcomeReadBody =>
      'PDF、本、コミックは前回の続きから開きます。ハイライトした部分'
      'はノートに入り、復習用のカードにもできます。';
  @override
  String get welcomeDaysTitle => '毎日を見渡す';
  @override
  String get welcomeDaysBody =>
      '期限とリマインダーのあるタスク、日記に 1 日 1 つのノート、'
      'カレンダーの予定。ホームには今日必要なものが集まります。';
  @override
  String get welcomeQuestionTitle => 'Markdown を書いたことはありますか？';
  @override
  String get welcomeQuestionNote =>
      'これはアプリの初期状態を決めるだけです。設定 → エディタ でいつでもエディタをオン／オフできます。';
  @override
  String get welcomeAnswerNone => 'まったくない';
  @override
  String get welcomeAnswerNoneHint => 'ライブエディタを使い、オンにするまで Markdown ソースは出しません。';
  @override
  String get welcomeAnswerSome => '少し';
  @override
  String get welcomeAnswerSomeHint => 'ライブエディタでノートを開き、Markdown ソースはスイッチひとつ先。';
  @override
  String get welcomeAnswerFluent => 'いつも使う';
  @override
  String get welcomeAnswerFluentHint => 'Markdown ソースを、アプリの既定どおりに。';
  @override
  String get welcomeTourOffer => 'アプリを案内して';
  @override
  String get welcomeTourOfferNote => '最初のライブラリを開いたらツアーが始まり、本物の操作部分を指します。';
  @override
  String get welcomeDeckCommand => 'Niman にできること';
  @override
  String get welcomeTourCommand => 'ツアーを見る';
  @override
  String get tourDone => '完了';
  @override
  String get tourOfferTitle => '案内しましょうか？';
  @override
  String get tourOfferBody =>
      'アプリをいくつかの手順で案内し、本物の操作部分を指します。どの手順でも止められ、あとでコマンドパレットから再開できます。';
  @override
  String get tourOfferYes => '案内して';
  @override
  String get tourOfferNo => '今はいい';
  @override
  String get tourTreeTitle => 'あなたのライブラリ';
  @override
  String get tourTreeBody =>
      'これが選んだフォルダで、フォルダごとに並びます。Niman の外でファイルにしたことは、届いた瞬間ここに出ます。';
  @override
  String get tourCreateTitle => 'ノートを作る';
  @override
  String get tourCreateBody =>
      'ノート、リスト、音声ノート、テンプレート、フォルダ、クイックノートは'
      'すべてここから始まります。';
  @override
  String get tourNoteTitle => '一度に 1 つのノート';
  @override
  String get tourNoteBody =>
      '画面のノート。開いたノートは上にタブで残り、広いウィンドウなら隣にもう 1 つのペインを開けます。';
  @override
  String get tourModesTitle => '3 つの書き方';
  @override
  String get tourModesBody =>
      'Markdown ソースを書く、読めるままに書く、読む — '
      'このスイッチはノートごとで、開く方法はライブラリの設定が決めます。';
  @override
  String get tourToolbarTitle => 'ツールバー';
  @override
  String get tourToolbarBody =>
      'いる行の書式設定と、右クリックでも同じ操作。Niman が読む記法はすべてカンニングペーパーにあります。';
  @override
  String get tourCheatsheetTitle => 'どの記法も、となりに';
  @override
  String get tourCheatsheetBody =>
      'これがカンニングペーパーです。どの例もコピーでき、「挿入」で開いているノートに入ります。';
  @override
  String get tourCheatsheetOpen => '開く';
  @override
  String get tourDockTitle => 'アウトライン、タグ、履歴';
  @override
  String get tourDockBody =>
      'ノートのアウトライン、タグ、過去のバージョンがとなりに。スマホではノートのメニューが同じ 3 つを開きます。';
  @override
  String get tourLibraryTitle => 'ライブラリのメニュー';
  @override
  String get tourLibraryBody =>
      'ライブラリの名前はバーの先頭に出ます。そのメニューでは、別のライブラ'
      'リを開く、同期を見る、フォルダを取り込む、このライブラリを閉じる、が'
      'できます。';
  @override
  String get tourPlacesBody =>
      'ホーム、ノート、タスク、日記、本、学習、プロジェクト、統計が、そ'
      'れぞれの名前で並びます。どれかを右クリックするとメニューが開き、'
      'ノートの横に開くか、バーから非表示にできます。';
  @override
  String get tourBarBody => 'よく使う 4 つの場所は、設定 → ナビゲーションで選べます。残りは「その他」の中にあります。';
  @override
  String get tourColumnTitle => '場所ごとに 1 つの列';
  @override
  String get tourColumnBody =>
      'ノートの横には、場所ごとに専用の列があります。ノートのツリー、タスク'
      'のビュー、日記の月、本の棚、学習のデッキです。今いる場所を押すと、列'
      'が表示されたり隠れたりします。';
  @override
  String get tourSearchBody =>
      'ノート、タスク、コマンド、設定を 1 つの検索で。入力すると、そこへ移動したり実行したりできます。';
  @override
  String get tourCreatePhoneBody =>
      '＋で「新規」シートが開きます。ノート、タスク、予定、今日の日記エント'
      'リなどです。長押しすると、その場所らしいものをすぐ作ります。';
  @override
  String get tourMoreBody => 'バーに入らなかった場所、続いてライブラリ（切り替え、同期、取り込み、ごみ箱）と設定です。';
  @override
  String get tourNotePhoneBody => '画面のノートです。開いたノートは開いたままで、バーの数をタップすると一覧が開きます。';
  @override
  String welcomePageOf(int page, int of) => '$page / $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => '入れ子のチェックボックスをまとめて';
  @override
  String get cascadeChecklistSubtitle =>
      'チェックすると、その下に入れ子になったものも一緒にチェックされます。外すとそのままです。';
  @override
  String get linkPreviewTitle => 'リンクのプレビュー';
  @override
  String get linkPreviewSubtitle =>
      '閲覧表示ではリンクにポインタを重ね、エディタでは Ctrl (Mac は ⌘) '
      'を押しながら重ねると、リンク先のノートを小さなカードで確認できます。タッチ画面では、閲覧表示でリンクを長押ししてください。';
  @override
  String get linkPreviewOpen => '開く';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'インデックスを再構築';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => '$fix のことですか？';
  @override
  String get templateHintNoFix => '修正候補はありません — テキストは書かれたままにします。';
  @override
  String get templateHintFixAction => '修正';
  @override
  String get templateHintDismissAction => '破棄';
  @override
  String templateProblems(int count) => 'このテンプレートに $count 件の問題';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => '$named の見出し';
  @override
  String wikilinkBlocksIn(String named) => '$named のブロック';
  @override
  String get wikilinkHeadingsEverywhere => 'ライブラリ全体の見出し';
  @override
  String get wikilinkBlocksEverywhere => 'ライブラリ全体のブロック';
  @override
  String wikilinkPlacesIn(String named) => '$named の場所';
  @override
  String get wikilinkThisNote => 'このノート';
  @override
  String wikilinkNoMatchHeading(String query) => '「$query」 に一致する見出しはありません。';
  @override
  String wikilinkNoMatchBlock(String query) => '「$query」 に一致するブロックはありません。';
  @override
  String wikilinkNoMatchNote(String query) => '「$query」 に一致するノートはありません。';
  @override
  String wikilinkNoMatchFile(String query) => '「$query」に一致するファイルはありません。';
  @override
  String get wikilinkNoHeading => 'このノートにその名前の見出しはありません';
  @override
  String get wikilinkNoBlock => 'このノートにその ID のブロックはありません';
  @override
  String get wikilinkNoHeadingAnywhere => 'ライブラリにそのような見出しのあるノートはありません';
  @override
  String get wikilinkNoBlockAnywhere => 'ライブラリにその ID のブロックのあるノートはありません';
  @override
  String get wikilinkNoNote => 'ライブラリにその名前または別名のものはありません';
  @override
  String wikilinkAlias(String alias) => '別名 $alias';
  @override
  String get wikilinkBookNote => 'ページは一覧から名前で選ぶものではなく、番号を入力します。';
  @override
  String get wikilinkFooterMove => '移動';
  @override
  String get wikilinkFooterOr => 'または';
  @override
  String get wikilinkFooterInsert => '挿入';
  @override
  String get wikilinkFooterClose => '閉じる';
  @override
  String get suggesterPageHint => '数字を入力';
  @override
  String get suggesterChapterHint => '本の中のファイル名を入力';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      '開き波かっこが閉じられていません: このプレースホルダーを閉じるものがありません';
  @override
  String get templateProblemEmptyPlaceholder => '空のプレースホルダー: 波かっこの中に名前がありません';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      '不明なプレースホルダー 「$name」';
  @override
  String templateProblemAskNoLabel(String name) =>
      '「$name」 にラベルがありません: 何も尋ねず、プレースホルダーはそのまま残ります';
  @override
  String templateProblemCounterNoName(String name) =>
      '「$name」 に名前がありません: 何も数えず、プレースホルダーはそのまま残ります';
  @override
  String templateProblemCursorFilters(String name) =>
      '「$name」 はフィルターを受け付けません: カーソルは置かれず、プレースホルダーはそのまま残ります';
  @override
  String get templateProblemUnclosedQuote =>
      '日付フォーマットの引用符が閉じられていません: それ以降は通常のテキストとして読み込まれます';
  @override
  String templateProblemUnknownDateToken(String token) => '不明な日付トークン 「$token」';
  @override
  String get templateProblemEmptyFilter => '空のフィルター: 「|」 の後に名前がありません';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '「$filter」 は日付を移動します: 移動を受け付けるのは $formats だけで、ほかのどのフィルターよりも前に限ります';
  @override
  String templateProblemNotADateMove(String filter) =>
      '「$filter」 は日付の移動ではありません: 移動は数と単位で、「+7d」 や 「-1w」 のように書きます';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '「$filter」 は $units に合わせます。「$unit」 ではありません';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '「$filter」 の幅には数が必要ですが、「$argument」 は数ではありません';
  @override
  String templateProblemUnknownFilter(String name) => '不明なフィルター 「$name」';
  @override
  String get diagramTitle => '図';

  @override
  String get fullScreen => '全画面';
  @override
  String get commandInsertDiagram => '図を挿入…';

  @override
  String get toolbarDiagram => '図';

  @override
  String diagramAllKinds(int count) => '全$count種類';

  @override
  String get diagramCommonKinds => 'よく使う種類';

  @override
  String diagramOpensBuilder(String kind) => '$kind、ビルダーを開く';

  @override
  String diagramInsertsStarter(String kind) => '$kind、ひな形を挿入';

  @override
  String get diagramKindFlowchart => 'フローチャート';

  @override
  String get diagramHintFlowchart => '手順と分岐';

  @override
  String get diagramKindSequence => 'シーケンス図';

  @override
  String get diagramHintSequence => 'やり取りを順に';

  @override
  String get diagramKindPie => '円グラフ';

  @override
  String get diagramHintPie => '全体に占める割合';

  @override
  String get diagramKindGantt => 'ガントチャート';

  @override
  String get diagramHintGantt => '日付ごとのタスク';

  @override
  String get diagramKindMindMap => 'マインドマップ';

  @override
  String get diagramHintMindMap => '中心から広がる考え';

  @override
  String get diagramKindTimeline => 'タイムライン';

  @override
  String get diagramHintTimeline => '出来事を順に';

  @override
  String get diagramKindClass => 'クラス図';

  @override
  String get diagramHintClass => '型と関係';

  @override
  String get diagramKindState => '状態遷移図';

  @override
  String get diagramHintState => '状態と遷移';

  @override
  String get diagramKindEr => 'ER図';

  @override
  String get diagramHintEr => 'エンティティと関係';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => '人とシステム';

  @override
  String get diagramKindRequirement => '要件図';

  @override
  String get diagramHintRequirement => '要件とその充足';

  @override
  String get diagramKindJourney => 'ユーザージャーニー';

  @override
  String get diagramHintJourney => '作業の流れと満足度';

  @override
  String get diagramKindGitGraph => 'Gitグラフ';

  @override
  String get diagramHintGitGraph => 'ブランチとコミット';

  @override
  String get diagramKindKanban => 'かんばん';

  @override
  String get diagramHintKanban => '列に並ぶカード';

  @override
  String get diagramKindQuadrant => '象限図';

  @override
  String get diagramHintQuadrant => '2軸上の点';

  @override
  String get diagramKindXyChart => 'XYチャート';

  @override
  String get diagramHintXyChart => '棒と折れ線';

  @override
  String get diagramKindSankey => 'サンキー図';

  @override
  String get diagramHintSankey => 'ノード間の流れ';

  @override
  String get diagramKindBlock => 'ブロック図';

  @override
  String get diagramHintBlock => 'グリッド上のブロック';

  @override
  String get diagramKindPacket => 'パケット図';

  @override
  String get diagramHintPacket => 'ビット単位のフィールド';

  @override
  String get diagramKindRadar => 'レーダーチャート';

  @override
  String get diagramHintRadar => '軸上の曲線';

  @override
  String get diagramKindTreemap => 'ツリーマップ';

  @override
  String get diagramHintTreemap => '木構造を面積で';

  @override
  String get diagramKindArchitecture => 'アーキテクチャ図';

  @override
  String get diagramHintArchitecture => 'サービスとつながり';

  @override
  String get commandExpandSelection => '選択範囲を拡大';

  @override
  String get commandShrinkSelection => '選択範囲を縮小';

  @override
  String get commandGoToHeading => '見出しへ移動';

  @override
  String get commandGoToLine => '行へ移動';

  @override
  String get commandNextHeading => '次の見出し';

  @override
  String get commandPreviousHeading => '前の見出し';

  @override
  String get commandToggleFold => '折りたたみを切り替え';

  @override
  String get commandFoldAll => 'すべて折りたたむ';

  @override
  String get commandUnfoldAll => 'すべて展開';

  @override
  String goToLineHint(int line, int lines) =>
      '$line / $lines 行目。行番号、または 行:桁 を入力します。';

  @override
  String get commandInsertTemplate => 'テンプレートを挿入';
  @override
  String get commandInsertColumns => '段組みを挿入';

  @override
  String get commandInsertEisenhower => 'アイゼンハワーマトリクスを挿入';

  @override
  String get eisenhowerMatrix => 'アイゼンハワーマトリクス';

  @override
  String get commandInsertMindMap => 'マインドマップを挿入';

  @override
  String get commandConvertListToMindMap => 'リストをマインドマップに変換';
  @override
  String get commandMoveLineUp => '行を上へ移動';
  @override
  String get commandMoveLineDown => '行を下へ移動';
  @override
  String get commandDuplicateLineUp => '行を上に複製';
  @override
  String get commandDuplicateLineDown => '行を下に複製';
  @override
  String get commandDeleteLine => '行を削除';
  @override
  String get commandInsertLineBelow => '下に行を挿入';
  @override
  String get commandInsertLineAbove => '上に行を挿入';
  @override
  String get commandSelectLine => '行を選択';

  @override
  String get commandFormatTable => '表を整形';
  @override
  String get commandGoToMatchingBracket => '対応する括弧へ移動';
  @override
  String get commandToggleComment => 'コメントを切り替え';
  @override
  String get commandJoinLines => '行を結合';
  @override
  String get commandUpperCase => '大文字に変換';
  @override
  String get commandLowerCase => '小文字に変換';
  @override
  String get commandTitleCase => 'タイトルケースに変換';
  @override
  String get commandSortLinesAscending => '行を昇順に並べ替え';
  @override
  String get commandSortLinesDescending => '行を降順に並べ替え';
  @override
  String get toolMindMapSubtitle => 'カーソル位置のリストをマインドマップに置き換えます';

  @override
  String get toolMindMapNeedsList => 'カーソルがリストの中にありません';

  @override
  String get toolEisenhowerSubtitle => '緊急で重要なタスクのグリッド';

  @override
  String get eisenhowerUrgent => '緊急';

  @override
  String get eisenhowerNotUrgent => '緊急でない';

  @override
  String get eisenhowerImportant => '重要';

  @override
  String get eisenhowerNotImportant => '重要でない';

  @override
  String get toolNeedsEditor => 'ノートがエディターで開かれていません';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => '文字認識';

  @override
  String get ocrIntro =>
      'スキャンした PDF や画像の文字を読み取り、隣のノートに書き出します。すべてこの'
      'デバイス上で動作し、エンジンと各言語は最初に必要になったときに一度だけダウンロードされます。';

  @override
  String get ocrEngineTitle => 'エンジン';

  @override
  String get ocrEngineSystem => 'システムライブラリ';

  @override
  String get ocrEngineBundled => 'アプリに同梱';

  @override
  String get ocrEngineUnavailable => 'このデバイス用のエンジンはありません';

  @override
  String get ocrEngineDeleteTitle => 'エンジンを削除しますか？';

  @override
  String get ocrQualityTitle => '品質';

  @override
  String get ocrQualityFast => '高速';

  @override
  String get ocrQualityBest => '最高';

  @override
  String get ocrQualityHint =>
      '高速：1 言語あたり 1–4 MB、どのデバイスでも速い。最高：1 言語あたり 10–15 '
      'MB、読み取りにくいスキャンに強いが 2～3 倍遅い。品質ごとに言語ファイルは別です。';

  @override
  String get ocrLanguageTitle => '既定の言語';

  @override
  String get ocrAlsoTitle => '2 つ目の言語';

  @override
  String get ocrAlsoSubtitle => '2 つの言語が混ざったページ用';

  @override
  String get ocrAlsoNone => 'なし';

  @override
  String ocrOnDevice(String size) => 'このデバイス上 · $size';

  @override
  String get ocrOtherLanguages => 'その他の言語';

  @override
  String ocrSearchLanguages(int count) => '$count 言語を検索';

  @override
  String get ocrLanguageDefault => '既定';

  @override
  String ocrLanguageDeleteTitle(String language) => '$language を削除しますか？';

  @override
  String ocrDeleteBody(String size) =>
      '$size が解放されます。文字認識で必要になったときに再びダウンロードされます。';

  @override
  String get ocrRecognizeAction => '文字を認識';

  @override
  String get ocrPagesTitle => 'ページ';

  @override
  String ocrPagesAll(int count) => '全 $count ページ';

  @override
  String ocrPagesThis(int page) => 'このページ（$page）';

  @override
  String get ocrPagesFrom => 'から';

  @override
  String get ocrPagesTo => 'まで';

  @override
  String get ocrSavedAs => '保存先';

  @override
  String get ocrSavedAsHint => 'ファイルの隣のノート。ページごとに 1 セクション。ほかのノートと同じく検索できます。';

  @override
  String get ocrPdfHasText => 'この PDF にはすでにテキストがあります。認識する必要はないかもしれません。';

  @override
  String ocrNeedsDownload(String size) => 'まず $size のダウンロードが必要です';

  @override
  String get ocrNeedsDownloadHint => '一度だけ：その後はオフラインで動作します。';

  @override
  String get ocrDownloadAndRecognize => 'ダウンロードして認識';

  @override
  String ocrRecognizing(int page, int total) => '認識中 $page / $total ページ';

  @override
  String get ocrPreparing => '文字認識に必要なファイルをダウンロード中…';

  @override
  String ocrRecognized(int words) => '文字を認識しました · $words 語';

  @override
  String get ocrOpenText => 'テキストを開く';

  @override
  String get ocrFailed => '文字認識に失敗しました';

  @override
  String get commandNeedOcrFile => '画面に PDF か画像が必要です';

  @override
  String get ocrTextTitle => 'テキスト';

  @override
  String get ocrScanTitle => 'スキャン';

  @override
  String get ocrOpenAsNote => 'ノートとして開く';

  @override
  String get ocrShowText => 'テキストを表示';

  @override
  String get ocrHideText => 'テキストを隠す';

  @override
  String get ocrCopyText => 'コピー';
  @override
  String get ocrAreaTitle => '認識されたテキスト';
  @override
  String get ocrAreaAction => '範囲のテキスト';
  @override
  String get ocrAreaNothing => 'テキストが見つかりませんでした。';

  @override
  String ocrLostPlaces(int page, int lines) =>
      '$page ページ：$lines 行がスキャン上の位置を失いました。そこの注釈はページ全体に付きます。';

  @override
  String ocrRecognizeAgain(int page) => '$page ページを再認識';

  @override
  String get captureWebPage => 'ウェブページを取り込む';

  @override
  String get capturePageField => 'ページ';

  @override
  String get captureFromClipboard => 'クリップボードから取得しました。';

  @override
  String get captureInvalidUrl => 'ウェブアドレスは http:// または https:// で始まります。';

  @override
  String get captureRead => '読み込む';

  @override
  String get captureDownloading => 'ダウンロード中…';

  @override
  String captureDownloaded(String size) => 'ダウンロード済み · $size';

  @override
  String captureFewWords(int words) => '見つかったのは $words 語だけです';

  @override
  String get captureRunningBrowser => 'ブラウザでページを実行しています…';

  @override
  String get captureBrowserPrivacy =>
      'ブラウザは専用のプロファイルで非表示のまま動作し、終了後にプロファイルは削除されます。お使いのブラウザやログイン情報には触れません。';

  @override
  String get captureReadInBrowser => 'ブラウザでページを実行してから読み込みました';

  @override
  String get captureNoArticle => '記事が見つかりません。ノートにはタイトル、説明、リンクが残ります。';

  @override
  String get captureTitleField => 'タイトル';

  @override
  String get captureFolderField => 'フォルダ';

  @override
  String get captureAddTag => 'タグを追加';

  @override
  String get capturePreview => 'プレビュー';

  @override
  String captureWordsMinutes(int words, int minutes) => '$words 語 · $minutes 分';

  @override
  String captureDownloadPictures(int count, String folder) =>
      '$count 枚の画像を $folder/ にダウンロード';

  @override
  String get captureRemoved => '削除したもの';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'スクリプト $scripts 件とスタイル $styles 件';

  @override
  String get captureRemovedMenu => 'ナビゲーションメニュー';

  @override
  String get captureRemovedBanner => 'Cookie のバナー';

  @override
  String captureRemovedAround(int words) => 'ページの残り · $words 語';

  @override
  String get captureSaveNote => 'ノートを保存';

  @override
  String get captureSaving => '保存中…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman '
      'はこのページを読み込めませんでした。ログイン後か、実行できなかったスクリプトの後でしか本文が表示されないページです。読むには[リンクを開いて'
      'ください](<$url>)。';

  @override
  String get captureFailScheme => '取り込めるのは http と https のページだけです。';

  @override
  String get captureFailRedirects => 'ページのリダイレクトが多すぎます。';

  @override
  String get captureFailTimeout => 'ページが時間内に応答しませんでした。';

  @override
  String get captureFailTooLarge => 'ページが 10 MB を超えています。';

  @override
  String get captureFailNotHtml => 'これはウェブページではありません（ファイル、PDF、画像など）。';

  @override
  String captureFailStatus(String code) => 'サイトがエラーを返しました（$code）。';

  @override
  String get captureFailNetwork => 'ページに接続できませんでした。接続を確認してください。';

  @override
  String get captureDropHint => 'ドロップしてこのページを取り込む';

  @override
  String get captureDropDetail => '取り込みダイアログがこのページで開きます。';

  @override
  String get captureSaveToNiman => 'Niman に保存';

  @override
  String get captureBackgroundHint => 'ブラウザに戻ります。ノートの準備ができたら通知でお知らせします。';

  @override
  String get captureAppendToNote => 'ノートに追加';

  @override
  String get captureAppend => '追加';

  @override
  String captureReadingHost(String host) => '$host を読み込み中…';

  @override
  String captureSavedTitle(String title) => '保存しました: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words 語 · 画像 $images 枚';

  @override
  String get captureSavedUnreadable => '記事なしで保存しました';

  @override
  String captureUnreadableBody(String host) =>
      '$host を読み込めませんでした。タイトル、説明、リンクは残しました';

  @override
  String captureQuoteAdded(String note) => '引用を $note に追加しました';

  @override
  String captureQuoteFrom(String title) => '「$title」から';

  @override
  String captureFailedTitle(String host) => '$host を取り込めませんでした';

  @override
  String get captureShowFolder => 'フォルダを表示';

  @override
  String get captureOpen => '開く';

  @override
  String get captureQuote => '引用';

  @override
  String captureNewNoteIn(String folder) => '$folder に新しいノート';

  @override
  String captureDownloadPicturesTo(String folder) => '画像を $folder/ にダウンロード';

  @override
  String get highlightAction => 'ハイライト';

  @override
  String get highlightMark => 'ハイライト';
  @override
  String get gatherHighlightsAction => 'ハイライトをまとめる';
  @override
  String get gatherHighlightsEmpty => 'ハイライトや注釈はまだありません。';
  @override
  String get gatherHighlightsKeep => '注釈ノートに保存';
  @override
  String get gatherHighlightsKept => '注釈ノートに保存しました。';
  @override
  String get gatherHighlightsHeading => 'ハイライト';

  @override
  String get highlightRemove => 'ハイライトを削除';

  @override
  String get highlightFailed => 'ハイライトを保存できませんでした';

  @override
  String get highlightYellow => '黄';

  @override
  String get highlightGreen => '緑';

  @override
  String get highlightBlue => '青';

  @override
  String get highlightPink => 'ピンク';

  @override
  String get selectionListen => '聴く';

  @override
  String get highlightInYellow => '黄でハイライト';

  @override
  String get highlightInGreen => '緑でハイライト';

  @override
  String get highlightInBlue => '青でハイライト';

  @override
  String get highlightInPink => 'ピンクでハイライト';

  @override
  String get otherApps => 'ほかのアプリ';

  @override
  String otherAppsCount(int count) => '翻訳、アシスタント、検索: $count 個のアプリ';

  @override
  String get otherAppsPinned => 'ピン留め';

  @override
  String get otherAppsAll => 'すべて';

  @override
  String get otherAppsPinHint => 'ピン留めしたアプリは、最初のシートの「ほかのアプリ」の上に表示されます。';

  @override
  String otherAppsFailed(String app) => '$app にテキストを渡せませんでした';

  @override
  String get otherAppsBack => '「その他」に戻る';

  @override
  String get highlightCopy => 'コピー';

  @override
  String get pasteAsMarkdown => 'Markdown として貼り付け';

  @override
  String get pastedAsTable => '表として貼り付けました';

  @override
  String get pastedAsLink => 'リンクとして貼り付けました';

  @override
  String get pasteAsText => 'テキストとして貼り付け';

  @override
  String attachFailed(String name) => '$name を添付できませんでした';

  @override
  String get pastedAsMarkdown => 'Markdown として貼り付けました';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Markdown として貼り付けました · $host へのリンク付き';

  @override
  String get settingsAreaNavigation => 'ナビゲーション';

  @override
  String get navigationIntro =>
      '場所を好きなところへドラッグします。非表示にした場所もコマンドパレットから開けます。'
      'パソコンでは、左の列に非表示以外のすべてがこの順で並びます。';

  @override
  String get navigationScopeLibrary => 'このライブラリ';

  @override
  String get navigationScopeDevice => 'このデバイスのみ';

  @override
  String get tabMore => 'その他';
  @override
  String get navigationPhoneBar => 'スマートフォンのバー';
  @override
  String get navigationSectionBar => 'バーの中';
  @override
  String get navigationSectionMore => '「その他」の中';
  @override
  String get navigationSectionHidden => '非表示';
  @override
  String get navigationNothingHidden => '非表示の場所はありません';
  @override
  String get navigationMoveToBar => 'バーへ移動';
  @override
  String get navigationMoveUnderMore => '「その他」へ移動';
  @override
  String get navigationBarFull => 'バーに置けるのは4か所までです。先に1つ外してください';
  @override
  String get navigationLastInBar => 'バーには必ず1か所残ります';
  @override
  String navigationNotInBar(String place) => '$placeはバーに置けません';
  @override
  String backToPlace(String place) => '$placeに戻る';
  @override
  String get morePlaces => '場所';
  @override
  String get moreImportConvert => 'インポートと変換';
  @override
  String moreSyncConflicts(int count) => count == 1 ? '競合 1 件' : '競合 $count 件';
  @override
  String get navigationAlwaysShown => '常に表示';
  @override
  String get featuresTitle => '機能';
  @override
  String get featureOffInFeatures => '機能でオフ';
  @override
  String get featureOffInLibrary => 'このライブラリでオフ';
  @override
  String featureOffInLibraryNamed(String feature) => '$feature はこのライブラリでオフです';
  @override
  String get featureNameSearch => '検索';
  @override
  String get featureNameQuickNote => 'クイックノート';
  @override
  String get featureNameTemplates => 'テンプレート';
  @override
  String get featureNameCapture => 'ウェブキャプチャ';
  @override
  String get featureNameTodo => 'タスクとリマインダー';
  @override
  String get featureNameJournal => '日記';
  @override
  String get featureNameCalendar => 'カレンダー';
  @override
  String get featureNameLists => 'リスト';
  @override
  String get featureNameShopping => '買い物リスト';
  @override
  String get featureNameAudio => '音声ノート';
  @override
  String get featureNameTranscription => '文字起こし';
  @override
  String get featureNameSlides => 'スライド';
  @override
  String get featureNameFlashcards => 'フラッシュカードと学習';
  @override
  String get featureNameReaders => 'PDF・EPUB・コミックリーダー';
  @override
  String get featureNameAnnotations => '注釈';
  @override
  String get featureNameOcr => '文字認識';
  @override
  String get featureNameHome => 'ホーム';
  @override
  String get featureNameWidgets => 'ホーム画面ウィジェット';
  @override
  String get featuresDescription => 'このライブラリが使うもの。オフにしてもファイルからは何も削除されません。';
  @override
  String get featuresPresetLabel => 'プリセット';
  @override
  String get featurePresetEverything => 'すべて';
  @override
  String get featurePresetWriting => '執筆';
  @override
  String get featurePresetNotesOnly => 'ノートのみ';
  @override
  String get featurePresetTasks => 'タスクと日記';
  @override
  String get featurePresetCustom => 'カスタム';
  @override
  String get featurePresetEverythingHint => 'アプリ全体';
  @override
  String get featurePresetWritingHint => 'ノート、検索、テンプレート、リーダー';
  @override
  String get featurePresetNotesOnlyHint => 'ノート、検索、リンク';
  @override
  String get featurePresetTasksHint => 'タスク、日記、カレンダー、ホーム';
  @override
  String get featuresSectionFinding => '探す・書く';
  @override
  String get featuresSectionPlanning => '計画';
  @override
  String get featuresSectionKinds => 'ノートの種類';
  @override
  String get featuresSectionReading => '読む';
  @override
  String get featuresSectionAround => 'アプリまわり';
  @override
  String featureNeeds(String feature) => '$feature が必要';
  @override
  String get featureAboutSearch => 'すべてのノートから言葉を探します';
  @override
  String get featureAboutQuickNote => 'いつでもすぐ開ける 1 つのノート';
  @override
  String get featureAboutTemplates => '最初から内容が入った新しいノート';
  @override
  String get featureAboutCapture => 'ウェブページや引用をノートとして保存します';
  @override
  String get featureAboutTodo => 'todo.txt のやること。リマインダー付き';
  @override
  String get featureAboutJournal => '1 日 1 つのノート';
  @override
  String get featureAboutCalendar => 'calendar.txt の予定。リマインダー付き';
  @override
  String get featureAboutLists => '項目にチェックを付けられるノート';
  @override
  String get featureAboutShopping => '買うものとその数量';
  @override
  String get featureAboutAudio => 'ノートに残す音声の録音';
  @override
  String get featureAboutTranscription => '音声の録音を文字にします';
  @override
  String get featureAboutSlides => 'ノートをプレゼンテーションとして表示します';
  @override
  String get featureAboutFlashcards => '質問と答えのカードで暗記します';
  @override
  String get featureAboutKanban => '作業の進み具合に合わせて列を移るカード';
  @override
  String get featureAboutReaders => 'PDF、本、コミックを Niman の中で開きます';
  @override
  String get featureAboutAnnotations => '読んだものに付けるハイライトとコメント';
  @override
  String get featureAboutCatalogs => 'オンラインカタログから本を探してダウンロードします';
  @override
  String get featureAboutOcr => '画像やスキャンの中の文字を読み取ります';
  @override
  String get featureAboutHome => '好きなタイルを並べるスタートページ';
  @override
  String get featureAboutWidgets => 'スマートフォンのホーム画面に表示するタスクとノート';
  @override
  String get featureOffSearch => 'オフ: 検索画面もコマンドもなし';
  @override
  String get featureOffQuickNote => 'オフ: 共有されたテキストは代わりに読み込むへ送られます';
  @override
  String get featureOffTemplates => 'オフ: 新しいノートと日記の項目は既定の内容で始まります';
  @override
  String get featureOffCapture => 'オフ: ページのキャプチャなし。リンクは通常のリンクのままです';
  @override
  String get featureOffTodo => 'オフ: todo.txt は通常のファイルのまま。リマインダーなし';
  @override
  String get featureOffJournal => 'オフ: 項目は通常のノートのままです';
  @override
  String get featureOffCalendar => 'オフ: calendar.txt は通常のファイルのまま。予定のリマインダーなし';
  @override
  String get featureOffKind => 'オフ: 通常のノートとして開きます';
  @override
  String get featureOffTranscription => 'オフ: 文字起こし操作なし。音声ノートの録音と再生はできます';
  @override
  String get featureOffReaders => 'オフ: システムのアプリで開きます';
  @override
  String get featureOffAnnotations => 'オフ: ハイライトも印もなし。作成済みのノートは残ります';
  @override
  String get featureOffOcr => 'オフ: スキャンなし。読み取り済みのテキストは残ります';
  @override
  String get featureOffHome => 'オフ: ホーム画面もタイルもなし';
  @override
  String get featureOffWidgets => 'オフ: ウィジェットにオフであることが表示されます';
  @override
  String get featuresIntroTitle => 'このライブラリが使うものを選びます';
  @override
  String get featuresIntroBody =>
      'Niman では、このライブラリが使うものを選べるようになりました。今はすべてオンです。不要なものはオフにしてください。後から設定 → '
      '機能で変更できます。';
  @override
  String get featuresIntroDone => '完了';
  @override
  String get featuresCreatedTitle => 'このライブラリは何のため？';
  @override
  String get featuresCreatedBody =>
      '出発点を選んでください。下のスイッチを設定するだけで、どれでも今すぐでも後から設定 → 機能でも切り替えられます。';
  @override
  String get featuresShowIntroTitle => 'この案内をもう一度表示';
  @override
  String get featuresShowIntroBody => 'この画面を説明するカードです。スイッチは何も変わりません。';
  @override
  String get featuresShowIntroAction => '表示';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? 'リマインダー1件を取り消しました' : 'リマインダー$count件を取り消しました';
  @override
  String get navigationStart => '起動時の画面';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden は非表示です。$start で起動します。';

  @override
  String get newSlidesTitle => '新しいスライド';

  @override
  String get newSlidesDefault => 'マイスライド';

  @override
  String get showSlidesTooltip => 'スライドを表示';

  @override
  String get slidesPresent => 'プレゼンテーション';

  @override
  String get slidesPresenterView => '発表者ビュー';

  @override
  String get slidesMarkdownPreview => 'Markdown プレビュー';

  @override
  String get slidesExportPdf => 'スライドを PDF に書き出す';

  @override
  String get slidesSpeakerNotes => 'スピーカーノート';

  @override
  String get slidesOverview => '一覧';

  @override
  String get slidesNotes => 'ノート';

  @override
  String get slidesExit => '終了';

  @override
  String get slidesPrevious => '前へ';

  @override
  String get slidesNext => '次へ';

  @override
  String get slidesNow => '現在';

  @override
  String get slidesElapsed => '経過';

  @override
  String get slidesSlideOnly => 'スライドのみ';

  @override
  String get slidesPause => '一時停止';

  @override
  String get slidesRestart => '最初から';

  @override
  String get slidesSwipeToExit => '下にスワイプして終了';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => '開いているスライドノートが必要';

  @override
  String get slidesTemplateSecond => '2 枚目のスライド';

  @override
  String get slidesTemplatePoint => 'ポイント';

  @override
  String get slidesTemplateNote => 'ここで話すこと — あなただけに見えます。';

  @override
  String get tabHome => 'ホーム';

  @override
  String get homeTileActions => 'アクション';

  @override
  String get homeTileJournalToday => '今日の日記';

  @override
  String get homeTileTasksDue => '期限のあるタスク';

  @override
  String get homeTileRecent => '最近変更';
  @override
  String get homeTileContinueReading => '続きを読む';

  @override
  String get homeTilePinned => 'ピン留め';

  @override
  String get homeTileJournalCalendar => '日記カレンダー';

  @override
  String get homeTileTopTags => 'よく使うタグ';

  @override
  String get homeTileRandomNote => 'ランダムなノート';

  @override
  String get homeTileSearch => '保存した検索';

  @override
  String get homeJournalEmpty => '今日はまだ何も書いていません。';

  @override
  String get homeJournalWrite => '今日のエントリーを書く';

  @override
  String get homeTasksEmpty => '未完了のタスクはありません。';
  @override
  String get homeTileEventsToday => '今日のイベント';
  @override
  String get homeEventsEmpty => '今日のイベントはありません';

  @override
  String get homeNotesEmpty => 'まだノートがありません。';
  @override
  String get homeReadingEmpty => 'まだ読み始めた本、コミック、PDFはありません。';

  @override
  String get homePinnedEmpty => 'ノートをピン留めするとここに表示されます。';

  @override
  String get homeTagsEmpty => 'まだタグがありません。';

  @override
  String get homeSearchEmpty => '一致するものはありません。';

  @override
  String get homeSearchNoQuery => 'まだ検索条件がありません。';

  @override
  String get homeRandomAnother => '別のノート';

  @override
  String get homeEdit => 'ホームを編集';

  @override
  String get homeEditDone => '完了';

  @override
  String get homeReset => 'リセット';

  @override
  String get homeResetTitle => 'ホームをリセットしますか？';

  @override
  String get homeResetBody => 'すべてのタイルが既定のホームに戻ります。';

  @override
  String get homeUseLibraryTitle => 'ライブラリのホームを使いますか？';

  @override
  String get homeUseLibraryBody => 'このデバイス独自のホームは破棄され、ライブラリのホームが再び表示されます。';

  @override
  String get homeUseLibraryConfirm => '破棄';

  @override
  String get homeAddTiles => 'タイルを追加';

  @override
  String get homeHiddenTiles => '非表示';

  @override
  String get homeTileOnHome => 'ホームにあり';

  @override
  String get homeTileHide => '非表示にする';

  @override
  String get homeTileShow => '表示する';

  @override
  String get homeTileMove => '移動とサイズ';

  @override
  String get homeMoveLeft => '左へ移動';

  @override
  String get homeMoveRight => '右へ移動';

  @override
  String get homeMoveUp => '上へ移動';

  @override
  String get homeMoveDown => '下へ移動';

  @override
  String get homeWider => '幅を広げる';

  @override
  String get homeNarrower => '幅を狭める';

  @override
  String get homeTaller => '高くする';

  @override
  String get homeShorter => '低くする';

  @override
  String get homeTileSettings => 'タイルの設定';

  @override
  String get homeSearchName => '名前';

  @override
  String get homeSearchQuery => '検索条件';

  @override
  String get homeSearchQueryHint => '単語、または キー = 値';

  @override
  String get homeGridHint => 'タイルをドラッグして移動、角をドラッグしてサイズを変更します。';

  @override
  String get homeColumnHint => 'タイルを長押ししてからドラッグすると移動できます。角をドラッグするとサイズを変更できます。';

  @override
  String get homeActionAdd => 'アクションを追加';

  @override
  String get homeActionAsk => '尋ねる';

  @override
  String get homeActionAskHint => 'ボタンを押したときに尋ねます';

  @override
  String get homeActionCaptureFolder => 'キャプチャ用フォルダ';

  @override
  String get homeActionDefaultFolder => '新しいノートの作成先';

  @override
  String get homeActionContext => 'コンテキスト';

  @override
  String get homeActionEdit => 'アクションを編集';

  @override
  String get homeActionFieldAdd => 'フィールドを追加';

  @override
  String get homeActionFieldKey => 'フロントマターのキー';

  @override
  String get homeActionFields => 'フィールド';

  @override
  String get homeActionFixed => '固定';

  @override
  String get homeActionFixedHint => 'テキスト、または {{date}}';

  @override
  String get homeActionFolder => 'フォルダ';

  @override
  String get homeActionIcon => 'アイコン';

  @override
  String get homeActionKind => '動作';

  @override
  String get homeActionKindOpenNote => 'ノートを開く';

  @override
  String get homeActionLabel => 'ラベル';

  @override
  String get homeActionNoNote => 'ノートが選ばれていません';

  @override
  String get homeActionNote => 'ノート';

  @override
  String get homeActionNoTemplate => 'なし：空のノート';

  @override
  String get homeActionNoteName => '名前';

  @override
  String get homeActionOpenAfter => '作成後に開く';

  @override
  String get homeActionProject => 'プロジェクト';

  @override
  String get homeActionTemplate => 'テンプレート';

  @override
  String homeActionMissing(String path) => '$path はもうライブラリにありません';

  @override
  String get flashcardsName => 'フラッシュカード';
  @override
  String get newFlashcardsTitle => '新しいフラッシュカード';
  @override
  String get newFlashcardsDefault => 'マイフラッシュカード';
  @override
  String get showFlashcardsTooltip => 'フラッシュカードを表示';
  @override
  String get flashcardsNoCategory => 'カテゴリなし';
  @override
  String flashcardsDueCount(int count) => '復習 $count';
  @override
  String flashcardsNewCount(int count) => '新規 $count';
  @override
  String flashcardsCardCount(int count) => '$count 枚';
  @override
  String flashcardsStudyCount(int count) => '学習 $count';
  @override
  String flashcardsStudyCards(int count) => '$count 枚を学習';
  @override
  String get flashcardsStudyDeck => 'このデッキを学習';
  @override
  String get flashcardsAddCard => 'カードを追加';
  @override
  String get flashcardsQuestion => '問題';
  @override
  String get flashcardsAnswer => '答え';
  @override
  String get flashcardsNextColumn => '次回';
  @override
  String get flashcardsDue => '期限';
  @override
  String get flashcardsNew => '新規';
  @override
  String flashcardsInDays(int count) => '$count 日後';
  @override
  String flashcardsInMonths(int count) => '$count か月後';
  @override
  String flashcardsInYears(int count) => '$count 年後';
  @override
  String get flashcardsRepeated => '重複';
  @override
  String get flashcardsRepeatedTip => 'このデッキには同じ問題が複数あります';
  @override
  String get flashcardsEmpty => 'まだカードがありません';
  @override
  String get flashcardsEditCard => 'カードを編集';
  @override
  String get highlightCardsAction => 'カードを作る';
  @override
  String get highlightCardsCommand => 'この本のハイライトからカードを作る…';
  @override
  String get highlightCardsTitle => 'ハイライトからのカード';
  @override
  String get highlightCardsCategory => 'デッキのカテゴリ';
  @override
  String get highlightCardsExisting => '既存のデッキ…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      '作成したカード: $made · 既にあった: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'そのノートはカードのデッキではありません';
  @override
  String get highlightCardsNone => 'カードにできるハイライトがありません';
  @override
  String get flashcardsSuspend => 'カードを保留する';
  @override
  String get flashcardsResume => 'カードを再開する';
  @override
  String get flashcardsBury => '明日まで見送る';
  @override
  String get flashcardsSuspended => '保留中';
  @override
  String get flashcardsBuried => '見送り中';
  @override
  String get flashcardsLeech => '苦手';
  @override
  String get flashcardsSentence => '文';
  @override
  String get flashcardsEditNote =>
      '問題が同じである限り、学習の進捗は保たれます。Niman はノート内でこのカードを書き換えます。';
  @override
  String flashcardsKindRows(int count) => '表の行 $count';
  @override
  String flashcardsKindLines(int count) => '「::」行 $count';
  @override
  String flashcardsKindClozes(int count) => '穴埋め $count';
  @override
  String get flashcardsEditMarkdown => 'Markdown として編集';
  @override
  String get flashcardsColumnsTitle => '問題と答えの列';
  @override
  String get flashcardsQuestionColumn => '問題の列';
  @override
  String get flashcardsAnswerColumn => '答えの列';
  @override
  String get flashcardsColumnsNone => 'このノートには3列以上の表がありません。';
  @override
  String get flashcardsResetAction => 'このデッキの学習をリセット';
  @override
  String get flashcardsResetTitle => '学習をリセットしますか？';
  @override
  String get flashcardsResetBody => 'デッキのすべてのカードが再び新規になります。ノートは変更されません。';
  @override
  String get flashcardsResetConfirm => 'リセット';
  @override
  String get commandNeedFlashcardNote => '開いているフラッシュカードのノートが必要です';

  @override
  String get flashcardsCardsLabel => 'カード';
  @override
  String get flashcardsShowAnswer => '答えを表示';
  @override
  String get flashcardsGradeAgain => 'もう一度';
  @override
  String get flashcardsGradeHard => '難しい';
  @override
  String get flashcardsGradeGood => '正解';
  @override
  String get flashcardsGradeEasy => '簡単';
  @override
  String get flashcardsToday => '今日';
  @override
  String get flashcardsTomorrow => '明日';
  @override
  String flashcardsReviewTitle(String deck) => '学習 · $deck';
  @override
  String flashcardsAgainCount(int count) => 'もう一度 $count';
  @override
  String get flashcardsDoneToday => '今日は完了';
  @override
  String flashcardsReviewedCount(int count) => '復習済み $count';
  @override
  String flashcardsMinutes(int count) => '$count 分';
  @override
  String flashcardsNextOn(String when) => '次回: $when';
  @override
  String get flashcardsNothingScheduled => '予定されたカードはありません';
  @override
  String get flashcardsNextDeck => '次のデッキ';
  @override
  String get flashcardsBackToDeck => 'デッキに戻る';
  @override
  String get flashcardsEndReview => '学習を終了';
  @override
  String get tabStudy => '学習';
  @override
  String get studyEmpty => 'デッキはまだありません';
  @override
  String get studyEmptyHint => 'type: flashcard のノートはカードのデッキです。';
  @override
  String get studyStatsTitle => '統計';
  @override
  String get studyStatsForecast => '今後14日間の復習予定';
  @override
  String get studyStatsReviewed => '過去14日間に最後に復習したカード';
  @override
  String studyStatsRetention(int percent) => '記憶率: $percent%';
  @override
  String studyStatsStreak(int days) => '連続日数: $days';
  @override
  String get studyStatsToday => '今日';
  @override
  String get statisticsWeek => '週';
  @override
  String get statisticsMonth => '月';
  @override
  String get statisticsYear => '年';
  @override
  String get statisticsTasks => '完了したタスク';
  @override
  String get statisticsJournal => '日記を書いた日';
  @override
  String get statisticsBooks => '読み終えた本';
  @override
  String get statisticsReading => '読書時間';
  @override
  String get statisticsStudy => '学習時間';
  @override
  String get statisticsCards => '復習したカード';
  @override
  String get statisticsWords => '書いた単語数';
  @override
  String get statisticsNotes => '作成したノート';
  @override
  String statisticsSince(String date) => '$date から';
  @override
  String statisticsHours(int hours) => '$hours 時間';
  @override
  String get statisticsFromFiles => 'タスク、日記を書いた日、読み終えた本は、ファイルにさかのぼれるかぎり数えています。';
  @override
  String get statisticsFromRecord => 'そのほかの数字は、記録をオンにした日から数えています。';
  @override
  String get statisticsNothing => 'この日は何もありません';
  @override
  String statisticsActiveDays(int days) => '活動した日: $days';
  @override
  String get statisticsLess => '少ない';
  @override
  String get statisticsMore => '多い';
  @override
  String get statisticsRecorded => '記録する内容';
  @override
  String get statisticsAskTitle => 'このライブラリでの活動を記録しますか？';
  @override
  String get statisticsAskBody =>
      'タスク、日記を書いた日、読み終えた本は、すでにファイルから数えています。次のものは、これから先の分だけ数えられます:';
  @override
  String get statisticsReadingHint => '1日あたりの分数（本、PDF、コミック）';
  @override
  String get statisticsStudyHint => '1日あたりの分数とカード数';
  @override
  String get statisticsWordsHint => '1日に書いた単語数と作成したノート数（すべてのノートの合計）';
  @override
  String get statisticsAskPrivacy =>
      '保存するのは1日ごとの合計だけで、ライブラリのフォルダーに置かれます'
      '。タイトルも本文も含みません。ライブラリと一緒に同期されます。共有ラ'
      'イブラリでは全員分の合計になり、名前は残りません。';
  @override
  String get statisticsRecord => '記録する';
  @override
  String get statisticsPrevious => '前の期間';
  @override
  String get statisticsNext => '次の期間';
  @override
  String get homeTileActivity => 'アクティビティ';
  @override
  String get statisticsThisWeek => '今週';
  @override
  String get studyStatsRecorded => '過去14日間に復習したカード';
  @override
  String get statisticsGoals => '目標';
  @override
  String get statisticsGoalsHint => '統計ページとアクティビティのタイルに表示されます。通知はありません';
  @override
  String get statisticsGoalBooks => '1年の冊数';
  @override
  String get statisticsGoalMinutes => '1日の読書時間(分)';
  @override
  String statisticsBooksIn(String year) => '$year年の本';
  @override
  String get statisticsReadToday => '今日の読書';
  @override
  String statisticsOf(String done, String goal) => '$goal中$done';
  @override
  String get statisticsGoalNeedsReading => '読書時間の記録が必要です';
  @override
  String get featureAboutStatistics => '完了したタスク、日記を書いた日、読み終えた本、そして許可した時間と単語数';
  @override
  String get featureOffStatistics => 'オフ: ページはなく、何も記録しません。記録済みのものは残ります';
  @override
  String get settingsWordsStatistics => '活動, 記録, 読書時間, 単語, プライバシー';
  @override
  String get settingsNewCardsPerDay => '1 日の新規カード数';
  @override
  String get settingsNewCardsPerDayHint => 'デッキごと。0 で新規カードを表示しません。';
  @override
  String get settingsSuspendLeeches => '苦手カードを保留する';
  @override
  String settingsSuspendLeechesHint(int lapses) => '$lapses 回忘れたカードは出てこなくなります。';
  @override
  String get settingsStudyStartOver => '最初からやり直す';
  @override
  String get settingsResetAllReviews => 'すべての学習をリセット';
  @override
  String get resetAllReviewsTitle => 'すべての学習をリセットしますか？';
  @override
  String get resetAllReviewsBody => 'すべてのデッキのすべてのカードが新規に戻ります。ノートは変更されません。';
  @override
  String get makeFlashcardsTitle => 'フラッシュカードにする';
  @override
  String get makeFlashcardsDeck => 'デッキ';
  @override
  String get makeFlashcardsDeckHint => 'カテゴリは / で区切ります。空欄: カテゴリなし。';
  @override
  String get makeFlashcardsWrites => 'frontmatter に書き込まれます';
  @override
  String makeFlashcardsAction(int count) => '$count 枚のカードを作成';
  @override
  String get makeFlashcardsNone => 'このノートには、カードにできる表、:: の行、ハイライトがありません。';
  @override
  String get commandNeedPlainNote => '種類のない開いているノートが必要です';
  @override
  String get commandNeedEditorOpen => 'エディターで開いているノートが必要です';
  @override
  String get studyNothingToday => '今日の学習はありません';
  @override
  String get featureNameKanban => 'かんばんボード';
  @override
  String get newKanbanHere => 'ここに新しいかんばんボード';
  @override
  String get newKanbanTitle => '新しいかんばんボード';
  @override
  String get newKanbanDefault => 'マイボード';
  @override
  String get featureNameWhiteboards => 'ホワイトボード';
  @override
  String get featureAboutWhiteboards => 'カードと矢印の自由な面';
  @override
  String get featureNameProjects => 'プロジェクト';
  @override
  String get featureAboutProjects => '小説などの作品と、その専用のノート';
  @override
  String get novelType => '小説';
  @override
  String get novelManuscript => '原稿';
  @override
  String get novelScenes => 'シーン一覧';
  @override
  String get novelCharacters => '登場人物一覧';
  @override
  String get novelWorld => '世界';
  @override
  String get novelScene => 'シーン';
  @override
  String get novelCharacter => '登場人物';
  @override
  String get novelPlace => '場所';
  @override
  String get novelEvent => '出来事';
  @override
  String get newProjectTitle => '新しいプロジェクト';
  @override
  String get projectMakeFolder => 'このフォルダーをプロジェクトにする';
  @override
  String get projectFolderTaken => '同じ名前のものがすでにあります';
  @override
  String get projectTypeEmpty => '空';
  @override
  String get projectTypeEmptyAbout => 'プロジェクトのノートだけ';
  @override
  String get projectTypeNovelAbout => 'シーン、登場人物、場所、出来事、原稿';
  @override
  String get courseType => '講座';
  @override
  String get projectTypeCourseAbout => '授業、課題、テーマ、教材';
  @override
  String get researchType => '研究';
  @override
  String get projectTypeResearchAbout => '問い、資料、実験、草稿';
  @override
  String get thesisType => '論文';
  @override
  String get projectTypeThesisAbout => '問い、資料、実験、原稿';
  @override
  String get softwareType => 'ソフトウェア';
  @override
  String get projectTypeSoftwareAbout => '決定、バージョン、作業、問題';
  @override
  String get softwareBody => 'このプログラムは何を、誰のためにするのか。';
  @override
  String get softwareDecision => '決定';
  @override
  String get softwareDecisions => '決定一覧';
  @override
  String get softwareVersions => 'バージョン一覧';
  @override
  String get softwareWork => '作業';
  @override
  String get softwareWorks => '作業一覧';
  @override
  String get softwareProblem => '問題';
  @override
  String get softwareProblems => '問題一覧';
  @override
  String get softwareTaken => '決定日';
  @override
  String get softwareWhy => '理由';
  @override
  String get softwareProposed => '提案';
  @override
  String get softwareInForce => '有効';
  @override
  String get softwareSuperseded => '廃止';
  @override
  String get softwareReplaces => '置き換える決定';
  @override
  String get softwareReleaseDay => '公開日';
  @override
  String get softwarePlanned => '予定';
  @override
  String get softwareReleased => '公開済み';
  @override
  String get softwareSeverity => '深刻さ';
  @override
  String get softwareSevere => '重大';
  @override
  String get softwareMedium => '中程度';
  @override
  String get softwareMinor => '軽微';
  @override
  String get softwareOpen => '未解決';
  @override
  String get softwareSolved => '解決済み';
  @override
  String get softwareRejected => '採らなかった案';
  @override
  String get softwareNews => '新しい点';
  @override
  String get softwareRepeat => '再現の手順';
  @override
  String get softwareCause => '原因';
  @override
  String get softwareOpenProblems => '未解決の問題';
  @override
  String get softwareDecided => '有効な決定';
  @override
  String get softwareUnexplained => '理由のない決定';
  @override
  String get researchBody => '何を、なぜ知りたいのか。';
  @override
  String get researchQuestions => '問い一覧';
  @override
  String get researchSource => '資料';
  @override
  String get researchSources => '資料一覧';
  @override
  String get researchExperiment => '実験';
  @override
  String get researchExperiments => '実験一覧';
  @override
  String get researchDraft => '草稿';
  @override
  String get researchDrafts => '草稿一覧';
  @override
  String get researchOpen => '未解決';
  @override
  String get researchPartly => '一部';
  @override
  String get researchSettled => '解決済み';
  @override
  String get researchAnswer => 'これまでの答え';
  @override
  String get researchAgainst => '反する問い';
  @override
  String get researchToRead => '未読';
  @override
  String get researchRead => '読了';
  @override
  String get researchStart => '開始';
  @override
  String get researchEnd => '終了';
  @override
  String get researchToPrepare => '準備前';
  @override
  String get researchConcluded => '完了';
  @override
  String get researchResult => '結果';
  @override
  String get researchCited => '引用した資料';
  @override
  String get researchToWrite => '執筆前';
  @override
  String get researchWriting => '執筆中';
  @override
  String get researchRevising => '推敲中';
  @override
  String get researchFinished => '完成';
  @override
  String get researchMethod => '方法';
  @override
  String get researchObservations => '観察';
  @override
  String get researchUnderWay => '進行中の実験';
  @override
  String get researchOpposing => '反対する資料';
  @override
  String get researchUnasked => '問いのない実験';
  @override
  String get courseBody => 'この講座の内容。';
  @override
  String get courseProgress => '進み具合';
  @override
  String get courseNext => '次の課題';
  @override
  String get courseReview => '復習するもの';
  @override
  String get courseLesson => '授業';
  @override
  String get courseLessons => '授業一覧';
  @override
  String get courseAssignment => '課題';
  @override
  String get courseAssignments => '課題一覧';
  @override
  String get courseTopic => 'テーマ';
  @override
  String get courseTopics => 'テーマ一覧';
  @override
  String get courseMaterial => '教材';
  @override
  String get courseMaterials => '教材一覧';
  @override
  String get courseDue => '期限';
  @override
  String get courseToAttend => '受講前';
  @override
  String get courseAttended => '受講済み';
  @override
  String get courseReviewed => '復習済み';
  @override
  String get courseDoing => '進行中';
  @override
  String get courseHandedIn => '提出済み';
  @override
  String get courseGrade => '成績';
  @override
  String get courseUnderstood => '理解';
  @override
  String get courseNo => 'いいえ';
  @override
  String get coursePartly => '一部';
  @override
  String get courseYes => 'はい';
  @override
  String get courseNeeds => '先に必要';
  @override
  String get projectTypeOwnAbout => '自分のテンプレートから';
  @override
  String get projectWillCreate => '作成されるもの';
  @override
  String projectWordsOf(int words, int goal) => '$words / $goal 語';
  @override
  String get projectsEmpty => 'プロジェクトはまだありません';
  @override
  String get projectsEmptyHint => 'プロジェクトは一つの作品のノートをまとめます。小説なら、そのシーン、登場人物、場所です';
  @override
  String get projectsFolderTitle => 'プロジェクトのフォルダー';
  @override
  String get projectsFolderSubtitle => '新しいプロジェクト';
  @override
  String sheetNoTemplate(String kind) => 'プロジェクトの種類に「$kind」のテンプレートがありません';
  @override
  String get sheetBrokenTemplate => 'この種類のノートの項目をテンプレートから読み取れません';
  @override
  String get sheetOpenTemplate => 'テンプレートを開く';
  @override
  String get manuscriptColumns => '列';
  @override
  String get manuscriptList => '一覧';
  @override
  String get manuscriptOrder => '並べ替え';
  @override
  String get manuscriptGroup => 'グループ化';
  @override
  String get manuscriptNoGroup => 'グループなし';
  @override
  String get manuscriptChapter => '章';
  @override
  String get manuscriptWords => '語数';
  @override
  String get manuscriptAddChapter => '章を追加';
  @override
  String get manuscriptChapterHint => '章の題名';
  @override
  String get manuscriptDeleteChapter => '章を削除';
  @override
  String get manuscriptTakeOut => '本から外す';
  @override
  String get manuscriptNotPlaced => '未配置';
  @override
  String get manuscriptNotPlacedAbout => 'どの章にも入っていないプロジェクトのノート';
  @override
  String get showManuscriptTooltip => '原稿を表示';
  @override
  String get whiteboardFromProject => 'プロジェクトから';
  @override
  String get whiteboardOnlyAbsent => 'ここにないものだけ';
  @override
  String get whiteboardTurnInto => '変換';
  @override
  String get whiteboardPlainNote => '通常のノート';
  @override
  String get whiteboardLayOutScenes => '章ごとに並べる';
  @override
  String get overviewLast => 'ここから続ける';
  @override
  String get overviewChecks => '整理が必要';
  @override
  String get overviewCustomise => 'カスタマイズ';
  @override
  String get overviewAddPanel => 'パネルを追加';
  @override
  String get overviewFromNotes => 'プロジェクトのノートから';
  @override
  String get overviewFromScratch => '一から作る';
  @override
  String get overviewOwnView => '自分のビュー';
  @override
  String get overviewOwnText => 'テキスト';
  @override
  String get overviewPresent => 'すでにあります';
  @override
  String get overviewStandard => '標準に戻す';
  @override
  String get overviewHalf => '半分の幅';
  @override
  String get overviewFull => '全幅';
  @override
  String get viewEdit => 'ビューを編集';
  @override
  String get viewInsert => 'ノートのビュー';
  @override
  String get viewHow => '表示のしかた';
  @override
  String get viewParts => '用意された部品';
  @override
  String get viewCounts => '件数';
  @override
  String get viewHintTable => 'ノートごとに 1 行、プロパティごとに 1 列';
  @override
  String get viewHintCards => 'ノートごとに 1 枚のカード。画像があれば表示';
  @override
  String get viewHintColumns => 'ボード：カードを別の列に移すと、そのノートが変わります';
  @override
  String get viewHintCounts => 'それぞれの値を持つノートの数';
  @override
  String get viewHintProgress => '目標に対する、書いた語数';
  @override
  String get viewHintProjects => 'その一部になっているプロジェクト';
  @override
  String get viewHintChapters => '章とその語数';
  @override
  String get viewHintTimeline => '起こることを、起こる順に';
  @override
  String get viewHintChecks => 'まだ片づいていないこと';
  @override
  String get viewWhich => 'どのノート';
  @override
  String get viewWhichHint => '1 つ以上の種類。選ばなければすべての種類のノート';
  @override
  String get viewAddCondition => '条件を追加';
  @override
  String get viewIs => 'が次と同じ';
  @override
  String get viewIsNot => 'が次と違う';
  @override
  String get viewHas => 'がある';
  @override
  String get viewLacks => 'がない';
  @override
  String get viewRest => 'ほかに検索する言葉';
  @override
  String get viewRestHint => '検索ボックスと同じ書き方：#tag、modified:2026-11、rating:>=4';
  @override
  String get viewWhere => '探す場所';
  @override
  String get viewHere => 'このプロジェクト';
  @override
  String get viewEverywhere => 'ライブラリ全体';
  @override
  String get viewSees => '各ノートの何を表示するか';
  @override
  String get viewSeesHint => 'この順に表示。ドラッグで移動';
  @override
  String get viewOrder => 'グループと並び順';
  @override
  String get viewNoGroup => 'グループなし';
  @override
  String get viewNoSort => '検索で見つかった順';
  @override
  String get viewMost => '最大';
  @override
  String get viewGroupHint => '値ごとに 1 つの見出し、列、または件数';
  @override
  String get viewShowText => 'ノート内のテキストを表示';
  @override
  String get viewFix => 'エディターで直す';
  @override
  String get formatPanelNoView => 'ライブラリの外には表示するノートがありません';
  @override
  String get viewNoProject => 'このノートはどのプロジェクトにも入っていません。';
  @override
  String get projectTypesTitle => 'プロジェクトの種類';
  @override
  String get projectTypesAbout => 'すでに書いたノートは書き換えません。ここで外したプロパティはノートに残ります。';
  @override
  String get projectOverview => '概要';
  @override
  String get typeOverviewAbout =>
      'このタイプの新しいプロジェクトはこれらのパネルで始まります。既存のプロジェクトは変わりません。';
  @override
  String get typeOverviewNotesOf => '表示に使うプロジェクト';
  @override
  String get kindNewAbout => 'ノートの種類には、シーンの状態のように独自のプロパティがあります。後で追加します。';
  @override
  String get kindOne => '一つの呼び名';
  @override
  String get kindOneHint => '作成ボタンの名前になります。';
  @override
  String get kindMany => 'まとめた呼び名';
  @override
  String get kindManyHint => 'フォルダーとパネルの名前になります。';
  @override
  String get kindInOverview => '概要に表示する';
  @override
  String get kindInOverviewHint => 'このタイプの新しいプロジェクトにパネルを置きます。';
  @override
  String get kindInProjects => '既存のプロジェクトにも追加';
  @override
  String get kindInProjectsHint => 'パネルは概要の最後に入ります。';
  @override
  String get fieldNameHint => 'ノートのシートに表示される名前です。';
  @override
  String get fieldTextHint => '書いたとおりの短い文。';
  @override
  String get fieldNumberHint => '比較や並べ替えに使う数。';
  @override
  String get fieldDateHint => 'カレンダーの日付。';
  @override
  String get fieldStoryDateHint => '物語の中の日付。物語の暦を使います。';
  @override
  String get fieldBooleanHint => 'はい・いいえのチェックボックス。';
  @override
  String get fieldPictureHint => 'ライブラリの画像。シートに表示されます。';
  @override
  String get fieldFileHint => 'ライブラリのファイル。シートから開きます。';
  @override
  String get fieldChoiceHint => '状態、役割、優先度などに。値がいつも同じなので、数えたり列に分けたりできます。';
  @override
  String get fieldLinkHint => '別のノート。タップで開きます。';
  @override
  String get fieldLinksHint => '複数のノート。それぞれタップで開きます。';
  @override
  String get fieldChoicesHint => '列と集計はこの順番になります。';
  @override
  String get fieldChoiceAdd => '値を追加';
  @override
  String get fieldListHint => 'ノートの一覧で、タイトルの横に。';
  @override
  String get fieldTimelineHint => 'その日のカードに。日付が必要です。';
  @override
  String get fieldWhiteboardHint => 'ノートがホワイトボードにあるとき、タイトルの下に。';
  @override
  String get fieldSheetHint => 'ノートのシートには常に表示されます。';
  @override
  String get fieldExample => 'ノートでの見え方';
  @override
  String get fieldWritten => 'ノートでの書き方';
  @override
  String get typeIntro => 'プロジェクトのタイプとは？';
  @override
  String get typeIntroOverview => '新しいプロジェクトを開いたときのパネル。';
  @override
  String get typeIntroKinds => 'ノートの種類';
  @override
  String get typeIntroKindsHint => 'シーン、登場人物、場所など、必要なもの。';
  @override
  String get typeIntroFieldsHint => 'それぞれについて何を記録し、どこに表示するか。';
  @override
  String get guideOpen => 'ガイドを開く';
  @override
  String get projectKindAdd => 'ノートの種類を追加';
  @override
  String get projectTypeNews => 'アプリの種類の新しい項目';
  @override
  String get projectTypeNewsAbout => 'この種類はコピーです。チェックした項目だけが追加され、ほかは変わりません。';
  @override
  String get fieldStoryDate => '物語の日付';
  @override
  String get fieldPicture => '画像';
  @override
  String get fieldFile => 'ファイル';
  @override
  String get fileFromDevice => 'この端末から…';
  @override
  String get fieldChoice => '選択肢';
  @override
  String get fieldLink => 'ノートへのリンク';
  @override
  String get fieldLinks => '複数のノートへのリンク';
  @override
  String get fieldChoices => '値（1行に1つ）';
  @override
  String get fieldLinkAny => 'すべてのノート';
  @override
  String get fieldShownIn => '表示する場所';
  @override
  String get fieldRenameNotes => 'ノートの中でも名前を変えますか？';
  @override
  String get projectPartOf => '所属するプロジェクト';
  @override
  String get overviewMisplaced => '自分自身、または存在しないプロジェクトに属しています';
  @override
  String get overviewLoose => '章に入っていないノート';
  @override
  String get overviewAlone => 'シーンに登場しない人物';
  @override
  String get manuscriptSceneTitles => 'ノートの見出し';
  @override
  String get manuscriptGone => 'なくなったノート';
  @override
  String get storyRealCalendar => '実際の暦';
  @override
  String get storyNewCalendar => '新しい暦';
  @override
  String get storyMainCalendar => '主な暦';
  @override
  String get storyMakeMain => '主な暦にする';
  @override
  String get storyOtherCalendar => '日付を読み書きするための別の暦です。ノートには主な暦の日付が残ります。';
  @override
  String get storyMonths => '月';
  @override
  String get storyAddMonth => '月を追加';
  @override
  String get storyMonthBroken => '日数がありません';
  @override
  String get storyDays => '日数';
  @override
  String get storyLeapDays => 'うるう日';
  @override
  String get storyLeapEvery => '何年ごと';
  @override
  String get storyWeek => '曜日';
  @override
  String get storyEra => '年の後ろ';
  @override
  String get storyEraBefore => '元年より前';
  @override
  String get storyFirstDay => '最初の日にあたる日';
  @override
  String get storySharedDay => '共通の日を指定';
  @override
  String get storySameDays => '両方の暦での同じ日';
  @override
  String get storyTime => '時刻';
  @override
  String get storyOutside => '暦にない日付';
  @override
  String get storyDatesMoved => '次の日付は別の日を指すことになります';
  @override
  String get storyDatesLeave => '日付をそのままにする';
  @override
  String get storyDatesMove => '日付を移す';
  @override
  String get timelineTitle => 'タイムライン';
  @override
  String get timelineChronology => '時系列';
  @override
  String get timelinePlot => '語りの順';
  @override
  String get timelineCompact => '詰めて表示';
  @override
  String get timelineToScale => '実際の間隔';
  @override
  String get timelineOutOfOrder => '時系列から外れたシーン';
  @override
  String get timelineNoDate => '日付なし';
  @override
  String get timelineAbout => 'ノートに日付を付けると、起こる順にここに並びます。';
  @override
  String get timelineChanged => '実行できませんでした。ノートが変更されています。もう一度お試しください。';
  @override
  String get timelineBoth => '時系列と語りの順';
  @override
  String get timelinePresent => '居合わせる';
  @override
  String get timelineTwice => '同時に二つのシーンにいる';
  @override
  String get timelineSetTime => '時刻を設定';
  @override
  String get timelineRows => '行…';
  @override
  String get timelineAllRows => 'すべて';
  @override
  String get novelUntil => '終わりの日';
  @override
  String get novelWhen => 'いつ';
  @override
  String get novelPov => '視点';
  @override
  String get novelStatus => '状態';
  @override
  String get novelPortrait => '肖像';
  @override
  String get novelRole => '役割';
  @override
  String get novelAge => '年齢';
  @override
  String get novelBorn => '生まれ';
  @override
  String get novelHome => '住まい';
  @override
  String get novelWants => '望み';
  @override
  String get novelFears => '恐れ';
  @override
  String get novelTies => '関係';
  @override
  String get novelPicture => '画像';
  @override
  String get novelIdea => 'アイデア';
  @override
  String get novelDraft => '下書き';
  @override
  String get novelRevision => '推敲';
  @override
  String get novelDone => '完成';
  @override
  String get novelProtagonist => '主人公';
  @override
  String get novelAlly => '味方';
  @override
  String get novelAntagonist => '敵対者';
  @override
  String get novelSpeaks => '話し方';
  @override
  String get novelChanges => '何が変わるか';
  @override
  String templateProblemFieldEmpty(String name) =>
      '「$name」 の下に設定が必要です。例: label: 名前';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      '不明な項目の種類 「$name」。使える種類: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      '不明な設定 「$name」。使える設定: $settings';
  @override
  String get templateProblemFieldChoice => 'choice: にはリストが必要です。例: [a, b]';
  @override
  String get newWhiteboardHere => 'ここに新しいホワイトボード';
  @override
  String get newWhiteboardTitle => '新しいホワイトボード';
  @override
  String get newWhiteboardDefault => 'マイホワイトボード';
  @override
  String get whiteboardChangedSize => 'サイズを変更';
  @override
  String get whiteboardChangedText => 'テキストを変更';
  @override
  String get whiteboardChangedColor => '色を変更';
  @override
  String get whiteboardChangedName => '名前を変更';
  @override
  String get whiteboardChangedFile => '別のファイル';
  @override
  String get whiteboardChangedPart => 'ファイルの別の部分';
  @override
  String get whiteboardChangedAddress => '別のアドレス';
  @override
  String get whiteboardChangedBackground => '背景を変更';
  @override
  String get whiteboardChangedKind => '別の種類のカード';
  @override
  String get whiteboardChangedOther => 'その他の詳細を変更';
  @override
  String get whiteboardChangedLabel => 'ラベルを変更';
  @override
  String get whiteboardChangedCards => '別のカードの間';
  @override
  String get whiteboardChangedEnds => '辺または端を変更';
  @override
  String get whiteboardEmpty => 'このホワイトボードは空です。';
  @override
  String get whiteboardUnreadable => 'このホワイトボードを読み込めませんでした。';
  @override
  String whiteboardKeptTwice(String name) =>
      '「$name」: テキストが2か所で変更されました。両方を並べて残しています。';
  @override
  String get whiteboardChangedOnDisk =>
      '別のプログラムがこのホワイトボードを変更しました。そのバージョンは履歴に残っています。';
  @override
  String get whiteboardSaveFailed => 'このホワイトボードを保存できませんでした。Nimanがもう一度試します。';
  @override
  String get whiteboardGone => 'このホワイトボードはディスク上にありません。内容はここに残っています。';
  @override
  String get whiteboardSaveAgain => 'もう一度保存';
  @override
  String get whiteboardAddText => 'テキストカードを追加';
  @override
  String get whiteboardFit => '画面に合わせる';
  @override
  String get whiteboardCards => 'カード';
  @override
  String get whiteboardArrows => '矢印';
  @override
  String get whiteboardTurnUndoNotice => 'カードはテキストに戻りました。ノートはライブラリに残ります。';
  @override
  String get whiteboardIdTwice => '変更されませんでした。ファイル内の別のカードまたは矢印が同じ ID を持っています。';
  @override
  String get whiteboardOutsideGroups => 'グループの外';
  @override
  String get whiteboardNoteMissing => 'ノートが見つかりません';
  @override
  String get whiteboardLookFor => '探す';
  @override
  String whiteboardInGroup(String group) => 'グループ: $group';
  @override
  String whiteboardArrowTo(String names) => '矢印の先: $names';
  @override
  String whiteboardArrowFrom(String names) => '矢印の元: $names';
  @override
  String whiteboardArrowBoth(String names) => '双方向の矢印: $names';
  @override
  String whiteboardArrowLine(String names) => '線でつながる先: $names';
  @override
  String get whiteboardConnectCard => '別のカードとつなぐ';
  @override
  String get whiteboardMoveToGroup => '別のグループへ移動';
  @override
  String get whiteboardAddToGroup => 'ここにカードを追加';
  @override
  String get whiteboardAddHere => '画面の中央に追加';
  @override
  String get whiteboardAddLibraryNote => 'ライブラリのノートまたはファイル';
  @override
  String get whiteboardAddSystemFile => '画像またはファイル';
  @override
  String get whiteboardAddFromLibrary => 'ノートまたはファイルを追加';
  @override
  String get whiteboardFindFile => 'ノートとファイルを検索';
  @override
  String get whiteboardAlreadyHere => 'すでにこのホワイトボードにあります';
  @override
  String get whiteboardEditText => 'テキストを編集';
  @override
  String get whiteboardFileMissing => 'ファイルが見つかりません';
  @override
  String get whiteboardKindText => 'テキスト';
  @override
  String get whiteboardKindNote => 'ノート';
  @override
  String get whiteboardKindPicture => '画像';
  @override
  String get whiteboardKindBook => '本';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'コミック';
  @override
  String get whiteboardKindAudio => '音声';
  @override
  String get whiteboardKindVideo => '動画';
  @override
  String get whiteboardKindWhiteboard => 'ホワイトボード';
  @override
  String get whiteboardKindFile => 'ファイル';
  @override
  String get whiteboardKindPage => 'ウェブページ';
  @override
  String get whiteboardKindGroup => 'グループ';
  @override
  String get whiteboardKindOther => 'カード';
  @override
  String get whiteboardEmptyText => '空のテキスト';
  @override
  String get whiteboardUnnamedGroup => '名前のないグループ';
  @override
  String get whiteboardOpenAddressTitle => '別のアプリで開きますか？';
  @override
  String get whiteboardOpenAddressBody => 'このアドレスはウェブページではありません。別のアプリで開きます:';
  @override
  String get whiteboardConnectPrompt => '矢印の先のカードをタップ';
  @override
  String get whiteboardAddCard => '追加';
  @override
  String get whiteboardGroupName => 'グループの名前';
  @override
  String get whiteboardArrowLabel => '矢印のラベル';
  @override
  String whiteboardArrowFromTo(String from, String to) => '「$from」から「$to」への矢印';
  @override
  String get whiteboardArrowHeadStart => '始点に矢じり';
  @override
  String get whiteboardArrowHeadEnd => '終点に矢じり';
  @override
  String get whiteboardConnect => 'つなぐ';
  @override
  String whiteboardConnectFrom(String name) => '「$name」から';
  @override
  String get whiteboardBringToFront => '最前面へ移動';
  @override
  String get whiteboardSendToBack => '最背面へ移動';
  @override
  String get whiteboardTurnIntoNote => 'ノートに変換';
  @override
  String get whiteboardCopyCards => 'カードをコピー';
  @override
  String get whiteboardPaste => '貼り付け';
  @override
  String get whiteboardColorCyan => 'シアン';
  @override
  String get whiteboardChooseText => 'テキストを選択';
  @override
  String whiteboardTextsTwice(int count) => '二重に残したテキスト: $count';
  @override
  String whiteboardChosen(int count) => '選択中: $count';
  @override
  String get whiteboardFirstText => '1つ目のテキスト';
  @override
  String get whiteboardSecondText => '2つ目のテキスト';
  @override
  String get whiteboardMergedAlready => '統合済み';
  @override
  String get whiteboardFromElsewhere => 'ほかの場所から';
  @override
  String get whiteboardExportPdf => 'PDF に書き出す';
  @override
  String get whiteboardZoomTo100 => '100%にズーム';
  @override
  String get whiteboardNameNewNote => 'ノートの名前';
  @override
  String get whiteboardWebAddress => 'ページのアドレス';
  @override
  String get whiteboardSelectionLabel => '選択中の項目';
  @override
  String get kanbanColumnTodo => '未着手';
  @override
  String get kanbanColumnDoing => '進行中';
  @override
  String get kanbanColumnDone => '完了';
  @override
  String get showKanbanTooltip => 'ボードを表示';
  @override
  String get kanbanAddCard => 'カードを追加';
  @override
  String get kanbanAddColumn => '列を追加';
  @override
  String get kanbanCardHint => 'カードのタイトル';
  @override
  String get kanbanColumnHint => '列の名前';
  @override
  String get kanbanCardActions => 'カードの操作';
  @override
  String get kanbanColumnActions => '列の操作';
  @override
  String get kanbanDeleteColumn => '列を削除';
  @override
  String get kanbanMoveLeft => '左へ移動';
  @override
  String get kanbanMoveRight => '右へ移動';
  @override
  String get kanbanMoveUp => '上へ移動';
  @override
  String get kanbanMoveDown => '下へ移動';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'カード $position/$total、列「$column」';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      '「$column」へ移動しました、$position/$total 番目';
  @override
  String get kanbanMoveTo => '移動先…';
  @override
  String get kanbanLongPressHint => 'カードを長押しすると移動できます';
  @override
  String get kanbanEmptyColumn => 'この列にカードはありません';
  @override
  String get kanbanEditCard => 'カードを編集';
  @override
  String get kanbanSetLimit => 'カード数の上限を設定…';
  @override
  String get kanbanClearLimit => '上限を解除';
  @override
  String get kanbanLimitHint => '列のカード数の上限';
  @override
  String get kanbanCollapseColumn => '列を折りたたむ';
  @override
  String get kanbanExpandColumn => '列を展開';
  @override
  String get kanbanUnsorted => '列なし';
  @override
  String get kanbanQueryNoColumns =>
      'ボードの列を決めるには、frontmatter に columns: のリストを追加してください。';
  @override
  String kanbanQueryEmpty(String tag) => '#$tag のタグが付いたノートはまだありません';
  @override
  String taskLinkOpenTooltip(String path) => '$path を開く';
  @override
  String get tasksForNoteTitle => 'このノートのタスク';
  @override
  String get tasksForNoteEmpty => 'このノートにリンクしているタスクはありません';
  @override
  String get tasksForNoteNew => '新しいタスク';
  @override
  String get tasksForNoteNewHere => 'このノートの新しいタスク';
  @override
  String get moveToTasks => 'タスクに移動';
  @override
  String get moveToTasksConfirm => '移動';
  @override
  String get movedToTasksOne => 'タスクに移動しました';
  @override
  String movedToTasks(int n) => '$n 件をタスクに移動しました';
  @override
  String get moveToTasksHasSubItems => 'サブ項目があります — 先にそちらを移動してください';
  @override
  String get moveToTasksNeedsItem => 'チェックボックスの項目にカーソルを置いてください';
  @override
  String get moveToTasksSubtitle => 'チェックボックスの項目をタスクにして、ノートから取り除きます';
  @override
  String get todoBlockTitle => 'タスク';
  @override
  String get todoBlockLinkedHere => 'このノートにリンク';
  @override
  String todoBlockLinkedTo(String note) => '$note にリンク';
  @override
  String todoBlockProject(String name) => 'プロジェクト $name';
  @override
  String todoBlockContext(String name) => 'コンテキスト $name';
  @override
  String todoBlockTag(String name) => 'タグ $name';
  @override
  String viewNot(String what) => '$what 以外';
  @override
  String viewWith(String what) => '$what あり';
  @override
  String viewWithout(String what) => '$what なし';
  @override
  String get todoBlockDueOverdue => '期限切れ';
  @override
  String get todoBlockDueToday => '今日が期限';
  @override
  String todoBlockDueWithin(int days) => '$days 日以内が期限';
  @override
  String todoBlockDueOn(String date) => '期限 $date';
  @override
  String todoBlockDueBetween(String from, String to) => '期限 $from から $to';
  @override
  String todoBlockPriority(String range) => '優先度 $range';
  @override
  String get todoBlockDoneOnly => '完了';
  @override
  String get todoBlockOpenAndDone => '未完了と完了';
  @override
  String get todoBlockSortPriority => '優先度順';
  @override
  String get todoBlockSortFile => 'ファイルの順';
  @override
  String todoBlockUnknownKey(String key) => '不明なキー $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      '不明なキー $key — $suggestion のことですか？';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      '$key の “$value” を読み取れません。使える値: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key には値が必要です';
  @override
  String get todoBlockNoColon => '“キー: 値” の形式で書いてください';
  @override
  String todoBlockRepeatedKey(String key) => '$key が 2 回指定されています';
  @override
  String todoBlockLine(int n) => 'ブロックの $n 行目';
  @override
  String todoBlockNoNote(String name) => '$name に一致するノートがありません';
  @override
  String todoBlockSeveralNotes(String name) => '$name に一致するノートが複数あります';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? '毎日' : '$n日ごと';
  @override
  String recurWeeks(int n) => n == 1 ? '毎週' : '$n週間ごと';
  @override
  String recurMonths(int n) => n == 1 ? '毎月' : '$nか月ごと';
  @override
  String recurYears(int n) => n == 1 ? '毎年' : '$n年ごと';
  @override
  String recurBusinessDays(int n) => n == 1 ? '平日' : '$n営業日ごと';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule（$days）';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['第1', '第2', '第3', '第4', '最終'][i];
    return '$rule $ord${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule（期限日から）';
  @override
  String get todoRepeat => '繰り返し';
  @override
  String get todoRepeatNever => 'なし';
  @override
  String get todoRepeatCustom => 'カスタム…';
  @override
  String get recurEvery => '間隔';
  @override
  String get recurUnitDays => '日';
  @override
  String get recurUnitWeeks => '週';
  @override
  String get recurUnitMonths => 'か月';
  @override
  String get recurUnitYears => '年';
  @override
  String get recurFromDueDate => '期限日から';
  @override
  String get recurFromCompletion => '完了日から';

  @override
  String get settingsSectionDictionaries => '辞書';

  @override
  String get dictionariesIntro =>
      '意味は、このデバイスに保存された辞書（言語ごとに1つ）で調べます。検索がネットワークに出ることはありません。';

  @override
  String get dictionariesInstalled => 'インストール済み';

  @override
  String get dictionariesDownload => '辞書をダウンロード';

  @override
  String get dictionariesSearchHint => '言語を検索';

  @override
  String get dictionariesNoneInstalled => 'インストールされた辞書はまだありません。';

  @override
  String get dictionariesUnavailable => 'ダウンロードできる辞書はまだありません。';

  @override
  String get dictionariesNoMatch => '検索に一致する言語はありません。';

  @override
  String get dictionariesAllInstalled => '利用できる辞書はすべてインストール済みです。';

  @override
  String dictionaryDefinitions(String language) => '定義: $language';

  @override
  String dictionaryServes(String languages) => '対象: $languages';

  @override
  String dictionaryDeleteTitle(String language) => '$languageの辞書を削除しますか？';

  @override
  String dictionaryDeleteBody(String size) => '$sizeが空きます。もう一度ダウンロードできます。';

  @override
  String get dictionaryUnpacking => '展開中…';

  @override
  String dictionaryIndexing(int percent) => 'インデックスを作成中… $percent%';

  @override
  String dictionaryUnusable(String reason) => '使用できません: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      '$languageの辞書を削除できませんでした: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'PDFの言語';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDFは自身の言語を示さないため、意味パネルで変更するまで、ライブラリの最初のスペルチェック言語を使います。選択はそのファイルごとに保存されま'
      'す。';

  @override
  String get dictionaryNotice =>
      '辞書はライブラリではなく、アプリのデータフォルダーに保存されます。同期されず、ノートでもありません。辞書のインデックスは、削除されても自動で再'
      '構築されます。';

  @override
  String get dictionaryLicense =>
      'テキストは Wiktionary（CC BY-SA 4.0 と GFDL）から、wiktextract で抽出したものです。';

  @override
  String dictionaryIndexFailed(String reason) => 'インデックスを作成できませんでした: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => '辞書で調べる';

  @override
  String get lookUpSelectWord => '調べたい単語を選択してください';

  @override
  String get lookUpCopy => '定義をコピー';

  @override
  String get lookUpAnnotate => '定義で注釈を付ける';

  @override
  String get lookUpLanguageTitle => '調べる言語';

  @override
  String get lookUpBack => '前の検索に戻る';

  @override
  String lookUpFromForm(String form) => '「$form」から';

  @override
  String lookUpFromFormTags(String form, String tags) => '「$form」($tags)から';

  @override
  String lookUpFormOf(String tags, String lemma) => '「$lemma」の$tags';

  @override
  String lookUpFormOfPlain(String lemma) => '「$lemma」の変化形';

  @override
  String get lookUpForms => '変化形';

  @override
  String lookUpAlsoSpelled(String spelling) => '別の表記:「$spelling」';

  @override
  String get lookUpDefinitionEnglish => '英語の定義';

  @override
  String get lookUpDidYouMean => 'もしかして';

  @override
  String get lookUpNearby => '近くの見出し語';

  @override
  String lookUpNoDefinition(String language) => '$language · 定義なし';

  @override
  String lookUpNotFound(String language) =>
      '$language辞書には、この語の項目も、元になる語形もありません。';

  @override
  String lookUpNoPack(String language) => 'この端末に$language辞書がありません。';

  @override
  String lookUpDownloadPack(String language, String size) =>
      '$languageをダウンロード · $size';

  @override
  String get lookUpOrChangeLanguage => 'または言語を変更';

  @override
  String lookUpNoPackOffered(String language) =>
      'ダウンロードできる$language辞書はまだありません。';

  @override
  String lookUpUnavailable(String language) => '$language辞書は使用できません。';

  @override
  String get lookUpOpenSettings => '設定で辞書を開く';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': '名詞',
    'name': '固有名詞',
    'verb': '動詞',
    'adj': '形容詞',
    'adv': '副詞',
    'pron': '代名詞',
    'det': '限定詞',
    'prep': '前置詞',
    'postp': '後置詞',
    'conj': '接続詞',
    'intj': '感動詞',
    'num': '数詞',
    'article': '冠詞',
    'particle': '助詞',
    'prefix': '接頭辞',
    'suffix': '接尾辞',
    'phrase': '句',
    'proverb': 'ことわざ',
    'abbrev': '略語',
    'contraction': '縮約形',
    'masculine': '男性',
    'feminine': '女性',
    'neuter': '中性',
    'common': '通性',
    'singular': '単数',
    'plural': '複数',
    'dual': '双数',
    'first-person': '一人称',
    'second-person': '二人称',
    'third-person': '三人称',
    'present': '現在',
    'past': '過去',
    'future': '未来',
    'imperfect': '未完了過去',
    'preterite': '単純過去',
    'participle': '分詞',
    'infinitive': '不定詞',
    'gerund': '動名詞',
    'indicative': '直説法',
    'subjunctive': '接続法',
    'conditional': '条件法',
    'imperative': '命令法',
    'comparative': '比較級',
    'superlative': '最上級',
    'diminutive': '指小辞',
    'nominative': '主格',
    'accusative': '対格',
    'genitive': '属格',
    'dative': '与格',
    'definite': '定形',
    'indefinite': '不定形',
    'active': '能動',
    'passive': '受動',
    'alternative': '異形',
  };

  @override
  String get shortcutReaderSection => '書籍とPDFの閲覧';

  @override
  String get diagramBuilderTitleFlowchart => '新しいフローチャート';
  @override
  String get diagramBuilderTitleSequence => '新しいシーケンス図';
  @override
  String get diagramBuilderTitlePie => '新しい円グラフ';
  @override
  String get diagramBuilderTitleMindMap => '新しいマインドマップ';
  @override
  String get diagramBuilderEditTitleMindMap => 'マインドマップを編集';
  @override
  String diagramBuilderSummaryMindMap(int topics) => 'マインドマップ。テーマ：$topics。';
  @override
  String get diagramBuilderAddTopicUnder => 'この下にテーマを追加';
  @override
  String get diagramBuilderAddTopicBeside => 'この横にテーマを追加';
  @override
  String get diagramBuilderDeleteTopicTitle => 'このテーマを削除しますか？';
  @override
  String diagramBuilderDeleteTopicBody(int count) => 'この下のテーマも削除されます：$count。';
  @override
  String get diagramBuilderShapePlain => '枠なし';
  @override
  String get diagramBuilderShapeCloud => '雲';
  @override
  String get diagramBuilderShapeBang => '破裂';
  @override
  String get diagramBuilderTitleGantt => '新しいガントチャート';
  @override
  String get diagramBuilderEditTitleGantt => 'ガントチャートを編集';
  @override
  String diagramBuilderSummaryGantt(int tasks) => 'ガントチャート。タスク：$tasks。';
  @override
  String get diagramBuilderEmptyGantt => 'チャートを表示するにはタスクを追加してください。';
  @override
  String get diagramBuilderAddTask => 'タスク';
  @override
  String get diagramBuilderAddTaskAfter => 'この後にタスクを追加';
  @override
  String get diagramBuilderTaskStarts => '開始';
  @override
  String get diagramBuilderTaskEnds => '終了';
  @override
  String get diagramBuilderTaskPrevious => '前のタスクの終了時';
  @override
  String get diagramBuilderTaskOnDate => '日付を指定';
  @override
  String diagramBuilderTaskUntil(String name) => '次の開始まで：$name';
  @override
  String get diagramBuilderTaskLasts => '期間';
  @override
  String get diagramBuilderTaskHours => '時間';
  @override
  String get diagramBuilderTaskMinutes => '分';
  @override
  String diagramBuilderTaskDateInvalid(String format) => '$format の形式で入力してください';
  @override
  String get diagramBuilderTaskProgress => '進捗';
  @override
  String get diagramBuilderTaskPlanned => '予定';
  @override
  String get diagramBuilderTaskActive => '進行中';
  @override
  String get diagramBuilderTaskDone => '完了';
  @override
  String get diagramBuilderTaskCritical => '重要';
  @override
  String get diagramBuilderTaskMilestone => 'マイルストーン';
  @override
  String get diagramBuilderDaysOff => '休日';
  @override
  String get diagramBuilderDayOff => '日付';
  @override
  String get diagramBuilderAxisFormat => '軸の日付';
  @override
  String get diagramBuilderTitleTimeline => '新しいタイムライン';
  @override
  String get diagramBuilderEditTitleTimeline => 'タイムラインを編集';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'タイムライン。期間：$periods。出来事：$events。';
  @override
  String get diagramBuilderEmptyTimeline => 'タイムラインを表示するには期間を追加してください。';
  @override
  String get diagramBuilderAddPeriod => '期間';
  @override
  String get diagramBuilderDeletePeriodTitle => 'この期間を削除しますか？';
  @override
  String diagramBuilderDeletePeriodBody(int count) => 'この期間の出来事も削除されます：$count。';
  @override
  String get diagramBuilderTitleState => '新しい状態遷移図';
  @override
  String get diagramBuilderEditTitleState => '状態遷移図を編集';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      '状態遷移図。状態：$states。矢印：$arrows。';
  @override
  String get diagramBuilderEmptyState => '図を表示するには状態を追加してください。';
  @override
  String diagramBuilderStatesTab(int count) => '状態 $count';
  @override
  String get diagramBuilderAddState => '状態';
  @override
  String get diagramBuilderAddStateAfter => 'この後に状態を追加';
  @override
  String get diagramBuilderAddStateBeside => 'この横に状態を追加';
  @override
  String get diagramBuilderShapeStart => '開始';
  @override
  String get diagramBuilderShapeEnd => '終了';
  @override
  String get diagramBuilderShapeFork => '分岐または合流';
  @override
  String get diagramBuilderNoStates => '状態がまだありません。下から追加してください。';
  @override
  String get diagramBuilderNoStateArrows => '矢印がまだありません。「矢印」で2つの状態をつなぎます。';
  @override
  String get diagramBuilderDeleteStateTitle => 'この状態を削除しますか？';
  @override
  String diagramBuilderGroupStates(int count) => '含まれる状態：$count';
  @override
  String get diagramBuilderNoStateGroups => 'グループがまだありません。グループは、ほかの状態を含む状態です。';
  @override
  String diagramBuilderNoteOn(String name) => '注釈の対象：$name';
  @override
  String get diagramBuilderClose => '閉じる';
  @override
  String get diagramBuilderInsert => '挿入';
  @override
  String get diagramBuilderDiscardTitle => 'この図を破棄しますか？';
  @override
  String get diagramBuilderDiscardBody => 'ここで作成した内容はまだノートに入っていません。';
  @override
  String get diagramBuilderDiscard => '破棄';
  @override
  String get diagramBuilderKeepEditing => '編集を続ける';
  @override
  String get diagramBuilderPreviewCaption => 'Nimanによる描画（ノートでの表示イメージ）';
  @override
  String get diagramBuilderMermaidText => 'Mermaidテキスト';
  @override
  String get diagramBuilderFit => '表示に合わせる';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'フローチャート。ステップ：$steps。矢印：$arrows。';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'シーケンス図。参加者：$participants。メッセージとメモ：$items。';
  @override
  String diagramBuilderSummaryPie(int slices) => '円グラフ。項目：$slices。';
  @override
  String get diagramBuilderEmptyFlowchart => 'ステップを追加するとフローチャートが表示されます。';
  @override
  String get diagramBuilderEmptySequence => '参加者を追加すると図が表示されます。';
  @override
  String get diagramBuilderEmptyPie => '0より大きい値の項目を追加すると円グラフが表示されます。';
  @override
  String get diagramBuilderCannotDraw => 'まだ描画できません。';
  @override
  String get diagramBuilderMore => 'その他の操作';
  @override
  String get diagramBuilderDragHandle => 'ドラッグして並べ替え';
  @override
  String get diagramBuilderLabel => 'ラベル';
  @override
  String get diagramBuilderText => 'テキスト';
  @override
  String get diagramBuilderFrom => '開始';
  @override
  String get diagramBuilderTo => '終了';
  @override
  String get diagramBuilderTitle => 'タイトル';
  @override
  String get diagramBuilderShowValues => '値を表示';
  @override
  String get diagramBuilderSlices => '項目';
  @override
  String diagramBuilderTotal(String total) => '合計 $total';
  @override
  String get diagramBuilderAddSlice => '項目';
  @override
  String get diagramBuilderValue => '値';
  @override
  String get diagramBuilderValueDown => '値を減らす';
  @override
  String get diagramBuilderValueUp => '値を増やす';
  @override
  String get diagramBuilderValueInvalid => '0より大きい数値を入力してください';
  @override
  String get diagramBuilderDirection => '方向';
  @override
  String get diagramBuilderDirectionDown => '下';
  @override
  String get diagramBuilderDirectionRight => '右';
  @override
  String get diagramBuilderDirectionUp => '上';
  @override
  String get diagramBuilderDirectionLeft => '左';
  @override
  String diagramBuilderStepsTab(int count) => 'ステップ $count';
  @override
  String diagramBuilderArrowsTab(int count) => '矢印 $count';
  @override
  String get diagramBuilderAddStep => 'ステップ';
  @override
  String get diagramBuilderAddChoice => '分岐';
  @override
  String get diagramBuilderAddArrow => '矢印';
  @override
  String get diagramBuilderShape => '形';
  @override
  String get diagramBuilderShapeBox => '四角';
  @override
  String get diagramBuilderShapeRounded => '角丸四角';
  @override
  String get diagramBuilderShapePill => '丸薬型';
  @override
  String get diagramBuilderShapeChoice => '分岐';
  @override
  String get diagramBuilderShapeCircle => '円';
  @override
  String get diagramBuilderNoSteps => 'ステップがまだありません。下から追加してください。';
  @override
  String get diagramBuilderNoArrows => '矢印がまだありません。「矢印」で2つのステップをつなぎます。';
  @override
  String get diagramBuilderDeleteStepTitle => 'このステップを削除しますか？';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'このステップにつながる矢印も削除されます：$arrows。';
  @override
  String get diagramBuilderEdit => '編集';
  @override
  String get diagramBuilderNewArrow => '新しい矢印';
  @override
  String get diagramBuilderEditArrow => '矢印を編集';
  @override
  String get diagramBuilderSwap => '開始と終了を入れ替え';
  @override
  String get diagramBuilderLine => '線';
  @override
  String get diagramBuilderLineSolid => '実線';
  @override
  String get diagramBuilderLineDotted => '点線';
  @override
  String get diagramBuilderLineThick => '太線';
  @override
  String get diagramBuilderLineHidden => '非表示';
  @override
  String get diagramBuilderEnds => '端';
  @override
  String get diagramBuilderEndsArrow => '矢印';
  @override
  String get diagramBuilderEndsBoth => '両方向';
  @override
  String get diagramBuilderEndsNone => 'なし';
  @override
  String get diagramBuilderEndsCircle => '円';
  @override
  String get diagramBuilderEndsCross => 'バツ';
  @override
  String get diagramBuilderArrowAdd => '矢印を追加';
  @override
  String get diagramBuilderArrowSave => '保存';
  @override
  String get diagramBuilderAddAfter => 'この後にステップを追加';
  @override
  String get diagramBuilderAddBeside => 'この横にステップを追加';

  @override
  String get diagramBuilderDrawingTab => '図';

  @override
  String get diagramBuilderListTab => 'リスト';

  @override
  String get diagramBuilderDragToConnect => 'ドラッグして接続';

  @override
  String get diagramBuilderAddParticipantAfter => 'この後に参加者を追加';
  @override
  String get diagramBuilderShapeDoubleCircle => '二重円';
  @override
  String get diagramBuilderShapeSubroutine => 'サブルーチン';
  @override
  String get diagramBuilderShapeDatabase => 'データベース';
  @override
  String get diagramBuilderShapeHexagon => '六角形';
  @override
  String get diagramBuilderShapeFlag => '旗';
  @override
  String get diagramBuilderShapeParallelogram => '右に傾いた平行四辺形';
  @override
  String get diagramBuilderShapeParallelogramAlt => '左に傾いた平行四辺形';
  @override
  String get diagramBuilderShapeTrapezoid => '台形';
  @override
  String get diagramBuilderShapeTrapezoidAlt => '逆台形';
  @override
  String get diagramBuilderColour => '色';
  @override
  String get diagramBuilderColourNone => 'なし';
  @override
  String get diagramBuilderColourGrey => 'グレー';
  @override
  String get diagramBuilderColourRed => '赤';
  @override
  String get diagramBuilderColourOrange => 'オレンジ';
  @override
  String get diagramBuilderColourYellow => '黄';
  @override
  String get diagramBuilderColourGreen => '緑';
  @override
  String get diagramBuilderColourTeal => '青緑';
  @override
  String get diagramBuilderColourBlue => '青';
  @override
  String get diagramBuilderColourPurple => '紫';
  @override
  String get diagramBuilderColourOther => 'その他…';
  @override
  String get diagramBuilderColourCustom => 'カスタム';
  @override
  String diagramBuilderColourClass(String name) => 'クラス：$name';
  @override
  String diagramBuilderGroupsTab(int count) => 'グループ $count';
  @override
  String get diagramBuilderGroup => 'グループ';
  @override
  String get diagramBuilderGroupNone => 'グループなし';
  @override
  String get diagramBuilderGroupNew => '新しいグループ';
  @override
  String diagramBuilderGroupSteps(int count) => '含まれるステップ：$count';
  @override
  String get diagramBuilderNoGroups =>
      'グループがまだありません。グループは、いくつかのステップを囲むタイトル付きの枠です。';
  @override
  String get diagramBuilderDirectionAsChart => '図と同じ';
  @override
  String get diagramBuilderRemoveGroupTitle => 'このグループを削除しますか？';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      '中身は残ります。グループにつながる矢印も削除されます：$arrows。';
  @override
  String get diagramBuilderEmptyGroupTitle => '一部の矢印を削除しますか？';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      '矢印は空のグループにも、グループとその中身の間にもつなげません。削除される矢印：$arrows。';
  @override
  String get diagramBuilderKept => '書かれたまま保持';
  @override
  String diagramBuilderKeptAfter(String name) => 'この後：$name';
  @override
  String get diagramBuilderKeptAtStart => '先頭';
  @override
  String get diagramBuilderBlock => 'ブロック';
  @override
  String get diagramBuilderBlockAlt => '条件分岐';
  @override
  String get diagramBuilderBlockOpt => '任意';
  @override
  String get diagramBuilderBlockLoop => 'ループ';
  @override
  String get diagramBuilderBlockPar => '並行';
  @override
  String get diagramBuilderBlockCritical => 'クリティカル';
  @override
  String get diagramBuilderBlockBreak => '中断';
  @override
  String get diagramBuilderBlockRect => '色付きの背景';
  @override
  String get diagramBuilderBlockSection => 'セクション';
  @override
  String get diagramBuilderBlockAddSection => 'セクションを追加';
  @override
  String diagramBuilderBlockEnd(String block) => 'ブロックの終わり：$block';
  @override
  String get diagramBuilderBlockWrap => 'ブロックに入れる';
  @override
  String get diagramBuilderActivationStart => 'アクティブになる';
  @override
  String get diagramBuilderActivationEnd => 'アクティブでなくなる';
  @override
  String get diagramBuilderActivity => 'アクティブ状態';
  @override
  String get diagramBuilderActivityNone => '変更なし';
  @override
  String get diagramBuilderActivityReceiver => '受信側がアクティブになる';
  @override
  String get diagramBuilderActivitySender => '送信側がアクティブでなくなる';
  @override
  String get diagramBuilderActivityStray =>
      'ここではアクティブではなかったため、他のMermaidアプリはこの図を受け付けません。';
  @override
  String get diagramBuilderNumbering => 'メッセージ番号';
  @override
  String get diagramBuilderNumberingOn => 'ここから表示';
  @override
  String get diagramBuilderNumberingOff => 'ここから非表示';
  @override
  String get diagramBuilderNumberingStart => '最初の番号';
  @override
  String get diagramBuilderNumberingStep => '増分';
  @override
  String get diagramBuilderBox => '枠';
  @override
  String get diagramBuilderBoxNone => '枠なし';
  @override
  String get diagramBuilderBoxNew => '新しい枠';
  @override
  String get diagramBuilderParticipants => '参加者';
  @override
  String get diagramBuilderParticipant => '参加者';
  @override
  String get diagramBuilderActor => 'アクター';
  @override
  String get diagramBuilderName => '名前';
  @override
  String get diagramBuilderMoveLeft => '左へ移動';
  @override
  String get diagramBuilderMoveRight => '右へ移動';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'この参加者を削除しますか？';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'この参加者を指定しているメッセージとメモも削除されます：$count。';
  @override
  String get diagramBuilderRemove => '削除';
  @override
  String get diagramBuilderMessages => 'メッセージ（順番どおり）';
  @override
  String get diagramBuilderNoMessages => 'メッセージがまだありません。';
  @override
  String get diagramBuilderAddMessage => 'メッセージ';
  @override
  String get diagramBuilderAddNote => 'メモ';
  @override
  String get diagramBuilderReply => '返信';
  @override
  String get diagramBuilderMessageKind => '矢印のスタイル';
  @override
  String get diagramBuilderMsgRequest => 'リクエスト';
  @override
  String get diagramBuilderMsgLine => '線';
  @override
  String get diagramBuilderMsgDashedLine => '破線';
  @override
  String get diagramBuilderMsgCross => 'バツ';
  @override
  String get diagramBuilderMsgDashedCross => '破線のバツ';
  @override
  String get diagramBuilderMsgAsync => '非同期';
  @override
  String get diagramBuilderMsgDashedAsync => '破線の非同期';
  @override
  String get diagramBuilderNotePlacement => '位置';
  @override
  String get diagramBuilderNoteLeft => '左側';
  @override
  String get diagramBuilderNoteRight => '右側';
  @override
  String get diagramBuilderNoteOver => '上';
  @override
  String get diagramBuilderNoteAcross => '範囲の終点';
  @override
  String get diagramBuilderNoteAcrossNone => '1つだけ';

  @override
  String get diagramBuilderEditTitleFlowchart => 'フローチャートを編集';
  @override
  String get diagramBuilderEditTitleSequence => 'シーケンス図を編集';
  @override
  String get diagramBuilderEditTitlePie => '円グラフを編集';
  @override
  String get diagramBuilderSave => '保存';
  @override
  String get diagramEdit => '図を編集';
  @override
  String get diagramEditAsText => 'テキストとして編集';
  @override
  String get diagramSaveImage => '画像として保存';
  @override
  String get diagramRefusedTitle => 'この図はここでは編集できません';
  @override
  String diagramRefusedLine(int line, String reason) => '$line行目: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'この図は行数が多すぎて、ここでは快適に編集できません。テキストとして編集してください。';
  @override
  String get diagramRefusedNested =>
      'この図は引用またはリストの中にあり、ビジュアルエディタでは扱えません。テキストとして編集してください。';
  @override
  String get diagramChangedTitle => '図が変更されました';
  @override
  String get diagramChangedBody =>
      'ノート内の図は、開いたときのものではありません。その間に変更されています。保存するとその変更を上書きします。';
  @override
  String get diagramChangedAddBelow => '新しい図として下に追加';
  @override
  String get diagramIssueComment => 'コメント(%%で始まる行)があります。';
  @override
  String get diagramIssueDirective => '%%{ }%% ディレクティブがあります。';
  @override
  String get diagramIssueFrontMatter => 'フロントマターのブロック(---)があります。';
  @override
  String get diagramIssueStyling =>
      'ビジュアルエディタが適用先を特定できないスタイル行があります(class または linkStyle)。';
  @override
  String get diagramIssueSubgraph =>
      'ビジュアルエディタが保持できない subgraph があります。名前がすでに使われている、空なのに矢印がつながっている、または方向指定がどの '
      'subgraph にも入っていません。';
  @override
  String get diagramIssueBlock => 'ブロックに対応しない else、and、option、end があります。';
  @override
  String get diagramIssueGroup => '空の box、または並んだ参加者以外のものを含む box があります。';
  @override
  String get diagramIssueLifeline =>
      '途中で作成または破棄される参加者があります(create または destroy)。';
  @override
  String get diagramIssueMetadata => 'ビジュアルエディタが保持しないアクセシビリティ用テキストがあります。';
  @override
  String get diagramIssueEdge => 'ビジュアルエディタにない書き方の矢印があります。';
  @override
  String get diagramIssueRepeatedDefinition => '同じものが2回、異なる内容で定義されています。';
  @override
  String get diagramIssueMessageArrow => 'ビジュアルエディタにない矢印をメッセージが使っています。';
  @override
  String get diagramIssueNotePlacement => 'ビジュアルエディタにない形でメモが参加者に付いています。';
  @override
  String get diagramIssueIdentifier => 'IDをそのまま保持できません。';
  @override
  String get diagramIssueValue => '項目の値が0より大きくありません。';
  @override
  String get diagramIssueUnknownStatement => 'ビジュアルエディタが認識できない文です。';
  @override
  String get diagramIssueSyntaxError => 'Mermaid はこの行を読み取れません。';
  @override
  String get diagramIssueWrongKind => 'この種類の図にはフォームがありません。';
  @override
  String get diagramIssueNotEquivalent =>
      'ビジュアルエディタは、この図を描かれているとおりに書き戻せませんでした。';
  @override
  String get commandNeedDiagramAtCaret => '円グラフ、フローチャート、シーケンス図の中にカーソルが必要です';
  @override
  String get commandNeedReadsAloud => '読み上げに対応した端末が必要です';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      '$page / $pages ページ · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      '$first–$last / $pages ページ · $percent%';
  @override
  String get comicLookTitle => 'コミックの表示';
  @override
  String get comicMoreTooltip => 'このコミックのその他の操作';
  @override
  String get comicProgressHint => 'タップまたはドラッグしてページへ移動';
  @override
  String get comicAppliesTo => '適用対象';
  @override
  String get comicScopeThis => 'このコミック';
  @override
  String get comicScopeLibrary => 'このライブラリのすべてのコミック';
  @override
  String get comicScopeDevice => '外部から開いたすべてのコミック';
  @override
  String comicScopeThisHint(String name) => '$name：この選択はここだけに適用されます。';
  @override
  String get comicScopeLibraryHint => 'このライブラリの各コミックの出発点です。';
  @override
  String get comicScopeDeviceHint => 'ライブラリの外から開いた各コミックの、このデバイスでの出発点です。';
  @override
  String get comicModeTitle => '読み方';
  @override
  String get comicModePages => '1ページずつ';
  @override
  String get comicModeStream => '連続スクロール';
  @override
  String get comicWidthTitle => 'ページの幅';
  @override
  String get comicWidthAutomatic => '自動';
  @override
  String get comicWidthCustom => 'カスタム';
  @override
  String get comicWidthWindow => 'ウィンドウ全体';
  @override
  String get comicWidthHint => 'これより狭い画面では、ページが画面いっぱいに表示されます。';
  @override
  String get comicAxisTitle => 'ページのめくり方';
  @override
  String get comicAxisHorizontal => '横方向';
  @override
  String get comicAxisVertical => '縦方向';
  @override
  String get comicDirectionTitle => '読む方向';
  @override
  String get comicDirectionLtr => '左から右';
  @override
  String get comicDirectionRtl => '右から左';
  @override
  String get comicSpreadsTitle => '見開き';
  @override
  String get comicSpreadsNever => 'しない';
  @override
  String get comicSpreadsWide => '横長の画面で';
  @override
  String get comicSpreadsAlways => '常に';
  @override
  String get comicCoverAloneTitle => '表紙を単独にする';
  @override
  String get comicCoverAloneHint => '見開きのページが合わない場合、ペアを1ページずらします。';
  @override
  String get comicRecognisedManga => 'ComicInfoからマンガとして認識されました';
  @override
  String get comicRecognisedWebtoon => 'ウェブトゥーンとして認識されました';
  @override
  String get comicRecognisedStrips => 'ページは縦長のストリップです';
  @override
  String get comicUseLibraryLook => 'ライブラリの表示を使う';
  @override
  String get comicUseDeviceLook => '外部から開いたコミックの表示を使う';
  @override
  String get comicLookSubtitle => 'ページまたは連続、方向、テーマ';
  @override
  String comicPageLabel(int page) => '$pageページ';
  @override
  String get comicCopyAreaLink => 'この範囲へのリンクをコピー';
  @override
  String get annotationPictureHint =>
      '画像は添付ファイルフォルダに保存され、ここへ戻るリンクとともにノートに入ります。';
  @override
  String get annotationPictureFailed => 'この注釈の画像を作成できませんでした。';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'カタログ';
  @override
  String get shelfYourLibrary => 'あなたのライブラリ';
  @override
  String get featureOffCatalogs => 'オフ: ライブラリ自身の本だけ';
  @override
  String get shelfAddCatalog => 'カタログを追加';
  @override
  String get shelfNoCatalogs => 'カタログはまだありません。追加すると、その本を閲覧できます。';
  @override
  String get catalogEdit => '編集';
  @override
  String get catalogEditTitle => 'カタログを編集';
  @override
  String get catalogRemove => '削除';
  @override
  String catalogRemoveTitle(String name) => '「$name」を削除しますか?';
  @override
  String get catalogRemoveBody =>
      'カタログはすべてのデバイスでライブラリから外れ、パスワードはこのデバイスから消えます。ダウンロード済みの本は残ります。';
  @override
  String get catalogAddressLabel => 'カタログのアドレス';
  @override
  String get catalogName => '名前';
  @override
  String get catalogPasswordNote =>
      'パスワードはこのデバイスのシステムの安全な保管領域に残ります。カタログの名前、アドレス、ユーザーはライブラリとともに同期され、他のデバイスでは'
      'パスワードだけを尋ねます。';
  @override
  String get catalogTry => '試す';
  @override
  String get catalogAdd => '追加';
  @override
  String get catalogPlainWarning =>
      'アドレスは http:// です。パスワードと本は暗号化されずに送られます。家庭内ネットワークや VPN なら問題ありません。';
  @override
  String catalogFound(String title) => 'OPDS カタログ「$title」。';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS カタログ「$title」。ユーザーとパスワードが必要です。';
  @override
  String get catalogNeedsCredentials => 'このカタログにはユーザーとパスワードが必要です。';
  @override
  String get catalogCredentialsRefused => 'カタログがこのユーザーとパスワードを受け付けませんでした。';
  @override
  String get catalogNotOpds => 'このアドレスは応答しますが、OPDS カタログではありません。';
  @override
  String get catalogNotFound => 'このアドレスには何もありません。';
  @override
  String get catalogUnreachable => 'カタログに接続できませんでした。';
  @override
  String get catalogAddressEmpty => 'カタログのアドレスを入力してください。';
  @override
  String get catalogAddressScheme => 'アドレスは http:// または https:// で始めてください。';
  @override
  String get catalogAddressCredentials => 'ユーザーとパスワードはアドレスに含めず、専用の欄に入力してください。';
  @override
  String get catalogAddressInvalid => 'ウェブのアドレスではありません。';
  @override
  String catalogPasswordTitle(String name) => '「$name」のパスワード';
  @override
  String catalogPasswordPrompt(String user) =>
      'このデバイスにはまだ $user のパスワードがありません。パスワードはここ、システムの安全な保管領域に残ります。';
  @override
  String get catalogEnterPassword => 'パスワードを入力';
  @override
  String get catalogBack => '戻る';
  @override
  String get catalogSearchHint => 'カタログ内を検索';
  @override
  String get catalogEmpty => 'ここには何もありません。';
  @override
  String get catalogMoreFailed => '次のページを読み込めませんでした。';
  @override
  String get catalogStateDrm => 'DRM で保護されています。Niman では開けません';
  @override
  String get catalogStateNoFormat => 'Niman で開ける形式がありません';
  @override
  String catalogDownloading(String percent) => 'ダウンロード中 $percent%';
  @override
  String get catalogDownloadingUnknown => 'ダウンロード中…';
  @override
  String get catalogFormats => '形式';
  @override
  String get catalogFormatNoOpen => 'Niman では開けません';
  @override
  String catalogFromCatalog(String name) => 'カタログ $name より';
  @override
  String get catalogDownloadIntoLibrary => 'ライブラリにダウンロード';
  @override
  String get tabShelf => '本';
  @override
  String get shelfInLibrary => 'ライブラリ内';
  @override
  String shelfFromCatalog(String name) => '$name より';
  @override
  String get shelfFromACatalog => 'カタログより';
  @override
  String get shelfReading => '読書中';
  @override
  String get shelfAll => 'すべて';
  @override
  String get shelfFound => '見つかった本';
  @override
  String get shelfUnread => '未読';
  @override
  String get shelfRead => '既読';
  @override
  String get shelfComics => 'コミック';
  @override
  String get shelfKind => '形式';
  @override
  String get shelfState => '読書状態';
  @override
  String get shelfRating => '評価';
  @override
  String get shelfRatingAny => 'すべての評価';
  @override
  String get shelfRated => '評価あり';
  @override
  String get shelfUnrated => '評価なし';
  @override
  String shelfStarsAtLeast(int stars) => '$stars つ星以上';
  @override
  String shelfStars(int stars) => '5 つ星中 $stars';

  @override
  String shelfChapters(int count) => '全$count章';
  @override
  String get shelfWithReview => 'レビューあり';
  @override
  String get shelfWithHighlights => 'ハイライトあり';
  @override
  String get shelfOrigin => '入手元';
  @override
  String get shelfOriginAny => 'すべての入手元';
  @override
  String get shelfInFolderOnly => 'フォルダ内のみ';
  @override
  String get shelfAuthor => '著者';
  @override
  String get shelfAuthorAny => 'すべての著者';
  @override
  String get shelfSeries => 'シリーズ';
  @override
  String get shelfSeriesAny => 'すべてのシリーズ';
  @override
  String get shelfFindName => '名前を探す';
  @override
  String get shelfYourRating => 'あなたの評価';
  @override
  String get shelfRatingHint => '選んだ星をもう一度タップすると評価を消せます';
  @override
  String get shelfReview => 'レビュー';
  @override
  String get shelfReviewHint => 'どうでしたか？';
  @override
  String get shelfReviewWhere => '本の注釈ノートの先頭に保存されます';
  @override
  String shelfReadOn(String date) => '$dateに読了';
  @override
  String get shelfMarkRead => '読了にする';
  @override
  String get shelfMarkUnread => '未読にする';
  @override
  String get shelfReadAgain => '最初から読み直す';
  @override
  String get shelfBookDetails => '本の情報';
  @override
  String get shelfVerdictFailed => '本のノートに書き込めませんでした';
  @override
  String get shelfSaveCopy => 'コピーを保存…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      '$total 冊中 $failed 冊で失敗しました';
  @override
  String get shelfTrashOff => 'ごみ箱がオフです：ここで削除した本は元に戻せません';
  @override
  String get shelfOpenPlace => 'この箇所を開く';
  @override
  String get shelfSearch => '本を検索';
  @override
  String get shelfSearchHint => 'タイトルまたは著者';
  @override
  String get shelfSort => '並べ替え';
  @override
  String get shelfSortLastRead => '最後に読んだ日';
  @override
  String get shelfSortUnread => '未読を先に';
  @override
  String get shelfSortTitle => 'タイトル';
  @override
  String get shelfSortAdded => '追加日';
  @override
  String get shelfSortChapters => '章';
  @override
  String get shelfFilters => 'フィルター';
  @override
  String get shelfClearFilters => 'フィルターを解除';
  @override
  String get shelfNoBooks => 'まだ本がありません。ライブラリの EPUB、PDF、コミックがここに表示されます。';
  @override
  String get shelfNoMatch => '条件に合う本はありません。';
  @override
  String get shelfLoadFailed => '本を読み込めませんでした。';
  @override
  String get catalogStorageFull => 'デバイスの空き容量がありません。';
  @override
  String get catalogStorageFailed => 'ライブラリのフォルダに書き込めません。';
  @override
  String get catalogDownloadNotBook => 'カタログから本が送られてきませんでした。';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '「$title」をダウンロードできませんでした。$reason';
  @override
  String get booksFolderDefault => '本';
  @override
  String get unknownAuthorFolder => '著者不明';
  @override
  String get catalogDownloadFolderTitle => 'ダウンロード先フォルダ';
  @override
  String get catalogDownloadFolderHint => '本はここに、著者ごとのフォルダに入ります。';
  @override
  String get catalogReadOnline => 'オンラインで読む';
  @override
  String get catalogPageNotPicture => 'カタログから画像が送られてきませんでした。';
  @override
  String get catalogPagesNotListed => 'カタログからこのコミックのページ一覧が送られてきませんでした。';
  @override
  String get catalogPublicTitle => '公開カタログ';
  @override
  String get catalogPublicAdded => '追加済み';
  @override
  String get catalogPublicGutenberg => 'パブリックドメインの無料の本、多言語';
  @override
  String get catalogPublicTextos => 'スペイン語の無料の文学クラシック';
  @override
  String get catalogPublicWolneLektury => 'ポーランド語の無料の文学作品と学校の課題図書';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => '形式';
  @override
  String get convertHow => '方法';
  @override
  String get convertWhere => '保存先';
  @override
  String get convertHowBooks => '本の場合';
  @override
  String get convertHowFile => 'ノートごとに1ファイル';
  @override
  String get convertHowFileDetail => 'サブフォルダはそのまま';
  @override
  String get convertHowBook => '1冊の本';
  @override
  String get convertHowBookDetail => '各ノートが1章になります';
  @override
  String get convertHowZip => 'すべてを1つのzipに';
  @override
  String get convertHowZipDetail => '送りやすい1ファイル';
  @override
  String get convertHowOnePdf => '1つのPDF';
  @override
  String get convertHowOnePdfDetail => 'ノートごとに新しいページ、最初に目次';
  @override
  String get convertReasonPdfTooLarge => 'ノートが1つのPDFには大きすぎます。zipにしてください。';
  @override
  String get convertPerChapterBooks => '本ごとにフォルダを作成';
  @override
  String get convertWhereOutsideFiles => '選んだ場所に新しいフォルダを作成';
  @override
  String get convertWhereOutsideMixed => 'ノートのファイルのみ。本とウェブページはライブラリ内のノートになります';
  @override
  String convertWhereLibraryAt(String folder) => '$folder 内 · タップして変更';
  @override
  String get convertWhereBeside => '元のファイルの隣';
  @override
  String get convertWhereBesideDetail => '各結果を元のファイルの隣に保存';
  @override
  String convertLeftOut(String names) => '変換するものがないため除外: $names';
  @override
  String convertKindNotes(int n) => 'ノート: $n';
  @override
  String convertKindBooks(int n) => '本: $n';
  @override
  String convertKindPages(int n) => 'ウェブページ: $n';
  @override
  String get convertOriginalsStay => '元のファイルはそのまま残ります。';
  @override
  String get convertCounting => 'ノートを数えています…';
  @override
  String get convertNoNotes => 'ここには変換するノートがありません。';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'ファイルを読み込めませんでした。';
  @override
  String get convertReasonPrint => 'ページを印刷できませんでした。';
  @override
  String get convertReasonOther => 'このファイルで問題が発生しました。';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => '停止';
  @override
  String get convertStopping => '停止しています…';
  @override
  String get convertPaused => 'アプリがバックグラウンドの間は一時停止中';
  @override
  String get convertPreparing => '準備しています…';
  @override
  String get convertBusy => '別の変換がすでに実行中です。';
  @override
  String get convertReportDone => '変換が完了しました';
  @override
  String get convertReportProblems => '変換されなかったファイルがあります';
  @override
  String get convertReportStopped => '変換を停止しました';
  @override
  String get convertReportNone => '何も変換されませんでした';
  @override
  String convertReportConverted(int n) => '変換済み: $n';
  @override
  String convertReportIn(String place) => '保存先: $place';
  @override
  String convertReportFailed(int n) => '変換できなかった項目: $n';
  @override
  String convertReportNotReached(int n) => '未処理: $n';
  @override
  String get convertReportDiskFull => 'ディスクがいっぱいのため、残りは変換されませんでした。';
  @override
  String get convertReportNoEngine => 'PDF印刷機能が見つからないため、残りは変換されませんでした。';
  @override
  String get convertClose => '閉じる';
  @override
  String get convertNeedsLibrary => 'ファイルを変換するには、ライブラリを開いてください。';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => '変換に失敗しました: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => '変換…';
  @override
  String get convertLibraryCommand => 'ライブラリを変換…';
  @override
  String get convertBookCommand => '本を変換…';
  @override
  String get convertPageCommand => 'ウェブページを変換…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => '添付ファイル';
  @override
  String get attachmentsManage => '添付ファイルを管理';
  @override
  String get attachmentsManageSubtitle => 'ライブラリのすべてのファイルと、そのサイズ、使用しているノート';
  @override
  String attachmentsSummary(int count, String size) => 'ファイル $count 件、$size';
  @override
  String get attachmentsNone => '添付ファイルはまだありません';
  @override
  String get attachmentsImages => '画像';
  @override
  String get attachmentsAudio => '音声';
  @override
  String get attachmentsDocuments => 'ドキュメント';
  @override
  String get attachmentsOther => 'その他';
  @override
  String get attachmentsUnused => '未使用';
  @override
  String get attachmentsDuplicates => '重複';
  @override
  String attachmentUsedIn(int notes) => 'ノート $notes 件で使用';
  @override
  String attachmentNotes(int notes) => 'ノート $notes 件';
  @override
  String get attachmentNotUsed => '未使用';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      '未使用のファイル $count 件、$size';
  @override
  String get attachmentsUnusedNone => 'すべてのファイルが使用されています';
  @override
  String get attachmentsUnusedWait => 'ライブラリを読み込み中です。完了すると未使用のファイルが表示されます。';
  @override
  String get attachmentsUnusedBooks => '本、PDF、コミックはここには表示されません。';
  @override
  String get attachmentNoUse => '使用箇所なし';
  @override
  String get attachmentsCheckFirst => '先に確認';
  @override
  String get attachmentsCheckFirstHint => 'ここへのリンクはありませんが、ノートの本文にこの名前があります。';
  @override
  String attachmentNamedIn(String note) => '$note に名前あり';
  @override
  String get attachmentNamedInTrash => 'ごみ箱のノートに名前あり';
  @override
  String attachmentsTrashed(int count) => 'ごみ箱に移動: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      'ファイル $count 件（$size）を完全に削除しますか？';
  @override
  String get attachmentsDeleteBody =>
      'このライブラリではごみ箱がオフのため、元に戻せません。ノートの以前のバージョンは確認されないため、まだ名前が残っている場合があります。';
  @override
  String attachmentsKept(int count) => '使用中のため残したファイル: $count';
  @override
  String get attachmentsNotSaved => '開いているノートを保存できなかったため、何も移動していません。';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      '$groups グループ、$size 節約可能';
  @override
  String get attachmentsDuplicatesHint => '同じサイズのファイルを読み込んで比較します。';
  @override
  String get attachmentsDuplicatesFind => '重複を検索';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'ファイルを読み込み中: $done / $total';
  @override
  String get attachmentsDuplicatesNone => '重複しているファイルはありません';
  @override
  String attachmentIdentical(int count, String size) =>
      '同一のファイル $count 件、各 $size';
  @override
  String get attachmentKeepOne => '1 つだけ残す';
  @override
  String get attachmentsKeepOneHint =>
      'ほかのコピーを使っているノートは残すファイルを参照するようになり、コピーはごみ箱に移動します。';
  @override
  String get attachmentsStayTitle => '一部のコピーが残ります';
  @override
  String get attachmentUsedElsewhere => 'ノート以外で使用';
  @override
  String get attachmentNameUnsure => 'この名前は検索できません';
  @override
  String get attachmentsUnusedUnread =>
      '読み取れないファイルがあるため、どれが未使用か判断できません。何も移動していません。';
  @override
  String attachmentFrees(String size) => '$size の空きができます';
  @override
  String get attachmentStayLink => 'このファイルへのリンクを変更できませんでした';
  @override
  String get attachmentStayNamed => '本文にまだこの名前があります';
  @override
  String get attachmentStayChanged => 'すでに別のファイルになっています';
  @override
  String get attachmentStayFile => 'ファイルを移動できませんでした';
  @override
  String attachmentsUndoLeft(int count) => '元に戻せなかったもの: $count';
  @override
  String attachmentsUnread(int count) => '読み取れなかったもの: $count';

  @override
  String get renameRulesTitle => 'ルールで名前を変更';

  @override
  String get renameRulesHint => 'ルールは上から順に適用されます。';

  @override
  String get renameRulesRecipe => 'レシピ';

  @override
  String get renameRulesRecipeDateFirst => '日付を先頭に';

  @override
  String get renameRulesRecipeNumbered => '順番に番号付け';

  @override
  String get renameRulesRecipeAuthorFirst => '著者を先頭に';

  @override
  String get renameRulesRecipeNone => 'ルールなし';

  @override
  String get renameRulesRecipeSave => 'レシピとして保存';

  @override
  String get renameRulesRecipeDelete => 'レシピを削除';

  @override
  String get renameRulesRuleClean => '整理';

  @override
  String get renameRulesRuleDate => '日付';

  @override
  String get renameRulesRuleCase => '大文字・小文字';

  @override
  String get renameRulesRuleNumber => '番号付け';

  @override
  String get renameRulesCleanUnderscores => 'アンダースコアを空白に';

  @override
  String get renameRulesCleanSpaces => '余分な空白';

  @override
  String get renameRulesCleanCopies => 'コピーの「(1)」';

  @override
  String get renameRulesCleanAccents => 'アクセント記号';

  @override
  String get renameRulesDateFormat => '書き方';

  @override
  String get renameRulesDateNone => '取り除く';

  @override
  String get renameRulesPlace => '位置';

  @override
  String get renameRulesPlaceStart => '先頭';

  @override
  String get renameRulesPlaceEnd => '末尾';

  @override
  String get renameRulesPlaceStay => '元の位置';

  @override
  String get renameRulesCaseSentence => '最初の文字を大文字';

  @override
  String get renameRulesCaseTitle => '各単語の先頭を大文字';

  @override
  String get renameRulesCaseLower => 'すべて小文字';

  @override
  String get renameRulesCaseUpper => 'すべて大文字';

  @override
  String get renameRulesFindBroken => '式が未完成のため、ルールは待機中です。';

  @override
  String get renameRulesTooSlow => '式の処理に時間がかかりすぎます。変更してください。';

  @override
  String get renameRulesNumberFrom => '開始番号';

  @override
  String get renameRulesNumberDigits => '桁数';

  @override
  String get renameRulesTwins => '2つのファイルが同じ名前になる場合';

  @override
  String get renameRulesTwinsNumber => '2、3…を付ける';

  @override
  String get renameRulesTwinsLeave => '元の名前のまま';

  @override
  String get renameRulesTwinNumbered => '名前が重複: 番号を付加';

  @override
  String get renameRulesTwinLeft => '名前が重複: そのまま';

  @override
  String renameRulesLinksFollow(int count) => '更新されるリンク: $count';

  @override
  String get renameRulesNothing => '変更される名前はありません';

  @override
  String renameRulesDone(int count) => '変更しました: $count';

  @override
  String get renameRulesUndoAll => 'すべて元に戻す';

  @override
  String get renameRulesUndone => '名前を元に戻しました。';

  @override
  String get renameRulesRules => 'ルール';

  @override
  String get renameRulesExample => '例から';

  @override
  String get renameRulesExampleHint => '希望の名前を1つ書くと、Nimanがそうなるルールを見つけます。';

  @override
  String get renameRulesExampleAnother => '別の例';

  @override
  String get renameRulesExampleFound => '見つかったルール';

  @override
  String get renameRulesExampleNone => 'この名前になるルールはありません。このファイルだけに使われます。';

  @override
  String get renameRulesExampleEdit => 'ルールを編集';

  @override
  String get renameRulesEmpty => 'ルールがありません。レシピを選ぶか、追加してください。';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman サーバー';
  @override
  String get srvPreview =>
      'Niman サーバーは新しい機能です。動作しますが、まだ試験中です。ファイルはこれまでどおり各デバイスに残ります。バックアップを取っておいてく'
      'ださい。';
  @override
  String get srvAddress => 'アドレスまたはリンク';
  @override
  String get srvAddressAbout =>
      '自分のサーバーのアドレス、または受け取ったリンク（招待、または自分の別のデバイスで作成したもの）。';
  @override
  String get srvContinue => '続ける';
  @override
  String get srvSetupAbout =>
      'このサーバーは新しいものです。起動時にセットアップコードを表示しました。それを入力した人がサーバーの所有者になります。';
  @override
  String get srvSetupCode => 'セットアップコード';
  @override
  String get srvYourName => 'ほかの人に見える名前';
  @override
  String get srvRecoverAbout =>
      'このサーバーはすでに使われています。このデバイスで入るには、自分の別のデバイスでリンクを作成するか（同期、「自分のデバイス」、「デバイスを追加'
      '」）、ここに回復コードを入力してください。';
  @override
  String srvInvited(String from, String title) => '$from さんが「$title」を共有しています';
  @override
  String get srvJoinMerges =>
      'このライブラリの内容とサーバーの内容が一つになります。何も削除されません。ファイルが異なる場合は、あなたが選びます。';
  @override
  String get srvChooseLibrary => 'どのライブラリ';
  @override
  String get srvNewLibrary => 'このライブラリ（サーバーに新規作成）';
  @override
  String srvCopiedLibrary(String path) => '元の状態のライブラリのコピー: $path';
  @override
  String get srvRecoveryTitle => '回復コード';
  @override
  String get srvRecoveryBody =>
      'ノートは暗号化されており、サーバーは開けません。すべてのデバイスを失った場合、このコードだけが戻る手段です。紙に書いておいてください。このコー'
      'ドを持つ人はすべてを読めます。';
  @override
  String get srvRecoveryKept => '書き留めました';
  @override
  String get srvRecoveryAbout => 'すべてのデバイスを失ったときに戻る唯一の手段';
  @override
  String get srvRecoveryMissing => 'まだ書き留めていません。これがないと、デバイスを失えばサーバー上の内容も失います';
  @override
  String get srvLinkQr => 'リンクの QR コード';
  @override
  String get srvRoleOwner => '所有者';
  @override
  String get srvRoleOwnerAbout => '読み書きし、ほかの参加者を決めます';
  @override
  String get srvRoleEditor => '書き込み可';
  @override
  String get srvRoleEditorAbout => 'すべてを読み、変更できます';
  @override
  String get srvRoleReader => '閲覧のみ';
  @override
  String get srvRoleReaderAbout => '読めますが、何も変更できません';
  @override
  String get srvPeople => 'メンバー';
  @override
  String srvYou(String name) => '$name（自分）';
  @override
  String get srvThroughLibrary => 'ライブラリから';
  @override
  String get srvInvite => '招待する';
  @override
  String get srvInviteAbout => '一人用のリンク。3 日間有効';
  @override
  String get srvInviteRole => '何を許可しますか？';
  @override
  String srvInviteTitle(String title) => '「$title」への招待';
  @override
  String get srvInviteBody =>
      'このリンクを一人に送ってください。3 日以内に一度だけ使えます。相手は Niman の 同期、Niman サーバー に貼り付けます。';
  @override
  String get srvChangeRole => '許可する内容を変更';
  @override
  String srvRemovePersonTitle(String name) => '$name さんを外しますか？';
  @override
  String get srvRemovePersonBody => '今後、新しい内容は届きません。すでにデバイスにあるものはそのまま残ります。';
  @override
  String get srvLeave => 'このライブラリから抜ける';
  @override
  String get srvLeaveAbout => 'このデバイスとの同期を停止します。ここにあるファイルは残ります。';
  @override
  String get srvDevices => '自分のデバイス';
  @override
  String get srvDevicesAbout => '追加、または失くしたデバイスの削除';
  @override
  String get srvThisDevice => 'このデバイス';
  @override
  String get srvUnnamedDevice => '名前のないデバイス';
  @override
  String srvSeen(String when) => '最終利用: $when';
  @override
  String get srvAddDevice => 'デバイスを追加';
  @override
  String get srvAddDeviceAbout => '自分の別のデバイス用のリンク。30 分間有効';
  @override
  String get srvAddDeviceBody =>
      '別のデバイスで Niman の 同期、Niman サーバー を開き、このリンクを貼り付けるか、カメラで読み取ってください。サーバー上のすべてに'
      'アクセスできるため、誰にも送らないでください。';
  @override
  String get srvRemoveDevice => 'このデバイスを削除';
  @override
  String get srvRemoveDeviceBody =>
      '同期できなくなり、鍵が変更されます。新しい回復コードが発行され、古いコードは使えなくなります。';
  @override
  String get srvConnected => '接続済み';
  @override
  String get srvNotConnected => '未接続';
  @override
  String get srvSharedFolder => '共有フォルダ';
  @override
  String get srvSharedNote => '共有ノート';
  @override
  String get srvShareAction => '共有…';
  @override
  String get srvShare => '共有';
  @override
  String srvShareTitle(String name) => '「$name」を共有しますか？';
  @override
  String get srvShareFolderBody =>
      '中身ごと、ライブラリ内の今の場所に残ります。そのあと、閲覧または書き込みを選んで人を招待します。';
  @override
  String get srvShareNoteBody =>
      'ライブラリ内の今の場所に残り、表示している画像も一緒に共有されます。そのあと、閲覧または書き込みを選んで人を招待します。';
  @override
  String get srvUnshare => '共有を停止';
  @override
  String get srvUnshareAbout =>
      'ほかの全員がアクセスできなくなります。すでにデバイスにあるものは残ります。あなたのライブラリは変わりません。';
  @override
  String get srvPage => 'サーバーのページ';
  @override
  String get srvPageAbout => 'サーバーの状態、統計、設定（ブラウザで表示）';
  @override
  String get srvLiveTitle => 'リアルタイムで一緒に書く';
  @override
  String get srvLiveAbout => 'ノートが 2 か所で開かれている間、互いの入力とカーソルが見えます';
  @override
  String srvLiveWith(String names) => '現在ここにいる人: $names';
  @override
  String get srvReadOnly => 'このノートは閲覧のみで、変更できません';
  @override
  String get srvPlainTitle => 'サーバー上の読めるコピー';
  @override
  String get srvPlainAbout =>
      'サーバーはファイルをフォルダにも書き出し、開いたりバックアップしたりできます。サーバーの管理者はそれを読めます。';
  @override
  String get srvPlainOff => 'フォルダはサーバーから削除され、ライブラリには新しい鍵が設定されます。';
  @override
  String get srvVersions => 'サーバー上';
  @override
  String get srvVersionsAbout => 'すべてのデバイスのバージョン';
  @override
  String get srvDeleted => 'サーバーで削除済み';
  @override
  String get srvDeletedAbout => 'いずれかのデバイスで削除され、取り戻せるファイル';
  @override
  String srvRestored(String path) => '復元しました: $path';
  @override
  String get srvEraseBody => 'ファイルとそのすべてのバージョンがサーバーから削除され、誰も取り戻せなくなります。';
  @override
  String get srvNothing => 'ここには何もありません';
  @override
  String get srvErrorOffline => 'サーバーが応答しません。';
  @override
  String get srvErrorNoAccount => 'サーバーはこのデバイスを知らないか、登録が解除されています。';
  @override
  String get srvErrorLinkGone => 'このリンクは使用済みか、古すぎます。新しいリンクを依頼してください。';
  @override
  String get srvErrorWrongCode => 'このコードは無効か、期限が切れています。';
  @override
  String get srvErrorWrongRecovery => 'これはこのサーバーの回復コードではありません。';
  @override
  String get srvErrorAlreadySetUp => 'このサーバーにはすでに所有者がいます。';
  @override
  String get srvErrorAlreadyIn => 'すでに参加しています。';
  @override
  String get srvErrorLastOwner => '所有者が少なくとも一人必要です。先にほかの人を所有者にしてください。';
  @override
  String get srvErrorCreating => 'このサーバーにライブラリを追加できるのは所有者だけです。招待を依頼してください。';
  @override
  String get srvErrorFull => 'サーバー上のライブラリに空き容量がありません。';
  @override
  String get srvErrorSharedAlready => '中にすでに共有されているものがあります。先にその共有を停止してください。';
  @override
  String get srvErrorRights => 'ここではこの操作はできません。';
  @override
  String get srvErrorVersion => 'アプリとサーバーのバージョンが離れすぎています。古いほうを更新してください。';
  @override
  String get srvErrorNotAServer => 'このアドレスに Niman サーバーはありません。';
  @override
  String srvErrorOther(String why) => 'うまくいきませんでした: $why';
  @override
  String get sealTitle => 'このデバイスでの暗号化';
  @override
  String get sealAbout => 'このライブラリのファイルはこのデバイス上で暗号化され、パスワードを使って Niman だけが開けます。';
  @override
  String get sealAboutOthers =>
      'ここではほかのプログラムは開けなくなりますが、ファイル名とフォルダ名は引き続き読めます。ほかのデバイスとサーバーは変わりません。';
  @override
  String get sealAboutForget => 'パスワードがなければ、誰もこれらのファイルを開けません。書き留めてください。';
  @override
  String get sealAboutLess => 'ウィジェットはこのライブラリの内容を表示せず、リマインダーは内容を示しません。';
  @override
  String get sealAgain => 'パスワード（確認）';
  @override
  String get sealDiffer => '2 つのパスワードが一致しません。';
  @override
  String get sealShort => '8 文字以上にしてください。';
  @override
  String get sealWrong => 'パスワードが違います。';
  @override
  String get sealKeep => 'このデバイスでは確認せずに開く';
  @override
  String get sealKeepAbout => '鍵はシステムが保管します。このデバイスを使える人はライブラリを開けます。';
  @override
  String get sealStart => 'ライブラリを暗号化';
  @override
  String get sealWorking => 'ファイルを暗号化しています';
  @override
  String get sealOpening => '暗号化を解除しています';
  @override
  String get sealWait =>
      'Niman を開いたままにしてください。中断しても何も失われず、次にライブラリを開いたときに続きから行います。';
  @override
  String sealProgress(String done, String all) => '$done / $all ファイル';
  @override
  String get sealDone => 'ライブラリを暗号化しました。';
  @override
  String get sealUndone => 'ライブラリの暗号化を解除しました。';
  @override
  String sealLeft(String files) => '次のファイルは変更できず、元のままです: $files';
  @override
  String sealAsk(String name) => '「$name」は暗号化されています';
  @override
  String get sealOthers => 'ほかのライブラリ';
  @override
  String get sealLock => '今すぐロック';
  @override
  String get sealLockAbout => 'ライブラリを閉じ、次回パスワードを求めます';
  @override
  String get sealChange => 'パスワードを変更';
  @override
  String get sealNew => '新しいパスワード';
  @override
  String get sealChanged => 'パスワードを変更しました。';
  @override
  String get sealStop => '暗号化を解除';
  @override
  String get sealStopAbout => 'このデバイスを使える人は、再びファイルを読めるようになります。';
  @override
  String get sealReminder => 'リマインダー';
  @override
  String get sealReminderAbout => 'Niman を開いて確認してください。';
  @override
  String get sealCopied => 'これは読めるコピーです。ここで変更した内容はライブラリに戻りません。';
  @override
  String srvOutside(String files) =>
      'この中のノートは、ここにないファイルを表示しています：$files。共有相手にはそれらが見えません。';
  @override
  String get srvBringIn => 'この中に移動して共有';
  @override
  String get srvShareWithout => 'それらなしで共有';
  @override
  String srvMoveIn(String folder) =>
      '「$folder」は共有されています。ここに移動したものは、参加している全員に表示されます。';
  @override
  String srvMoveOut(String folder) =>
      '「$folder」は共有されています。ここから移動したものは、共有相手の側では消えます。';
  // End of the sync server.
}
