// The Simplified Chinese strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: missing_whitespace_between_adjacent_strings,
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class ChineseStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    '一月',
    '二月',
    '三月',
    '四月',
    '五月',
    '六月',
    '七月',
    '八月',
    '九月',
    '十月',
    '十一月',
    '十二月',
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
    '星期一',
    '星期二',
    '星期三',
    '星期四',
    '星期五',
    '星期六',
    '星期日',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    '周一',
    '周二',
    '周三',
    '周四',
    '周五',
    '周六',
    '周日',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => '回收站';
  @override
  String get trashOpenTitle => '打开回收站';
  @override
  String get trashUseTitle => '使用回收站';
  @override
  String get trashSubtitle => '关闭后，删除即为永久删除';
  @override
  String get trashAutoEmptyTitle => '自动清空回收站';
  @override
  String get trashAutoEmptySubtitle => '打开文库时，较早删除的内容将被永久清除';
  @override
  String trashAutoEmptyValue(int days) => days == 0 ? '从不' : '$days 天';
  @override
  String get debugLogsTitle => '调试日志';
  @override
  String get debugLogsSubtitle => '将应用事件记录到内存缓冲区';
  @override
  String get lineNumbersTitle => '行号';
  @override
  String get lineNumbersSubtitle => '在编辑器中显示行号栏';
  @override
  String get readableLineLengthTitle => '易读行宽';
  @override
  String get readableLineLengthSubtitle => '将笔记正文保持在居中的一栏内，而不是铺满整个窗口';
  @override
  String get noteColumnWidthTitle => '栏宽';
  @override
  String get noteColumnWidthSubtitle => '笔记栏的宽度（100% 为默认）';
  @override
  String get keyboardOnOpenTitle => '打开时弹出键盘';
  @override
  String get keyboardOnOpenSubtitle => '打开笔记时立即显示键盘。关闭后，首次点按时才显示。';
  @override
  String get editorKindSource => 'Markdown 源码';
  @override
  String get editorKindWysiwyg => '所见即所得';
  @override
  String get editorKindSourceSubtitle => '带有 # 和 ** 等符号的文本';
  @override
  String get editorKindWysiwygSubtitle => '就地编辑的格式化文本';
  @override
  String get editorKindLastOn => '至少要保留一个编辑器';
  @override
  String get settingsFolderToCreate => '待创建';
  @override
  String get settingsFolderOnUse => '缺少的文件夹会在首次用到时创建。';
  @override
  String get settingsFolderIsFile => '已有同名文件';
  @override
  String get settingsFolderUnreadable => '无法读取';
  @override
  String get settingsSearchHint => '搜索设置';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '找到 1 个设置' : '找到 $count 个设置';
  @override
  String get settingsSearchNothing => '没有叫这个名字的设置。换个更短的词试试，或打开：';
  @override
  String get settingsSearchFeaturesHint => '所有可以开启的内容';
  @override
  String get settingsWordsThemes => '深色, 浅色, 深色主题, 夜间模式, 黑暗, 颜色, 外观';
  @override
  String get settingsWordsTextSize => '大字体, 小字体, 放大, 缩放, 字号';
  @override
  String get settingsWordsSpelling => '拼写, 错别字, 错误, 红色下划线, 校对';
  @override
  String get settingsWordsSync => '备份, 云端, 密码, 账户, 其他设备';
  @override
  String get settingsWordsShortcuts => '按键, 组合键, 热键, 键盘';
  @override
  String get settingsWordsFolders => '路径, 位置, 文件保存在哪里';
  @override
  String get settingsWordsClock => '时钟, 钟表, 几点';
  @override
  String get settingsWordsTray => '最小化, 后台, 图标, 关闭按钮';
  @override
  String get settingsWordsFeatures => '预设, 开启, 关闭, 隐藏, 精简';
  @override
  String get settingsWordsAbout => '关于, 版本, 信息, 帮助, 报告问题';
  @override
  String get settingsWordsProperties => '元数据, 文件头, 字段';
  @override
  String get settingsWordsOcr => '扫描, 照片, 图片文字';
  @override
  String get settingsWordsTranscription => '语音, 听写, 语音转文字, 录音';
  @override
  String get settingsWordsTrash => '恢复, 还原, 已删除的笔记, 旧版本';
  @override
  String get settingsWordsReminders => '通知, 提示, 闹钟';
  @override
  String get settingsWordsNavigation => '底栏, 标签页, 菜单, 起始页';
  @override
  String get settingsWordsStudy => '闪卡, 间隔重复, 卡组, 复习';
  @override
  String get settingsWordsIndex => '修复, 缺少笔记, 搜索不到';
  @override
  String get settingsWordsDictionaries => '释义, 含义, 查词, 词汇';
  @override
  String get settingsToggleOn => '开';
  @override
  String get settingsToggleOff => '关';
  @override
  String settingTurnOnFirst(String setting) => '请先开启「$setting」';
  @override
  String get switchToWysiwygTooltip => '切换到所见即所得编辑器';
  @override
  String get switchToSourceTooltip => '切换到 Markdown 源码';
  @override
  String get switchToSourceLabel => '源码';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => '外观和阅读';
  @override
  String get settingsSectionEditor => '编辑器';
  @override
  String get settingsEditorLook => '编辑器外观';
  @override
  String get settingsEditorTidy => '整理 Markdown';
  @override
  String get settingsSectionReminders => '提醒';
  @override
  String get keyboardShortcutsTitle => '键盘快捷键';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => '文库 $name';
  @override
  String get settingsGroupLibraryHint => '仅适用于此文库';
  @override
  String get settingsGroupAppHint => '适用于所有文库';
  @override
  String get settingsAreaGeneral => '通用';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? '语言、通知区域、更新' : '语言、更新';
  @override
  String get settingsAreaHelp => '帮助和信息';
  @override
  String get settingsHelpHint => '命令、Markdown 速查表、更新日志、诊断';
  @override
  String get settingsAppearanceHint => '文字、书籍、漫画';
  @override
  String get settingsSectionDiagnostics => '诊断';
  @override
  String get settingsAreaJournal => '日记和日历';
  @override
  String get settingsJournalHint => '条目、日程、提醒';
  @override
  String get settingsAreaIndex => '索引和搜索';
  @override
  String get settingsIndexHint => 'PDF 和书籍、修复索引';
  @override
  String get settingsSectionSearchMisses => '如果搜索找不到某篇笔记';
  @override
  String get reindexSubtitle => '重新从磁盘读取笔记。请先试试这个。';
  @override
  String get rebuildIndexSubtitle => '从零开始。不会改动笔记。';
  @override
  String get settingsAreaTransfer => '导入、转换、导出';
  @override
  String get settingsSectionImport => '导入';
  @override
  String get settingsSectionConvert => '转换';
  @override
  String get settingsSectionCalendars => '日历';
  @override
  String get settingsScopeDevice => '仅在此设备上';
  @override
  String get settingsScopeLibrary => '适用于此文库，所有设备通用';

  // Settings home rows.
  @override
  String get settingsAreaFolders => '文件夹和路径';
  @override
  String get settingsAreaTrashHistory => '回收站和版本';
  @override
  String get settingsAreaKeyboardDisabled => '需要连接的物理键盘';
  @override
  String get settingsSectionUpdates => '更新';
  @override
  String get autoUpdateTitle => '自动更新';
  @override
  String get autoUpdateSubtitle => '启动时及每 6 小时检查 GitHub Releases';
  @override
  String get checkForUpdatesTitle => '检查更新';
  @override
  String updateAvailableMessage(Object version) => 'Niman $version 已发布';
  @override
  String get updateUpToDate => 'Niman 已是最新版本';
  @override
  String get updateNoneFound => '尚未发现新版本';
  @override
  String get updateCheckFailed => '检查更新失败';
  @override
  String get updateInstallerStarted => '安装程序已启动';
  @override
  String updateDownloading(Object percent) => '正在下载… $percent%';
  @override
  String get updateLater => '稍后';
  @override
  String get updateInstallPermissionTitle => '允许安装更新';
  @override
  String get updateInstallPermissionBody =>
      '在 Niman 安装自身更新之前，Android 会询问一次。为 Niman 打开“允许来自此来源”，然后返回：安装会继续进行。';
  @override
  String get updateOpenSettings => '打开设置';
  @override
  String get updateInstallerFailed => '安装程序未能打开';
  @override
  String get updateInstallPermissionMissing =>
      '在 Niman 获准安装应用之前，无法安装此更新。已下载'
      '的文件已保留：点击“下载”即可直接安装，无需重新下载。';
  @override
  String get updateReleasePage => '发布页面';
  @override
  String get updateTestingBuild => '测试版不会自动更新：请手动安装下一个版本。';
  @override
  String get updateFromAppStore => 'App Store 会让 Niman 保持最新。';
  @override
  String get updateFromReleasePage =>
      '在电脑上 Niman 不会自动更新：请从 GitHub 下载新版本，并按安装此版本的方式安装。';
  @override
  String get settingsSpellCheckTitle => '拼写检查';
  @override
  String get settingsSpellCheckSubtitle => '输入时把拼错的词加下划线。';
  @override
  String get spellCheckDictionaryTitle => '词典';
  @override
  String get spellCheckDictionarySystem => '系统默认';
  @override
  String get spellCheckDictionaryChoiceTitle => '选择词典';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      '选择本库使用的每种语言。一个词只要被选中的某个词典认识就算正确；'
      '不做选择时由系统语言决定。';
  @override
  String get spellCheckNoDictionaries => '在此系统上未找到任何词典。';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => '拼写检查';
  @override
  String get spellCheckTitle => '拼写';
  @override
  String get spellCheckEmpty => '没有拼写错误。';
  @override
  String get spellLanguageLabel => '此笔记的语言';
  @override
  String get spellLanguageAuto => '资料库的语言';
  @override
  String get spellLanguageMissing => '没有这种语言的词典：此笔记不会被检查。';
  @override
  String get spellCheckUnavailable => '此系统未安装 hunspell。';
  @override
  String get spellCheckNoSuggestions => '没有建议';
  @override
  String spellCheckCount(int count) => '待检查 $count 处';
  @override
  String spellCheckLine(int line) => '第 $line 行';
  @override
  String get addWordToDictionary => '加入词典';
  @override
  String get spellCheckIgnore => '忽略';

  @override
  String indentWidthValue(int spaces) => '$spaces 个空格';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => '明暗';
  @override
  String get themeBrightnessSubtitle => '浅色、深色或跟随设备设置';
  @override
  String get themeBrightnessSystem => '跟随系统';
  @override
  String get themeBrightnessDay => '浅色';
  @override
  String get themeBrightnessNight => '深色';
  @override
  String get themeTitle => '主题';
  @override
  String get themePaletteSystem => '跟随系统';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => '主题';
  @override
  String get themesInUse => '使用中';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => '新建主题';
  @override
  String get themeNewName => '名称';
  @override
  String get themeNewStartFrom => '基于';
  @override
  String get themeNewRandom => '随机配色';
  @override
  String get themeNameTaken => '已存在同名主题';
  @override
  String themeDeleteBody(String name) => '删除“$name”?其颜色将永久丢失。';
  @override
  String get themeDuplicate => '创建副本';
  @override
  String get themeMenuTooltip => '主题操作';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => '编辑';
  @override
  String get themeEditorTitle => '编辑主题';
  @override
  String get themeEditorChrome => '界面';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => '任务列表 (todo.txt)';
  @override
  String get themeEditorCalendar => '日历';
  @override
  String get calendarNewEvent => '新事件';
  @override
  String get calendarAdd => '添加';
  @override
  String get calendarEndOptional => '结束（可选）';
  @override
  String get calendarRemindMe => '提醒我';
  @override
  String calendarRemindBefore(int minutes) => '$minutes 分钟前';
  @override
  String get calendarLinePreview => '将写入的行';
  @override
  String get calendarAddEvent => '添加事件';
  @override
  String get calendarOpenInFile => '在 calendar.txt 中打开';
  @override
  String calendarReminderAt(String time) => '$time 提醒';
  @override
  String get calendarEndsNever => '永不结束';
  @override
  String calendarEndsOn(String date) => '于 $date 结束';
  @override
  String get calendarSkipAction => '跳过';
  @override
  String get calendarScopeEditTitle => '编辑重复事件';
  @override
  String get calendarScopeDeleteTitle => '删除重复事件';
  @override
  String get calendarScopeThis => '仅此事件';
  @override
  String get calendarScopeFollowing => '此事件及之后的所有事件';
  @override
  String get calendarScopeAll => '所有事件';
  @override
  String get calendarEventDay => '日期';
  @override
  String get journalCalendarTitle => '日历';
  @override
  String get journalCalendarNewTabTitle => '在新标签页中打开条目';
  @override
  String get journalCalendarNewTabSubtitle =>
      '从日历打开的条目会使用自己的标签页，而不是取代当前打开的笔记。在手机上，所有笔记本来就会保持打开。';
  @override
  String get journalEventTimesTitle => '事件时间';
  @override
  String get journalEventTimesSubtitle => '按文件中所写，或按你所在时区的时钟';
  @override
  String get journalEventTimesWritten => '按所写';
  @override
  String get journalEventTimesClock => '时钟';
  @override
  String get themeEditorRolesHint => '每个颜色的名称与导出文件一致';
  @override
  String get themeEditorDiscardTitle => '放弃更改';
  @override
  String get themeEditorDiscardBody => '你改动的颜色不会被保存';
  @override
  String get themeEditorDiscard => '放弃';
  @override
  String get themeEditorBadColor => '请使用 #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => '导出';
  @override
  String themeExportDone(String where) => '主题已导出到 $where';
  @override
  String themeFileFailed(String error) => '无法移动主题:$error';
  @override
  String get themeImport => '导入';
  @override
  String get themeImportInvalid => '该文件不是 Niman 主题';
  @override
  String themeImportVersion(int version) => '该主题来自更新的 Niman(版本 $version)';
  @override
  String themeImportBadRole(String role) => '文件中没有“$role”的颜色';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => '界面文字大小';
  @override
  String get uiTextScaleSubtitle => '文件树、标签页和对话框；叠加在系统设置之上';
  @override
  String get noteTextScaleTitle => '笔记文字大小';
  @override
  String get noteTextScaleSubtitle => '编辑器与预览，两者始终一致';
  @override
  String get sourceFontTitle => '源码编辑器字体';
  @override
  String get sourceFontSubtitle => '源码面板所用的字体；预览保留笔记自身的字体';
  @override
  String get sourceFontMonospace => '等宽';
  @override
  String get sourceFontSansSerif => '无衬线';
  @override
  String get sourceFontSerif => '衬线';
  @override
  String get epubLookTitle => '书籍外观';
  @override
  String get epubLookSubtitle => 'EPUB 书籍的主题、字体和文字大小，与笔记分开';
  @override
  String get epubSameAsApp => '与应用相同';
  @override
  String get epubFontTitle => '字体';
  @override
  String get epubFontSerif => '衬线';
  @override
  String get epubFontSans => '无衬线';
  @override
  String get epubFontMono => '等宽';
  @override
  String get epubTextSizeTitle => '文字大小';
  @override
  String get epubScopeThis => '这本书';
  @override
  String get epubScopeAll => '所有书籍';
  @override
  String get epubScopeThisHint => '此处的更改仅适用于这本书';
  @override
  String get epubScopeAllHint => '适用于没有单独设置的书籍';
  @override
  String get epubUseSharedLook => '使用所有书籍的值';
  @override
  String get epubThemeForAll => '此标签页适用于所有书籍';
  @override
  String get epubTwoPagesTitle => '宽屏显示两页';
  @override
  String get epubHyphenateTitle => '断字';
  @override
  String get epubHyphenateMissing => '此书的语言不支持';
  @override
  String get epubIndentTitle => '首行缩进';
  @override
  String get epubWeightTitle => '文字粗细';
  @override
  String get epubWeightOnlyLiterata => '仅限 Literata';
  @override
  String get epubTabText => '文字';
  @override
  String get epubTabParagraphs => '段落';
  @override
  String get epubTabPage => '页面';
  @override
  String get epubLetterSpacingTitle => '字母间距';
  @override
  String get epubWordSpacingTitle => '单词间距';
  @override
  String get epubLineSpacingTitle => '行距';
  @override
  String get epubParagraphSpacingTitle => '段落间距';
  @override
  String get epubMarginTitle => '页边距';
  @override
  String get epubColumnAsNotes => '与笔记相同';
  @override
  String get epubJustifyTitle => '两端对齐';
  @override
  String get epubSpacingNone => '无';
  @override
  String get epubResetTab => '重置此标签页';
  @override
  String get epubColumnFull => '文字已占满屏幕';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '全书 $percent% · 第 $chapter 章，共 $chapters 章';
  @override
  String epubProgressTime(String chapter, String book) =>
      '本章 ≈ $chapter · 全书 ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes 分钟' : '$hours 小时 $minutes 分钟';
  @override
  String get epubProgressShowBook => '显示全书进度';
  @override
  String get epubProgressShowTime => '显示剩余时间';
  @override
  String get epubProgressShowChapter => '显示本章进度';
  @override
  String get epubMoreTooltip => '本书的更多操作';

  @override
  String get epubEditAction => '编辑文本';

  @override
  String get epubEditFromHere => '从这里开始编辑';

  @override
  String get epubEditPreviousChapter => '上一章';

  @override
  String get epubEditNextChapter => '下一章';

  @override
  String get epubEditChecking => '正在检查这本书是否可以编辑…';

  @override
  String get epubEditNeedsLibrary => '请将这本书添加到资料库后再编辑。';

  @override
  String get epubEditProtected => '这本书受保护（DRM）：无法编辑。';

  @override
  String get epubEditSigned => '这本书由出版方签名：任何更改都会破坏签名。';

  @override
  String get epubEditUnsupportedZip => '这本书的文件结构无法安全地重新写入。';

  @override
  String get epubEditNotABook => '此文件不是 EPUB 图书。';

  @override
  String get epubEditUnreadable => '无法读取这本书以进行检查。';

  @override
  String epubEditLocked(String reason) => '只读：$reason';

  @override
  String epubEditChapterLocked(String reason) => '此章无法编辑：$reason';

  @override
  String epubEditChanged(int count) => count == 0 ? '没有更改' : '已更改 $count 段';

  @override
  String get epubEditDraftKept => '草稿已保存在此设备上';

  @override
  String epubEditStrip(int count) => '$count 段待保存';

  @override
  String get epubEditStripMerged => '你写下这些更改之后，这本书发生了变化。在文本相同的位置，更改已重新应用。';

  @override
  String get epubEditContinue => '继续编辑';

  @override
  String get epubEditDiscard => '放弃';

  @override
  String get epubEditDiscardTitle => '放弃更改？';

  @override
  String get epubEditDiscardBody => '这本书中尚未保存的更改将丢失。此操作无法撤销。';

  @override
  String epubEditUnplacedBanner(int count) => '有 $count 段无法放入已更改的书中';

  @override
  String get epubEditShow => '显示';

  @override
  String get epubEditUnplacedTitle => '无法放置的段落';

  @override
  String get epubEditUnplacedBody =>
      '你写下这些段落之后，这本书发生了变化。它们会保存在这里，直到你将其放到合适的位置或忽略它们。';

  @override
  String get epubEditCopy => '复制';

  @override
  String get epubEditDismiss => '忽略';

  @override
  String get epubEditBookChanged => '这本书自打开后在磁盘上发生了变化，正在重新读取。';

  @override
  String get epubEditLoadFailed => '无法打开此章进行编辑。';

  @override
  String epubEditEditorLabel(String chapter) => '正在编辑 $chapter';

  @override
  String get epubEditLineBreak => '段内换行';

  @override
  String get epubEditNewParagraph => '新段落';

  @override
  String get epubEditLeaveTitle => '要带着未保存的更改离开吗？';

  @override
  String get epubEditLeaveBody =>
      '你的更改尚未保存到书中。可以把它们作为草稿保留在此设备上，以便稍后继续；也可以放弃它们，放弃后无法撤销。';

  @override
  String get epubEditLeaveKeep => '保留草稿并离开';

  @override
  String get epubEditPreviousChange => '上一处更改';

  @override
  String get epubEditNextChange => '下一处更改';

  @override
  String get epubEditNoChangeToShow => '文本中没有可显示的内容：剩下的更改是你删除的段落。';

  @override
  String get epubEditReadTooltip => '返回阅读。你的更改会作为草稿保留在此设备上。';

  @override
  String get epubEditSaveTooltip => '先查看更改，然后保存到书中';

  @override
  String get epubEditCancelTooltip => '离开编辑器。如果有更改，由你选择如何处理。';

  @override
  String get epubReplaceTitle => '在书中替换';

  @override
  String epubReplaceFound(int hits, int chapters) => '$chapters 章中有 $hits 处匹配';

  @override
  String epubReplaceChosen(int count) => '已选 $count 处';

  @override
  String get epubReplaceChooseAll => '选择全部匹配';

  @override
  String get epubReplaceScope => '搜索标题、段落、列表项、引用和脚注；不搜索表格和代码。';

  @override
  String epubReplaceButton(int count) => '替换所选的 $count 处';

  @override
  String epubReplaceRow(String before, String after) => '“$before”改为“$after”';

  @override
  String epubReplaceDone(int count) => '已替换：$count。';

  @override
  String epubReplaceLeft(int count) => '未替换：$count';

  @override
  String get epubReplaceWhyLocked => '位于无法编辑的文本中';

  @override
  String get epubReplaceWhyChanged => '文本在此期间已更改';

  @override
  String get epubReplaceWhyEmpties => '段落将不剩任何内容';

  @override
  String get epubReplaceWhyLink => '链接将失去文字';

  @override
  String get epubReplaceWhyUnwritable => '这些字词无法写入该处';

  @override
  String get epubReplaceWhyUnopened => '无法打开该章';

  @override
  String get epubLockBytes => '其文本无法逐字节写回';

  @override
  String get epubLockNotXml => '该章结构不规范';

  @override
  String get epubLockNoBody => '该章没有正文';

  @override
  String get epubLockNotTraced => '在书中找不到它的位置';

  @override
  String get epubLockSeveralElements => '它由书中的多个元素组成';

  @override
  String get epubLockMergedCells => '含合并单元格的表格';

  @override
  String get epubLockNestedTable => '嵌套在表格中的表格';

  @override
  String get epubLockUnevenRows => '各行单元格数量不同的表格';

  @override
  String get epubLockSvg => '矢量图';

  @override
  String get epubLockFormula => '公式';

  @override
  String get epubLockForeign => '它含有文本无法保留的元素';

  @override
  String get epubLockMissingPicture => '书中没有的图片';

  @override
  String get epubLockCode => '代码';

  @override
  String get epubLockTerm => '定义列表中的术语';

  @override
  String get epubLockCallout => '提示框或图表';

  @override
  String get epubLockTextAfterList => '嵌套列表之后的文字';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML 块';

  @override
  String get epubLockLinkDefinition => '链接定义';

  @override
  String get epubLockColumns => '列';

  @override
  String get epubLockAppBlock => '书无法容纳的块';

  @override
  String get epubLockContents => '本书的目录';

  @override
  String epubFailNotStorable(String what) => '书无法存储此内容：$what。';

  @override
  String get epubFailNoteAdded => '无法添加脚注：章节的脚注属于整本书。';

  @override
  String get epubFailNoteStillCited => '脚注的文本被移除了，但该章仍在引用它。';

  @override
  String get epubFailDanglingNote => '存在对一个不存在的脚注的引用。';

  @override
  String get epubFailTableColumns => '无法添加或删除表格的列。';

  @override
  String get epubFailTableAlignment => '无法为表格的列设置对齐方式。';

  @override
  String get epubFailTaskBox => '无法为列表项添加或移除复选框。';

  @override
  String get epubFailKindChange => '无法将块改成这种类型的块。';

  @override
  String get epubFailNoPlace => '该章中没有位置放置这个块。';

  @override
  String get epubFailFormatting => '无法更改此段落的格式。';

  @override
  String get epubFailRunsMerge => '移除它会使前后的文本合并成一个段落。';

  @override
  String get epubFailItemShape => '一个列表项或脚注只能包含一个块。';

  @override
  String get epubFailEmptyChapter => '该章将不剩任何文本。';

  @override
  String get epubFailUnreadable => '无法安全地读取书中的一个块。';

  @override
  String get epubFailMismatch => '该章无法按写入的内容读回。';

  @override
  String get epubFailMalformed => '该章结构将不规范。';

  @override
  String get epubEditElsewhere => '这本书正在别处编辑。';

  @override
  String epubReviewTitleIn(int count, String book) => '“$book” 中有 $count 段已更改';

  @override
  String get epubReviewWorking => '正在读取你的更改…';

  @override
  String get epubReviewKindChanged => '已更改';

  @override
  String get epubReviewKindReformatted => '格式已更改';

  @override
  String get epubReviewKindAdded => '已添加';

  @override
  String get epubReviewKindRemoved => '已移除';

  @override
  String get epubReviewKindMoved => '已移动';

  @override
  String get epubReviewBefore => '之前';

  @override
  String get epubReviewAfter => '之后';

  @override
  String get epubReviewUndo => '撤销此更改';

  @override
  String epubReviewHintFollow(int count) => '你笔记中的 $count 个标记会更新';

  @override
  String epubReviewHintLost(int count) => '$count 个标记保留在各自的笔记中，但书中已没有位置';

  @override
  String epubReviewHighlights(int count) => '$count 处高亮跟随文本';

  @override
  String epubReviewAnnotations(int count) => '$count 条批注跟随文本';

  @override
  String epubReviewBookmarks(int count) => '$count 个书签跟随文本';

  @override
  String epubReviewLinks(int count) => '指向本书的 $count 个链接会更新';

  @override
  String epubReviewLost(int count) => '$count 段文字在书中已没有位置。它们的高亮保留在笔记中。';

  @override
  String epubReviewLostItem(String note, String quote) => '$note：“$quote”';

  @override
  String epubReviewQuotesKept(int count) => '你在笔记中改过的 $count 处引用保持原样。';

  @override
  String epubReviewUnread(int count) => '有 $count 篇笔记无法读取。保存时会再试一次。';

  @override
  String get epubReviewTrash => '原来的书会放入回收站，你可以从那里恢复。';

  @override
  String epubReviewSyncSize(String size) => '同步将重新发送整个文件（$size）。';

  @override
  String get epubReviewNoTrash => '回收站已关闭：无法回到原来的书。';

  @override
  String get epubReviewNoTrashConfirm => '无退路地保存';

  @override
  String get epubReviewCannot => '无法写入此段落';

  @override
  String get epubReviewGoTo => '转到该段落';

  @override
  String get epubReviewSave => '保存到书中';

  @override
  String get epubReviewDiscardAll => '全部放弃';

  @override
  String get epubReviewKeepWriting => '继续写';

  @override
  String get epubCoverMenu => '设置封面…';

  @override
  String get epubCoverTitle => '设置封面';

  @override
  String get epubCoverCurrent => '当前封面';

  @override
  String get epubCoverNew => '新封面';

  @override
  String get epubCoverChoose => '选择图片…';

  @override
  String get epubCoverFromLibrary => '从资料库…';

  @override
  String get epubCoverPaste => '粘贴图片';

  @override
  String get epubCoverLink => '图片地址';

  @override
  String get epubCoverClipboardEmpty => '剪贴板中没有图片。';

  @override
  String get epubCoverNotAPicture => '这不是 Niman 能读取的图片。';

  @override
  String get epubCoverTooLarge => '这张图片太大。';

  @override
  String get epubRewriteUnsaved => '这本书正在编辑，或有尚未保存的更改。请先保存或放弃更改，然后重试。';

  @override
  String get epubRewriteChangedOnDisk => '这本书在此期间在磁盘上发生了变化，没有写入任何内容。请重试。';

  @override
  String get epubCoverSet => '封面已设置。';

  @override
  String get epubCoverSetTrash => '封面已设置。原来的书在回收站中。';

  @override
  String get epubDetailsMenu => '编辑详情…';

  @override
  String get epubDetailsTitle => '编辑详情';

  @override
  String get epubDetailsTitleMissing => '书必须有书名。';

  @override
  String get epubDetailsAddAuthor => '添加作者';

  @override
  String get epubDetailsSortedAs => '排序名称';

  @override
  String get epubDetailsNumber => '编号';

  @override
  String get epubDetailsNumberWrong => '请输入数字，例如 3 或 2.5。';

  @override
  String get epubDetailsYear => '年份';

  @override
  String get epubDetailsYearWrong => '请用数字输入年份，例如 1923。';

  @override
  String get epubDetailsPublisher => '出版社';

  @override
  String get epubDetailsLanguageWrong => '请输入语言代码，例如 zh、en 或 pt-BR。';

  @override
  String epubDetailsIdentifier(String id) => '标识符：$id';

  @override
  String get epubDetailsSubjects => '主题';

  @override
  String get epubDetailsAddSubject => '添加主题';

  @override
  String get epubDetailsDescriptionNote => '这段简介带有格式，修改后格式会丢失。';

  @override
  String get epubDetailsSavedTrash => '已保存到书中。原来的书在回收站中。';

  @override
  String get epubContentsDamaged => '这本书的目录所在的文件有错误，无法编辑。';

  @override
  String get epubContentsEdit => '编辑目录';

  @override
  String get epubContentsNone => '这本书没有目录。';

  @override
  String get epubContentsAddHere => '在此处添加条目';

  @override
  String get epubContentsFind => '查找正文中的标题';

  @override
  String get epubContentsNoHeadings => '正文中没有尚未列入目录的标题。';

  @override
  String get epubContentsNote => '删除条目不会删除章节：正文、高亮和链接都留在原处。';

  @override
  String get epubContentsNotShown => '阅读时不显示：没有标题，或没有可打开的位置。';

  @override
  String get epubContentsFromText => '来自正文';

  @override
  String get epubContentsDiffers => '这本书有两份目录，分别供新旧阅读器使用，内容并不一致。保存后就会一致。';

  @override
  String get epubContentsOnlyStart => '这一章内无法做标记，因此条目会打开章节开头。';

  @override
  String get epubContentsEmpty => '目录至少需要一个条目。';

  @override
  String epubContentsLevel(int level) => '第 $level 级';

  @override
  String get shelfDescriptionMore => '展开';

  @override
  String get shelfDescriptionLess => '收起';

  @override
  String get epubReviewUnplacedNote => '未放置：保留在你的草稿中';

  @override
  String get epubReviewEmpty => '没有可保存的内容。';

  @override
  String get epubReviewBroken => '无法检查这些更改。';

  @override
  String get epubReviewBrokenChanged => '这本书在磁盘上已更改。请返回编辑器：书将重新读取。';

  @override
  String get epubSaving => '正在保存…';

  @override
  String get epubSaved => '已保存到书中。';

  @override
  String get epubSaveChanged => '你写作期间，这本书在磁盘上发生了变化。你的更改已应用到它的新文本：请检查后再次保存。';

  @override
  String get epubSaveUnverified => '新书与旧书不一致，因此没有做任何更改。';

  @override
  String get epubSaveRefused => '这本书已无法再编辑，因此没有做任何更改。';

  @override
  String get epubSaveUnwritable => '无法写入这本书：空间不足或没有权限。没有做任何更改。';

  @override
  String get epubSaveStale => '检查更改期间文本发生了变化。请检查后再次保存。';

  @override
  String epubSavedNotesFailed(int count) => '书已保存，但有 $count 篇笔记无法更新。';

  @override
  String get epubSaveTryAgain => '重试';

  @override
  String get epubSaveUnexpected => '无法保存这本书。没有任何更改；详细信息在日志中。';

  @override
  String get epubShowControlsHint => '显示控制栏';
  @override
  String get epubStatusClockTitle => '全屏时间';
  @override
  String get epubStatusBatteryTitle => '全屏电池';
  @override
  String get epubStatusSubtitle => '全屏阅读图书时';

  // Books: read aloud (#1276).
  @override
  String get readAloud => '朗读';
  @override
  String get readAloudFromHere => '从这里朗读';
  @override
  String get readAloudStop => '停止朗读';
  @override
  String get readAloudPrevious => '上一段';
  @override
  String get readAloudNext => '下一段';
  @override
  String get readAloudPause => '暂停';
  @override
  String get readAloudResume => '继续';
  @override
  String readAloudSpeed(String speed) => '语速 $speed';
  @override
  String get readAloudSpeedTitle => '语速';
  @override
  String get readAloudVoice => '语音';
  @override
  String get readAloudVoiceTitle => '语音和语速';
  @override
  String readAloudVoiceNumber(int n) => '语音 $n';
  @override
  String get readAloudDefault => '默认语音';
  @override
  String get readAloudLanguage => '语言';
  @override
  String get readAloudFromBook => '来自本书';
  @override
  String get readAloudOnDevice => '设备上';
  @override
  String get readAloudNeedsNetwork => '需要网络';
  @override
  String readAloudListen(String voice) => '试听：$voice';
  @override
  String get readAloudSettings => '文字转语音设置';
  @override
  String get readAloudBackToVoice => '回到朗读位置';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · 第 $paragraph/$paragraphs 段';
  @override
  String get readAloudPaused => '已暂停';
  @override
  String get readAloudDeviceVoice => '设备语音';
  @override
  String readAloudNoVoiceTitle(String language) => '没有 $language 语音';
  @override
  String readAloudNoVoiceBody(String language) =>
      '这本书是 $language 的，但设备上没有该语言的语音。你可以在系统的文字转语音设置中安装一个，或使用默认语音朗读。';
  @override
  String get readAloudUseDefault => '使用默认语音';
  @override
  String get readAloudInstallVoice => '安装语音';
  @override
  String get readAloudSample => '这个语音是这样朗读的。';
  @override
  String get readAloudChannel => '朗读';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => '链接格式';
  @override
  String get linkTypeSubtitle => '编辑器链接按钮插入的内容';
  @override
  String get linkTypeWikilink => '维基链接';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => '重命名或移动后更新链接';
  @override
  String get linkUpdateSubtitle => '指向被重命名或移动的笔记或文件夹的链接如何处理';
  @override
  String get linkUpdateAutomatic => '自动';
  @override
  String get linkUpdateAsk => '每次询问';
  @override
  String get linkUpdateNever => '从不';
  @override
  String get linkUpdateAskTitle => '更新链接？';
  @override
  String linkUpdateAskBody(int notes) => '链接到被移动内容的笔记：$notes 篇。要更新它们的链接吗？';
  @override
  String get linkUpdateConfirm => '更新';
  @override
  String get linkUpdateKeep => '保持原样';
  @override
  String get newItemLocationTitle => '新笔记和文件夹创建在';
  @override
  String get newItemLocationRoot => '库根目录';
  @override
  String get newItemLocationOpenNote => '已打开笔记所在的文件夹';
  @override
  String get indentWidthTitle => '缩进宽度';
  @override
  String get indentWidthSubtitle => '编辑器每级缩进添加的空格数';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => '语言';
  @override
  String get languageSubtitle => '应用自身文字的语言';
  @override
  String get languageSystem => '跟随系统';
  @override
  String get weekStartTitle => '每周第一天';
  @override
  String get weekStartSubtitle => '日历每周从哪一天开始。默认跟随系统；在此选择的日期适用于该资料库的所有设备。';
  @override
  String get weekStartSystem => '系统';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => '添加条目';
  @override
  String get listAddTooltip => '添加条目';
  @override
  String get listEmpty => '还没有条目';
  @override
  String get listDragHandleLabel => '重新排列条目';
  @override
  String get shoppingListName => '购物清单';
  @override
  String get checklistName => '核对清单';
  @override
  String get shoppingQuantityLabel => '数量';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => '还没有录音';
  @override
  String get audioRecord => '录音';
  @override
  String get audioStop => '停止';
  @override
  String get audioPlay => '播放';
  @override
  String get audioDelete => '删除录音';
  @override
  String get audioImport => '导入音频文件';
  @override
  String get audioRecording => '正在录音…';
  @override
  String get audioPermissionDenied => '麦克风权限被拒绝 — 录音需要此权限。';
  @override
  String get newAudioNoteTitle => '新建语音笔记';
  @override
  String get newAudioNoteDefault => '我的录音';
  @override
  String get showAudioTooltip => '显示录音';
  @override
  String get audioMessageHint => '添加备注…';
  @override
  String get audioSend => '发送';
  @override
  String get audioRename => '重命名录音';
  @override
  String get audioDescriptionHint => '描述此录音…';
  @override
  String get audioEditDescription => '编辑描述';
  @override
  String get audioCopyDescription => '复制描述';
  @override
  String get audioDescriptionCopied => '描述已复制';
  @override
  String get audioDeleteNote => '删除备注';
  @override
  String get audioEditNote => '编辑备注';
  @override
  String get audioPause => '暂停';
  @override
  String get audioSpeed => '播放速度';
  @override
  String get audioEditTitle => '编辑标题';
  @override
  String get audioTitleHint => '为这段录音添加标题…';
  @override
  String audioUntitled(int n) => '录音 $n';
  @override
  String get audioMoreActions => '更多操作';
  @override
  String get audioDiscardRecording => '放弃录音';
  @override
  String get audioPauseRecording => '暂停录音';
  @override
  String get audioResumeRecording => '继续录音';
  @override
  String get audioRecordingPaused => '已暂停';
  @override
  String get audioSavingRecording => '正在保存…';

  @override
  String get audioSlideUpToLock => '上滑锁定';
  @override
  String get audioPlayFailed => '无法播放此音频';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => '快速笔记';
  @override
  String get trayOpen => '打开 Niman';
  @override
  String get trayQuit => '退出';
  @override
  String get closeToTrayTitle => '关闭到托盘';
  @override
  String get closeToTraySubtitle => '窗口的 × 会隐藏 Niman 并让它继续运行，提醒仍会响。退出请用托盘菜单。';
  @override
  String get shortcutNewTodo => '新建待办';
  @override
  String get shortcutNewNote => '新建笔记';
  @override
  String get shortcutNewList => '新建列表';
  @override
  String get shortcutNewAudio => '新建语音笔记';
  @override
  String get shortcutToggleSidebar => '显示或隐藏文件树';
  @override
  String get shortcutCloseTab => '关闭当前笔记';
  @override
  String get shortcutReopenTab => '重新打开已关闭的标签页';
  @override
  String get shortcutNextTab => '下一个打开的笔记';
  @override
  String get shortcutPreviousTab => '上一个打开的笔记';
  @override
  String get shortcutNoteBack => '后退';
  @override
  String get shortcutNoteForward => '前进';
  @override
  String get shortcutEditorSection => '编辑器内';
  @override
  String get shortcutFormatSection => '格式';
  @override
  String get shortcutCursorSection => '光标与选择';
  @override
  String get cursorWordLeft => '向左移动一个词';
  @override
  String get cursorWordRight => '向右移动一个词';
  @override
  String get cursorRowStart => '显示行的开头';
  @override
  String get cursorRowEnd => '显示行的末尾';
  @override
  String get cursorLineStart => '行首';
  @override
  String get cursorLineEnd => '行尾';
  @override
  String get cursorNoteStart => '笔记开头';
  @override
  String get cursorNoteEnd => '笔记末尾';
  @override
  String get cursorParagraphUp => '上一段';
  @override
  String get cursorParagraphDown => '下一段';
  @override
  String get cursorPageUp => '向上翻页';
  @override
  String get cursorPageDown => '向下翻页';
  @override
  String get cursorDeleteWordBefore => '删除前一个词';
  @override
  String get cursorDeleteWordAfter => '删除后一个词';
  @override
  String get cursorDeleteToLineStart => '删除到行首';
  @override
  String get cursorDeleteToLineEnd => '删除到行尾';
  @override
  String cursorSelect(String what) => '选择：$what';
  @override
  String get shortcutFind => '查找';
  @override
  String get shortcutReplace => '查找并替换';
  @override
  String get shortcutSavingNote => '修改会自动保存：没有保存快捷键。';

  // Editor status bar.
  @override
  String get noteStatusLoading => '加载中…';
  @override
  String get noteStatusSaving => '保存中…';
  @override
  String get noteStatusUnsaved => '未保存';
  @override
  String get noteStatusSaved => '已保存';
  @override
  String get noteStatusError => '错误';
  @override
  String get noteStatusSaveFailed => '未保存 · 重试';
  @override
  String get noteSaveFailedSnack => '无法保存此笔记。Niman 将会重试。';
  @override
  String get noteStatusGone => '磁盘上已不存在 · 重新保存';
  @override
  String get noteGoneSnack => '此笔记已不在磁盘上。其文本仍保留在此，点按状态即可重新保存。';
  @override
  String noteHeldSaveFailed(String name) => '无法保存“$name”。其文本仍保留在内存中。';
  @override
  String get noteChangedOnDisk => '另一个程序修改了此笔记。该版本已保存在历史记录中。';
  @override
  String get noteNotText => '此文件不是文本笔记，因此 Niman 无法在此显示。';
  @override
  String get noteReadAsWindows1252 =>
      '此文件不是 UTF-8 编码，因此按 Windows-1252 读取。保存时将以 UTF-8 写入。';
  @override
  String get noteLoadFailed => '无法打开此笔记。';
  @override
  String get noteLoadMissing => '此笔记的文件已不在磁盘上。';
  @override
  String get noteLoadDenied => 'Niman 无权读取此笔记。';
  @override
  String get noteLoadLocked => '另一个程序正在使用此笔记。请稍后再试。';
  @override
  String wordCount(int count) => '$count 词';
  @override
  String wordGoalTooltip(int count, int goal) => '字数目标: $count / $goal';
  @override
  String get outlineTooltip => '大纲';
  @override
  String get outlineNoHeadings => '没有标题';
  @override
  String get outlineNoTitle => '（无标题）';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => '粗体';
  @override
  String get toolbarItalic => '斜体';
  @override
  String get toolbarStrikethrough => '删除线';

  @override
  String get toolbarHighlight => '高亮';
  @override
  String get toolbarSuperscript => '上标';
  @override
  String get toolbarUnderline => '下划线';
  @override
  String get toolbarLink => '链接';
  @override
  String get toolbarCode => '代码块';
  @override
  String get toolbarImage => '插入图片';
  @override
  String get toolbarTable => '表格';

  @override
  String get toolbarColumns => '分栏';

  @override
  String get columnsLeft => '左栏';

  @override
  String get columnsRight => '右栏';
  @override
  String get tableRow => '行';
  @override
  String get tableColumn => '列';
  @override
  String get tableAddRowAbove => '在上方插入行';
  @override
  String get tableAddRowBelow => '在下方插入行';
  @override
  String get tableMoveRowUp => '上移行';
  @override
  String get tableMoveRowDown => '下移行';
  @override
  String get tableDuplicateRow => '复制行';
  @override
  String get tableDeleteRow => '删除行';
  @override
  String get tableAddColumnLeft => '在左侧插入列';
  @override
  String get tableAddColumnRight => '在右侧插入列';
  @override
  String get tableMoveColumnLeft => '左移列';
  @override
  String get tableMoveColumnRight => '右移列';
  @override
  String get tableAlignLeft => '左对齐';
  @override
  String get tableAlignCenter => '居中';
  @override
  String get tableAlignRight => '右对齐';
  @override
  String get tableDuplicateColumn => '复制列';
  @override
  String get tableDeleteColumn => '删除列';
  @override
  String get tableSortAscending => '按列排序 (A → Z)';
  @override
  String get tableSortDescending => '按列排序 (Z → A)';
  @override
  String get tableAddRow => '添加行';
  @override
  String get tableAddColumn => '添加列';
  @override
  String get cheatsheetTitle => 'Markdown 速查表';
  @override
  String get cheatsheetCopy => '复制';
  @override
  String get cheatsheetCopied => '已复制';
  @override
  String get copyCode => '复制代码';
  @override
  String get codeCopied => '代码已复制';
  @override
  String get cheatsheetInsert => '插入到笔记';
  @override
  String get cheatHeadings => '标题';
  @override
  String get cheatEmphasis => '粗体、斜体、删除线';
  @override
  String get cheatHtmlFormats => '下划线、上标、下标';
  @override
  String get cheatLists => '列表';
  @override
  String get cheatChecklists => '复选框列表';
  @override
  String get cheatQuotes => '引用';

  @override
  String get cheatCallouts => '标注块';
  @override
  String get cheatLinks => '链接';
  @override
  String get cheatWikilinks => '指向笔记的链接';
  @override
  String get cheatEmbeds => '图片与嵌入';
  @override
  String get cheatTags => '标签';
  @override
  String get cheatInlineCode => '句中代码';
  @override
  String get cheatCodeBlocks => '代码块';
  @override
  String get cheatMath => '数学公式';
  @override
  String get cheatTables => '表格';

  @override
  String get cheatColumns => '分栏';
  @override
  String get cheatFootnotes => '脚注';
  @override
  String get cheatRule => '水平线';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB 元数据';
  @override
  String get cheatTemplates => '模板占位符';
  @override
  String get menuAddLink => '添加链接';
  @override
  String get menuAddExternalLink => '添加外部链接';
  @override
  String get menuOpenLink => '打开链接';
  @override
  String get menuCopyLink => '复制链接';
  @override
  String get menuFormat => '格式';
  @override
  String get menuParagraph => '段落';
  @override
  String get menuInsert => '插入';
  @override
  String get menuBody => '正文';
  @override
  String get formatSubscript => '下标';
  @override
  String get formatInlineCode => '代码';
  @override
  String get insertFootnote => '脚注';
  @override
  String get insertCallout => '标注块';
  @override
  String get insertRule => '水平线';
  @override
  String get insertCodeBlock => '代码块';
  @override
  String get insertMathBlock => '数学块';
  @override
  String get menuHeadingWord => '标题';
  @override
  String get toolbarHeading => '标题';
  @override
  String get toolbarList => '列表';
  @override
  String get toolbarOrderedList => '编号列表';
  @override
  String get toolbarChecklist => '复选框列表';
  @override
  String get toolbarQuote => '引用';
  @override
  String get toolbarIndent => '增加缩进';
  @override
  String get toolbarOutdent => '减少缩进';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => '工具';
  @override
  String get formatPanelOpen => '格式面板';
  @override
  String get toolbarInlineMath => '行内公式';
  @override
  String get toolbarEmbedNote => '嵌入笔记';
  @override
  String get formatPanelBack => '返回键盘';
  @override
  String get formatPanelBody => '正文';
  @override
  String get formatPanelImage => '图片';
  @override
  String get formatPanelNoImage => '不属于任何资料库时，无处存放图片副本';
  @override
  String get editorToolsTitle => '编辑器工具';
  @override
  String get toolCountListTitle => '统计列表';
  @override
  String get toolCountListSubtitle => '把各行列出的内容汇总成清单';
  @override
  String get toolCountListNeedsList => '这条笔记里没有可统计的列表';
  @override
  String get tallySourceLabel => '列表';
  @override
  String get tallyCutLabel => '每行读作';
  @override
  String get tallyCutDash => '名称 - 值';
  @override
  String get tallyCutColon => '名称: 值';
  @override
  String get tallyCutCommas => '逗号分隔的值';
  @override
  String get tallyCutWhole => '整行作为一个值';
  @override
  String get tallySortLabel => '排序';
  @override
  String get tallySortCount => '最多的在前';
  @override
  String get tallySortAlphabetical => '按字母顺序';
  @override
  String get tallySortFirstSeen => '按列表顺序';
  @override
  String get tallyInsert => '插入';
  @override
  String get tallyUpdate => '更新';
  @override
  String get tallyNothingToCount => '这里没有可统计的内容';
  @override
  String get headingDialogTitle => '标题级别';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => '编辑器工具栏';
  @override
  String get toolbarSettingsHint => '拖动以重新排列；眼睛图标显示或隐藏按钮。';
  @override
  String get toolbarShowButton => '显示';
  @override
  String get toolbarHideButton => '隐藏';
  @override
  String get toolbarResetOrder => '恢复默认顺序';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => '显示预览';
  @override
  String get showEditorTooltip => '显示编辑器';
  @override
  String get noteModeEdit => '编辑';
  @override
  String get noteModeRead => '阅读';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => '搜索笔记';
  @override
  String get searchModeWords => '词语';
  @override
  String get searchModeContains => '包含';
  @override
  String get searchEmptyHint =>
      '输入以搜索资料库。可添加 #标签、in:文件夹、status:draft 等筛选；点击 ? 按钮查看语法';
  @override
  String get searchTooShortHint => '请至少输入 2 个字符';
  @override
  String get searchBooksTitle => '在 PDF 和书籍中搜索';
  @override
  String get searchBooksSubtitle =>
      '在后台读取资料库中 PDF 和 EPUB 的文字，以便搜索能找到它们。需要几分钟到几小时，词语只保存在此设备上的一个文件中。';
  @override
  String searchBooksProgress(int done, int total) => '已读取的书籍: $done / $total';
  @override
  String searchBooksUnreadable(int count) => '无法读取: $count';
  @override
  String get searchBooksNone => '资料库中没有 PDF 或 EPUB';
  @override
  String get searchNoMatches => '没有匹配结果';
  @override
  String get searchLoadMore => '显示更多';
  @override
  String get searchFiltersTooltip => '筛选';
  @override
  String get searchFilterTag => '标签';
  @override
  String get searchFilterFolder => '文件夹';
  @override
  String get searchFilterModifiedSince => '修改于此后';
  @override
  String get searchFilterModifiedBefore => '修改于此前';
  @override
  String get searchFilterCreatedSince => '创建于此后';
  @override
  String get searchFilterCreatedBefore => '创建于此前';
  @override
  String get searchFilterHasLinks => '有链接';
  @override
  String get searchFilterHasTasks => '有未完成的任务';
  @override
  String get searchFilterType => '笔记类型';
  @override
  String get searchFilterLinksTo => '链接到';
  @override
  String get searchOrderRelevance => '相关性';
  @override
  String get searchHelpTitle => '搜索语法';
  @override
  String get searchHelpWords => '两个词都要有；最后一个词也可作词首';
  @override
  String get searchHelpPhrase => '精确短语';
  @override
  String get searchHelpNot => '不含该词';
  @override
  String get searchHelpOr => '二者之一（OR 须大写）';
  @override
  String get searchHelpTag => '带有该标签';
  @override
  String get searchHelpField => '前置元数据字段（status = draft 也可以）';
  @override
  String get searchHelpFolder => '在文件夹内';
  @override
  String get searchHelpDates => '修改或创建时间：年、月或日，可用 > < >= <=';
  @override
  String get searchHelpCompare => '按属性中的数字或日期筛选笔记，也可用 18..30';
  @override
  String get searchHelpSort => '按属性排序；加减号则最大的在前';
  @override
  String get searchHelpLinks => '含有指向其他笔记的链接';
  @override
  String get searchHelpType => '该类型的笔记';
  @override
  String get searchHelpLinksTo => '链接到该笔记的笔记';
  @override
  String get searchHelpNotes => 'OR 连接两个词或两个筛选；位于词和筛选之间时，它只是单词 OR。';
  @override
  String get searchInFolderAction => '在此文件夹中搜索';
  @override
  String get searchRecentTitle => '最近的搜索';
  @override
  String get searchSavedTitle => '已保存的搜索';
  @override
  String get searchRemoveRecent => '从最近的搜索中移除';
  @override
  String get searchSaveQuery => '保存此搜索';
  @override
  String get searchUnsaveQuery => '从已保存的搜索中移除';
  @override
  String get searchSavedMoveToTop => '移到顶部';
  @override
  String get searchStop => '停止';
  @override
  String searchScanning(int scanned, int total) =>
      '正在搜索… $scanned / $total 条笔记';
  @override
  String searchShowingFirst(int shown, int total) => '显示前 $shown 项，共 $total 项';
  @override
  String searchTasksAndEvents(int count) => '任务和事件 · $count';
  @override
  String searchInBooks(int count) => '书籍中 · $count';
  @override
  String searchBookPage(String page) => '第$page页';
  @override
  String searchNotes(int count) => '笔记 · $count';
  @override
  String searchMatches(int count) => '$count 处匹配';
  @override
  String searchMatchesAtLeast(int count) => '$count+ 处匹配';
  @override
  String get searchMatchesFurther => '后面还有匹配';
  @override
  String get searchLookingInIndex => '正在查找索引中的词…';
  @override
  String get searchInsideWords => '没有找到完整的词——显示词内的匹配项';
  @override
  String get searchNoWholeWords => '没有找到完整的词';
  @override
  String get searchInsideWordsScan => '在词内搜索（会读取每条笔记）';
  @override
  String searchDidYouMean(String text) => '您是不是想找：$text？';
  @override
  String searchGoal(String scope) => '$scope 的目标';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => '替换…';
  @override
  String get replaceInNoteAction => '在此笔记中替换…';
  @override
  String get replaceInThisNote => '在此笔记中替换';
  @override
  String get replaceWithLabel => '替换为';
  @override
  String get replaceCaseSensitive => '区分大小写';
  @override
  String get replaceWholeWordsHint => '只替换整词的完全匹配';
  @override
  String get replaceConfirm => '替换';
  @override
  String get replaceCancel => '关闭';
  @override
  String get replaceUnavailable => '替换功能当前不可用';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint => '替换文本的每一处出现，包括单词内部';
  @override
  String get replaceRegexHint => r'表达式逐行读取；$1 插入一个分组';
  @override
  String replaceRegexInvalid(String message) => '不是有效的表达式：$message';

  @override
  String get replaceRegexEmpty => '该表达式可能不匹配任何文本，会在所有位置替换：请让它匹配一些文本';
  @override
  String replaceScopeCapped(int count) => '在找到的前 $count 篇笔记中：预览到此为止，替换会涉及每一篇笔记';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => '在笔记中查找';
  @override
  String get editorFindHint => '查找';
  @override
  String get editorReplaceHint => '替换';
  @override
  String get editorFindCaseTooltip => '区分大小写';
  @override
  String get editorFindWholeWordTooltip => '全字匹配';
  @override
  String get editorFindRegexTooltip => '正则表达式';
  @override
  String get editorFindInSelectionTooltip => '在选区内';
  @override
  String get editorFindPreserveCaseTooltip => '保留大小写';
  @override
  String get editorFindInvalidPattern => '无效的模式';
  @override
  String get editorFindPreviousTooltip => '上一个匹配';
  @override
  String get editorFindNextTooltip => '下一个匹配';
  @override
  String get editorFindCloseTooltip => '关闭查找';
  @override
  String get readerFindListTooltip => '所有匹配项';
  @override
  String get readerContentsFilter => '筛选标题';
  @override
  String get editorFindReplaceModeTooltip => '替换模式';
  @override
  String get editorReplaceOneTooltip => '替换此匹配';
  @override
  String get editorReplaceAllTooltip => '替换全部';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => '标签';
  @override
  String get tagsTitle => '标签';
  @override
  String get tagsEmpty => '还没有标签 — 添加 #tag 或 frontmatter 标签';
  @override
  String get tagsBackTooltip => '返回搜索';
  @override
  String get tagsNotesEmpty => '没有带此标签的笔记';
  @override
  String tagsNotesCapped(int limit) => '只列出前 $limit 条 — 搜索该标签以缩小范围';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => '重命名标签';
  @override
  String get tagRenameField => '新名称';
  @override
  String tagRenameCount(int notes) => '将改写 $notes 篇笔记';
  @override
  String tagRenameMerge(String tag) => '#$tag 已存在：两个标签将被合并';
  @override
  String get tagRenameMergeAction => '合并';
  @override
  String get tagRenameInvalid => '标签由字母、数字、_ 和 - 组成，层级之间用 / 分隔';
  @override
  String tagRenameDone(String tag, int notes) => '已在 $notes 篇笔记中重命名为 #$tag';
  @override
  String tagRenameFailed(int failed) => '（$failed 篇无法写入）';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      '标题“$from”已改为“$to”：是否更新 $notes 篇笔记中的链接？';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '已重命名 $headings 个标题：是否更新 $notes 篇笔记中的链接？';
  @override
  String get headingLinksUpdate => '更新链接';
  @override
  String headingLinksDone(int notes) => '已更新 $notes 篇笔记中的链接';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => '未链接的提及';
  @override
  String get unlinkedMentionsEmpty => '没有其他笔记未加链接地提到本笔记';
  @override
  String get unlinkedMentionsLink => '加链接';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => '未找到链接目标';
  @override
  String get headingNotFoundTitle => '未找到标题';
  @override
  String get blockNotFoundTitle => '未找到区块';
  @override
  String get ambiguousLinkTitle => '有多篇笔记匹配';
  @override
  String get linksToNoteTitle => '指向本笔记的链接';
  @override
  String get linksToNoteEmpty => '还没有笔记链接到这里';
  @override
  String get linksToNoteEmbed => '嵌入';
  @override
  String get linksToNoteFurther => '在下文提及';
  @override
  String linksUpdating(int done, int total) => '正在更新链接：$done / $total';
  @override
  String get openLinkFailed => '无法打开链接';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => '笔记不存在';
  @override
  String missingNoteDialogBody(String path) => '创建"$path"？';

  // Task lists (T-TD-04).
  @override
  String get todoDone => '已完成';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => '所有日期';
  @override
  String get todoFilter => '筛选';
  @override
  String get todoNoTokens => '此列表中没有标记';
  @override
  String get todoEmptyOpen => '还没有待办任务';
  @override
  String get todoEmptyFiltered => '没有符合筛选的任务';
  @override
  String get todoTitle => '待办';
  @override
  String get todoAddTooltip => '添加任务';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt 格式';
  @override
  String get todoHelpTooltip => '格式帮助';
  @override
  String get todoHelpIntro =>
      '你的任务是一个纯文本文件，一行一个任务。Niman 替你写下语法，但'
      '一切都不藏：你可以在任何编辑器里改这个文件，Niman 会重新读入。';
  @override
  String get todoHelpFilesTitle => '两个文件';
  @override
  String get todoHelpFilesBody =>
      '未完成任务放在文库根目录的 todo.txt 里。完成时该行移入 done.txt，'
      '让 todo.txt 保持简短。如果一行已完成的任务又回到 todo.txt，Niman '
      '下次读取时会把它归档。';
  @override
  String get todoHelpLineTitle => '一行的结构';
  @override
  String get todoHelpLineBody => '描述之前的内容都是可选的，且按此顺序：';
  @override
  String get todoHelpDoneBody => '把任务标记为已完成。勾选复选框时由 Niman 写入。';
  @override
  String get todoHelpPriority => '从 (A) 到 (Z)';
  @override
  String get todoHelpPriorityBody => '优先级。A 最高。在列表中显示为徽章。';
  @override
  String get todoHelpDatesBody => '完成日期，然后是创建日期。只有一个日期时是创建日期，除非行以 x 开头。';
  @override
  String get todoHelpTokensTitle => '项目、上下文与标签';
  @override
  String get todoHelpTokensBody =>
      '描述中任何带有这些前缀的词都会变成可筛选的芯片。什么都不预设：'
      '你写了，标记就存在。';
  @override
  String get todoHelpProjectBody => '任务属于什么，例如 +厨房 或 +论文。';
  @override
  String get todoHelpContextBody => '在哪里或怎么做，例如 @家 或 @打电话。';
  @override
  String get todoHelpHashtagBody => '自由标签，覆盖上面两类没覆盖的东西。';
  @override
  String get todoHelpTagsTitle => '日期与提醒';
  @override
  String get todoHelpTagsBody =>
      '这些是 键:值 形式的标签。Niman 从任务窗口写入，'
      '并在行中任何位置读回。';
  @override
  String get todoHelpDueBody => '截止日期。决定彩色徽章和按日期的筛选。';
  @override
  String get todoHelpRemBody => '何时发送通知，使用本地时区。锁屏且应用未打开时也会触发。';
  @override
  String get todoHelpRemDesktop =>
      '在桌面端，到点时 Niman 必须处于运行状态：提醒只在应用打开时显示，'
      '应用关闭则不触发。';
  @override
  String get todoHelpOtherBody =>
      '原样保存，让其他 todo.txt 应用的标签能往返。Niman 不处理它们，'
      'rec: 在内：循环任务尚不会循环。';
  @override
  String get todoHelpEditTitle => '在 Niman 之外编辑';
  @override
  String get todoHelpEditBody =>
      '你没有碰过的任务会逐字节原样写回，奇怪的空格也一样。编辑一行，'
      'Niman 只把该行改写为规范形式，其余部分保持不动。';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => '添加任务';
  @override
  String get todoEditTitle => '编辑任务';
  @override
  String get todoDescriptionHint => '描述';
  @override
  String get todoCancel => '取消';
  @override
  String get todoSave => '保存';
  @override
  String get todoEditAction => '编辑';
  @override
  String get todoDeleteAction => '删除';
  @override
  String get todoSetDue => '设置截止日期';
  @override
  String get todoDueTomorrow => '明天';
  @override
  String get todoDueNextWeek => '一周后';
  @override
  String get todoPickDate => '选择日期…';
  @override
  String get todoQuickAddHint => '添加任务 — +项目 @情境 due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => '已过期';
  @override
  String get todoDueToday => '今天';
  @override
  String get todoDueNext7 => '未来 7 天';
  @override
  String get todoDueNoDate => '无日期';
  @override
  String get todoSectionLater => '稍后';
  @override
  String todoSectionPriority(String letter) => '优先级 $letter';
  @override
  String get todoSectionNoPriority => '无优先级';
  @override
  String get todoClearFilters => '清除';
  @override
  String todoFilteredCount(int shown, int total) => '$total 项中的 $shown 项';
  @override
  String todoFilterActive(int count) => '筛选 · $count';
  @override
  String todoDoneOn(String date) => '已完成 $date';
  @override
  String get todoRowDue => '截止';
  @override
  String get todoRowDueToday => '今天截止';
  @override
  String get todoSortTooltip => '排序';
  @override
  String get todoSortDue => '截止日期';
  @override
  String get todoSortPriority => '优先级';
  @override
  String get todoSortCreation => '创建日期';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => '无';
  @override
  String get todoMorePriorities => '更多…';
  @override
  String get todoPriorityTitle => '优先级';
  @override
  String get todoNoDueDate => '无截止日期';
  @override
  String get todoNoReminder => '无提醒';
  @override
  String get todoAddProject => '+ 项目';
  @override
  String get todoAddContext => '@ 上下文';
  @override
  String get todoAddHashtag => '# 标签';
  @override
  String get todoColumnProjects => '项目';
  @override
  String get todoColumnContexts => '上下文';
  @override
  String get todoColumnTags => '标签';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => '任务提醒';
  @override
  String get todoReminderChannelDescription => '为设置了提醒时间的任务发送的定时通知。';
  @override
  String get todoReminderBody => '任务提醒';
  @override
  String get todoReminderFallbackTitle => '任务提醒';
  @override
  String get todoReminderBlocked => '通知已关闭，提醒不会显示。';
  @override
  String get todoReminderBattery => 'Niman 的电池优化处于开启状态。系统可能让应用休眠，使待发送的提醒丢失。';
  @override
  String get todoReminderInexact => '此设备不允许精确闹钟，因此提醒在锁屏时可能晚几分钟到达。';
  @override
  String get reminderShowTokensTitle => '提醒通知中显示标签';
  @override
  String get reminderShowTokensSubtitle => '在通知中保留 +项目、@上下文 和 #标签。关闭后，只显示任务文字。';
  @override
  String get todoReminderFixAction => '打开设置';
  @override
  String get todoReminderDismissAction => '忽略';
  @override
  String get todoReminderDue => '截止';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => '好';
  @override
  String get actionCancel => '取消';
  @override
  String get actionDownload => '下载';
  @override
  String get actionCreate => '创建';
  @override
  String get actionNew => '新建';
  @override
  String get actionSave => '保存';
  @override
  String get actionClear => '清空';
  @override
  String get actionChoose => '选择';
  @override
  String get actionDelete => '删除';
  @override
  String get actionRename => '重命名';
  @override
  String get renameNameInvalid => '名称包含文件系统不接受的字符。';
  @override
  String renameNameTaken(String name) => '此文件夹中已有“$name”。';
  @override
  String get actionMove => '移动';
  @override
  String get actionDuplicate => '创建副本';
  @override
  String get saveAndClose => '保存并关闭';
  @override
  String get closeUnsavedTitle => '有未保存的更改';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '「${names.first}」有尚未保存的更改。关闭前保存吗？';
    }
    return '$names.length 篇笔记有尚未保存的更改。关闭前保存吗？';
  }

  @override
  String get closeSaveFailed => '无法保存；笔记保持打开。';
  @override
  String get actionRestore => '恢复';
  @override
  String get actionEmpty => '清空';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => '隐藏侧栏';
  @override
  String get showSidebarTooltip => '显示侧栏';
  @override
  String get windowMinimizeTooltip => '最小化';
  @override
  String get windowMaximizeTooltip => '最大化';
  @override
  String get windowRestoreTooltip => '还原';
  @override
  String get windowCloseTooltip => '关闭';
  @override
  String get tabFiles => '笔记';
  @override
  String get tabSearch => '搜索';
  @override
  String get tabSettings => '设置';
  @override
  String get quickNoteTitle => '快速笔记';
  @override
  String get treeEmpty => '还没有笔记';
  @override
  String get railHidePlace => '从侧栏隐藏';
  @override
  String get emptyLibraryTitle => '这里还什么都没有';
  @override
  String get emptyLibraryBody => '每篇笔记都是你所选文件夹中的一个 Markdown 文件。';
  @override
  String get emptyLibraryWrite => '写下第一篇笔记';
  @override
  String get emptyLibraryWriteHint => '起个名字，开始写作';
  @override
  String get emptyLibraryImportFolderHint => '也可以是 Obsidian 库';
  @override
  String get emptyLibraryImportNotion => '从 Notion 导入';
  @override
  String get emptyLibraryImportNotionHint => '从导出的文件';
  @override
  String get selectANote => '选择一篇笔记';
  @override
  String get showListTooltip => '显示列表';
  @override
  String get editRawTooltip => '编辑源码';

  @override
  String get sortLastModified => '最近修改';

  @override
  String get sortDateCreated => '创建日期';

  @override
  String get sortSize => '大小';

  @override
  String get sortAscending => '升序';

  @override
  String get sortDescending => '降序';
  @override
  String get viewList => '列表';
  @override
  String get viewGrid => '网格';
  @override
  String get viewGroup => '视图';
  @override
  String get folderUpTooltip => '向上 (Alt+向上)';
  @override
  String get breadcrumbMoreTooltip => '更多文件夹';
  @override
  String get libraryCrumb => '资料库';
  @override
  String folderEmpty(String name) => '$name 中暂无内容';
  @override
  String get folderEmptyHint => '点按 + 在此新建笔记或文件夹。';
  @override
  String get newNoteTitle => '新建笔记';
  @override
  String get newItemTooltip => '新建';
  @override
  String get closeMenuTooltip => '关闭';
  @override
  String get shellActionFailed => '无法完成该操作';
  @override
  String get newFolderTitle => '新建文件夹';
  @override
  String get newNoteSameFolder => '在同一文件夹中新建笔记';
  @override
  String get newFromTemplateSameFolder => '在同一文件夹中从模板新建';
  @override
  String trashOriginalPath(String path) => '原位置：$path';
  @override
  String get trashOriginalRoot => '\u4f4d\u4e8e\u6587\u5e93\u6839\u76ee\u5f55';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 \u4e2a\u9879\u76ee' : '$count \u4e2a\u9879\u76ee';
  @override
  String get newNoteHere => '在此新建笔记';
  @override
  String get newAudioNoteHere => '在此新建语音笔记';
  @override
  String get newSlidesHere => '在此新建幻灯片';
  @override
  String get newFlashcardsHere => '在此新建闪卡';
  @override
  String get newFolderHere => '在此新建文件夹';
  @override
  String get newListNoteTitle => '新建列表笔记';
  @override
  String get newListNoteDefault => '我的列表';
  @override
  String get setAsQuickNote => '设为快速笔记';
  @override
  String get currentQuickNote => '当前快速笔记';
  @override
  String pinnedSectionCount(int count) => '已置顶 · $count';
  @override
  String get templateFolderTitle => '模板文件夹';
  @override
  String get newFromTemplateTitle => '从模板新建';
  @override
  String get newFromTemplateHere => '在此从模板新建';
  @override
  String get templateOpenFailed => '无法打开模板';
  @override
  String get templateFormTitle => '填写模板';
  @override
  String get templateFormBacklink => '反链自';
  @override
  String get templateFormNoNote => '没有笔记';
  @override
  String get templateFormPickNote => '选择笔记';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => '模板占位符';
  @override
  String get templateHelpSubtitle => '日期、标题和其他待填值';
  @override
  String get quickNoteSubtitle => '快捷笔记选项卡打开的笔记';
  @override
  String get listFolderSubtitle => '新的任务列表';
  @override
  String get templateFolderSubtitle => '从模板新建的来源';
  @override
  String get attachmentsFolderSubtitle => '插入到笔记中的图片和音频';
  @override
  String get templateHelpIntro => '模板就是一篇带洞的普通笔记。从模板创建笔记会复制它的文字并填上洞。';
  @override
  String get templateHelpUnknown =>
      'Niman 不认识的占位符原样保留，让拼写错误在笔记中可见，而不是'
      '悄悄吞掉一行。';
  @override
  String get templateHelpValuesTitle => '值';
  @override
  String get templateHelpTitleBody => '将用于创建笔记的名称。';
  @override
  String get templateHelpDateBody => '今天，以及现在的时间。两者都接受格式：{{date:YYYY-MM-DD}}。';
  @override
  String get templateHelpNowBody => '日期和时间一起。';
  @override
  String get templateHelpUuidBody => '每次出现都不同的新标识符。';
  @override
  String get templateHelpCounterBody =>
      '按名称计数、跨重启保留的数字：第一篇笔记写 1，下一篇写 2。'
      '同一笔记中的同名写同一个数；可搭配 |pad:3。';
  @override
  String get templateHelpCursorBody =>
      '创建笔记时把光标放在这里；标记本身不写入。第一个标记生效，'
      '无筛选，仅限新建笔记 — 即使自动聚焦关闭，键盘也会弹出。';
  @override
  String get templateHelpDatesTitle => '书写日期';
  @override
  String get templateHelpDatesBody =>
      '这些代表格式中日期的一部分。其余都是字面量，包括单引号内的文字。'
      '月份和星期名称跟随应用语言。';
  @override
  String get templateHelpYear => '年：2026、26';
  @override
  String get templateHelpMonth => '月：03、3、三月、3月';
  @override
  String get templateHelpDay => '日：09、9、星期三、周三';
  @override
  String get templateHelpTime => '时、分、秒';
  @override
  String get templateHelpWeek => 'ISO 周与季度：11、11、1';
  @override
  String get templateHelpFiltersTitle => '过滤器';
  @override
  String get templateHelpFiltersBody => '值后面可以跟过滤器，从左到右依次应用。';
  @override
  String get templateHelpCaseBody => '大写、小写、以及每个词首字母大写 — 你自己大写的词保持原样。';
  @override
  String get templateHelpSlugBody => '文字用于构建维基链接的形式。';
  @override
  String get templateHelpPadBody => '去除两端空格；用零填充到指定宽度；值为空时使用兜底。';
  @override
  String get templateHelpShiftBody => '把日期偏移天、周、月或年 — 下周的课，上个月的归档。';
  @override
  String get templateHelpSnapBody => '把日期对齐到其周、月或年的开始或结束。';
  @override
  String get templateHelpAskTitle => '向你提问';
  @override
  String get templateHelpAskBody =>
      '创建笔记前会显示一个表单，每个问题一个输入框 — 如果模板需要，'
      '还会有一项反链。同一个标签出现两次算一个问题，其答案填入所有'
      '出现处 — 包括文件夹和文件名。';
  @override
  String get templateHelpAskFieldBody => '一个输入框；双冒号后面的文字是它的初始值。';
  @override
  String get templateHelpChoiceBody => '从逗号分隔的列表中选一个。';
  @override
  String get templateHelpWhereTitle => '笔记放在哪里';
  @override
  String get templateHelpWhereBody =>
      '这些不是文字：是指令，写在模板自身 frontmatter 的 niman: 块中。'
      '块执行后被移除，因此不会出现在笔记里。其值可以包含占位符。';
  @override
  String get templateHelpFolderBody => '创建笔记的文件夹，不存在时会自动创建。缺省时笔记落在你当前所在位置。';
  @override
  String get templateHelpFilenameBody => '笔记的名字。声明了它的模板不再询问名称。';
  @override
  String get templateHelpAppendBody => '笔记已存在时追加到它，而不是创建第二篇。这让一个月的会议变成一个文件。';
  @override
  String get templateHelpOpenBody =>
      '笔记已存在时发生什么：编辑器（默认）、预览、或不处理 — '
      '笔记存好，你留在原地。';
  @override
  String get templateHelpAroundTitle => '它从哪里来';
  @override
  String get templateHelpParentBody =>
      '在表单中选择的一篇笔记，默认建议当前屏幕上那篇；'
      '写 [[{{parent}}]] 生成反链。';
  @override
  String get templateHelpFolderValueBody => '笔记最终所在的文件夹。';
  @override
  String get templateHelpProjectBody => '创建笔记所在项目的文件夹；不在项目中时为空。';
  @override
  String get templateHelpClipboardBody => '剪贴板里的内容，以及笔记从另一篇发起时的编辑器选区。';
  @override
  String get templateHelpIncludeTitle => '复用一段内容';
  @override
  String get templateHelpIncludeBody =>
      '粘贴另一个模板，让十个模板共用同一份清单。先在模板文件夹中查找，'
      '.md 可以省略。它自己的问题并入同一个表单。';
  @override
  String get templateHelpExampleTitle => '完整示例';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ 没有模板「$path」';
  @override
  String includeCycle(String path) => '⚠ 「$path」包含自身';
  @override
  String includeTooDeep(String path) => '⚠ 「$path」嵌套过深';
  @override
  String get frontmatterTitle => '属性';
  @override
  String get frontmatterPanelTitle => '属性面板';
  @override
  String get frontmatterPanelSubtitle => '在笔记上方显示其属性。未打开前保持折叠。';

  @override
  String get frontmatterPanelInSourceTitle => '源码模式下的属性面板';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      '在源码文本上方也显示它，尽管 frontmatter 块在那里已经可见。';

  @override
  String get convertHtmlOnPasteTitle => '粘贴时转换 HTML';

  @override
  String get convertHtmlOnPasteSubtitle =>
      '从网页复制的文本会以 Markdown 形式粘贴。此时“粘贴为 Markdown”命令将粘贴纯文本。';
  @override
  String get smartTypographyTitle => '智能排版';
  @override
  String get smartTypographySubtitle =>
      '输入时，直引号会按笔记的语言变成排版引号，-- 变成短破折号，--- 变成长破折号，... '
      '变成省略号。代码、公式和属性中不会替换。';
  @override
  String get frontmatterShowRaw => '原始 YAML';
  @override
  String get frontmatterShowFields => '字段';
  @override
  String get frontmatterAddField => '添加属性';
  @override
  String get frontmatterNewField => '新建属性';
  @override
  String get frontmatterEditField => '编辑属性';
  @override
  String get frontmatterKeyLabel => '键';
  @override
  String get frontmatterValueLabel => '值';
  @override
  String get frontmatterTypeLabel => '类型';
  @override
  String get frontmatterListHint => '各项之间用逗号分隔';
  @override
  String get frontmatterRemoveField => '移除属性';
  @override
  String get frontmatterNoFields => '没有属性';
  @override
  String get frontmatterKeyUnavailable => '此属性已存在，无法在此处编辑。';
  @override
  String get frontmatterTypeText => '文本';
  @override
  String get frontmatterTypeNumber => '数字';
  @override
  String get frontmatterTypeDate => '日期';
  @override
  String get frontmatterTypeBoolean => '布尔值';
  @override
  String get frontmatterTypeList => '列表';
  @override
  String frontmatterInvalid(String reason) => 'frontmatter 未读取：$reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      '「$template」的 frontmatter 未读取，因此其文件夹和文件名没有生效：$reason';
  @override
  String get templatePickerTitle => '选择模板';
  @override
  String templatePickerEmpty(String folder) =>
      '还没有模板。把一篇笔记放进 $folder/，它就会成为模板。';

  // Tree actions.
  @override
  String get actionPin => '置顶';
  @override
  String get actionUnpin => '取消置顶';
  @override
  String get pinToWidget => '固定到主屏幕组件';
  @override
  String get pinnedForWidget => '已固定：现在请将笔记组件放到主屏幕';
  @override
  String get pinWidgetUnavailable => '主屏幕组件可在 Android 上使用';

  @override
  String get widgetOffTodo => '此文库中已关闭待办';
  @override
  String get widgetOffStudy => '此文库中已关闭学习';
  @override
  String get widgetOffWidgets => '此文库中已关闭主屏幕组件';
  @override
  String get widgetOpenFeatures => '打开功能';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => '在文件管理器中显示';
  @override
  String get openInDefaultApp => '用默认应用打开';
  @override
  String get newTab => '新标签页';
  @override
  String get launcherRecent => '最近的笔记';
  @override
  String get openNotesTooltip => '打开的笔记';
  @override
  String get closeTabTooltip => '关闭';
  @override
  String get openInNewTab => '在新标签页中打开';
  @override
  String get splitRight => '向右拆分';
  @override
  String get splitDown => '向下拆分';
  @override
  String get moveToOtherPane => '移到另一个窗格';
  @override
  String get openBeside => '在侧边打开';
  @override
  String get actionOpen => '打开';
  @override
  String get revealInTree => '在文件树中显示';
  @override
  String get closeAllNotes => '全部关闭';
  @override
  String get tabCloseOthers => '关闭其他';
  @override
  String get tabCloseToRight => '关闭右侧';
  @override
  String get copyPathAction => '复制路径';
  @override
  String get copyAsWikilinkAction => '复制为维基链接';
  @override
  String get sidePanelTooltip => '显示或隐藏侧边栏';
  @override
  String get historyAllVersions => '所有版本';
  @override
  String get commandPaletteTitle => '命令面板';
  @override
  String get goToNoteTitle => '转到笔记';
  @override
  String get paletteGroupNote => '笔记';
  @override
  String get paletteGroupEditor => '编辑器';
  @override
  String get paletteGroupView => '视图';
  @override
  String get paletteGroupLibrary => '资料库';
  @override
  String get paletteGroupGoTo => '转到';
  @override
  String get appMenuTooltip => '菜单';
  @override
  String get appMenuHelp => '帮助';
  @override
  String get macMenuWindow => '窗口';
  @override
  String get paletteGroupJournal => '日记';
  @override
  String get journalToday => '今天的条目';
  @override
  String get journalPrevious => '上一条目';
  @override
  String get journalNext => '下一条目';
  @override
  String get commandNeedJournalEntry => '需要打开一条日记条目';
  @override
  String journalCreateAsk(String day) => '$day 还没有条目。要创建吗？';
  @override
  String journalTemplateMissing(String path) =>
      '无法读取日记模板 $path：已在没有模板的情况下创建条目。';
  @override
  String get journalIntro => '每天一条笔记，第一次打开那一天时从模板创建。这些设置随资料库一起移动。';
  @override
  String get journalFolderTitle => '日记文件夹';
  @override
  String get journalFolderSubtitle => '条目存放的位置';
  @override
  String get journalEntryNameTitle => '条目名称';
  @override
  String get journalEntryNameSubtitle =>
      "日期用 YYYY、MM 或 M、DD 或 D；/ 创建文件夹；'引号' 中的文字保持原样";
  @override
  String journalEntryNamePreview(String path) => '今天的条目：$path';
  @override
  String get journalEntryNameInvalid =>
      '需要 YYYY、月份（MM 或 M）和日期（DD 或 D），且不能包含文件名不允许的字符';
  @override
  String get journalTemplateTitle => '模板';
  @override
  String get journalTemplateSubtitle => '新条目以什么开头';
  @override
  String get journalTemplateNone => '无：带日期的标题';
  @override
  String get journalDayStartTitle => '新的一天开始于';
  @override
  String get journalDayStartSubtitle => '熬夜？设为 04:00 时，深夜仍算前一天';
  @override
  String get journalRecent => '最近';
  @override
  String journalStreak(int days) => '连续天数：$days';
  @override
  String get journalOnThisDay => '往年今日';
  @override
  String get journalWeeklyReview => '每周回顾';
  @override
  String get journalTasksDone => '已完成的任务';
  @override
  String get journalWeekEmpty => '本周没有内容';
  @override
  String get journalNoEntry => '这一天没有条目';
  @override
  String get journalOpenEntry => '打开';
  @override
  String get journalNewEntry => '新的日记条目';
  @override
  String get journalShowCalendar => '显示日历';
  @override
  String get journalFabToday => '今天的日记条目';
  @override
  String get journalEvents => '事件';
  @override
  String get journalDayEntry => '当天的条目';
  @override
  String get journalDayTasks => '当天的任务';
  @override
  String journalWeek(int week) => '第 $week 周';
  @override
  String journalDueOn(String day) => '$day 到期';
  @override
  String get commandsTitle => '命令';
  @override
  String get commandsIntro => '命令面板只列出在当前位置可以运行的命令。这里是全部命令，以及每条命令何时出现。';
  @override
  String get commandsKeysNote => '这里不做任何更改。按键就是在键盘快捷键中设置的按键，并随那里的任何更改而更新。';
  @override
  String get commandsOpenShortcuts => '在键盘快捷键中更改按键';
  @override
  String get commandsChangeKeyTooltip => '在键盘快捷键中更改';
  @override
  String get commandsSubtitle => '命令面板可以运行什么，以及何时可用';
  @override
  String get keyboardShortcutsSubtitle => '更改每个命令的按键';
  @override
  String get commandNeedNone => '始终可用';
  @override
  String get commandNeedOpenNote => '需要打开一条笔记';
  @override
  String get commandNeedTextNote => '需要打开一条文本笔记';
  @override
  String get commandNeedProseNote => '需要一条散文笔记';
  @override
  String get commandNeedWideWindow => '仅限宽窗口';
  @override
  String get commandNeedDesktop => '仅限桌面端';
  @override
  String get commandNeedNotInZen => '不在禅模式下';
  @override
  String get commandNeedZenRoom => '桌面端，且有笔记在标签页中打开';
  @override
  String get commandNeedPreview => '预览已开启，且为文本笔记';
  @override
  String get commandNeedTwoEditors => '两个编辑器均已启用';
  @override
  String get searchBoxLabel => '搜索或运行';
  @override
  String get searchCloseTooltip => '关闭搜索';
  @override
  String get paletteAll => '全部';
  @override
  String get paletteShowAllBeside => '在旁边显示所有结果';
  @override
  String get paletteShowAll => '显示所有结果';
  @override
  String paletteNewNote(String text) => '新建笔记“$text”';
  @override
  String get paletteFilterFooter => 'tab 筛选';
  @override
  String get paletteHint => '搜索笔记、待办和命令';
  @override
  String get paletteNoResults => '没有匹配项';
  @override
  String get paletteCommands => '命令';
  @override
  String get paletteNotes => '笔记';
  @override
  String get paletteFooter => '↑↓ 移动 · ↵ 使用 · esc 关闭';
  @override
  String get paletteFooterTouch => '点按执行 · 图钉让它留在顶部';
  @override
  String get palettePinned => '已固定';
  @override
  String get palettePin => '固定';
  @override
  String get paletteUnpin => '取消固定';
  @override
  String get palettePinFooter => 'alt+P 固定';
  @override
  String get spellCheckScanning => '正在检查笔记…';
  @override
  String get spellCheckAgain => '重新检查';
  @override
  String spellCheckCapped(int count) => '已列出前 $count 个：先修正一些，再重新检查其余的';
  @override
  String get dropHint => '拖放 Markdown 文件以打开，或拖放文件夹以导入';
  @override
  String get dropNothing => '桌面没有为这次拖放交出任何文件。';
  @override
  String get importFolderAction => '导入';
  @override
  String get notionImportTitle => '导入 Notion 导出';
  @override
  String get notionImportFailed => '无法导入 Notion 导出';
  @override
  String get icsImportTitle => '从 .ics 文件导入事件';
  @override
  String get icsExportTitle => '将事件导出为 .ics 文件';
  @override
  String icsImported(int count) => '已导入的事件：$count';
  @override
  String icsDuplicates(int count) => '日历中已有：$count';
  @override
  String icsExpanded(int events, int lines) => '逐日写入的重复事件：$events，共 $lines 个事件';
  @override
  String icsUnsupported(int count) => '仅保留首日的重复事件：$count';
  @override
  String icsSkipped(int count) => '已略过：$count';
  @override
  String get icsImportFailed => '无法导入该文件';
  @override
  String icsExported(int count) => '已导出的事件：$count';
  @override
  String get icsExportAll => '所有事件';
  @override
  String get icsExportRange => '选择范围…';
  @override
  String get icsExportQuestion => '要导出哪些事件？';
  @override
  String dropRejected(String names) => '这里只能打开 Markdown 文件、EPUB 图书和文件夹：$names';
  @override
  String importFolderTitle(String name) => '导入“$name”？';
  @override
  String importFolderBody(int count) =>
      '其中的 Markdown 文件（$count）会复制到资料库的新文件夹中。拖入的文件夹保持不变。';
  @override
  String importFolderDone(String folder) => '已导入到 $folder';
  @override
  String importFolderEmpty(String name) => '$name 中没有 Markdown 文件';
  @override
  String get importFolderSettingsTitle => '导入文件夹';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      '其中的 Markdown 文件（$notes）会被复制，网页（$pages）会被转换为笔记，放入资料库的新文件夹中。原文件夹保持不变。';
  @override
  String get importFolderTooLarge => '这个文件夹太大，无法导入';
  @override
  String get importFolderFailed => '无法导入此文件夹';
  @override
  String get importFolderReading => '正在读取文件夹…';
  @override
  String importFolderSkipped(String folder, int count) =>
      '已导入到 $folder（跳过的文件：$count 个）';
  @override
  String get epubConvertCommand => '将 EPUB 转换为 Markdown…';
  @override
  String get epubConvertSettingsTitle => '将 EPUB 转换为 Markdown';
  @override
  String get epubConvertReading => '正在读取图书…';
  @override
  String get convertPerChapter => '每章一个笔记';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      '笔记：$notes · 文件夹：$folders';
  @override
  String get convertOneNote => '一个笔记';
  @override
  String get convertOneNoteDetail => '整本书放在一个笔记中';
  @override
  String get convertInto => '保存到';
  @override
  String get convertTargetNote => 'Markdown 笔记';
  @override
  String get convertStart => '转换';
  @override
  String convertProgress(int done, int total) => '正在写入 $done / $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      '已转换到 $made（笔记：$notes，图片：$pictures）';
  @override
  String get epubConvertProtected => '这本书受保护（DRM）：无法转换其文本';
  @override
  String epubConvertNotABook(String name) => '“$name” 不是可读取的 EPUB';
  @override
  String get epubConvertTooLarge => '这本书太大，无法转换';
  @override
  String get addBookToLibrary => '添加到文库';
  @override
  String addBookFailed(String name) => '无法将 $name 添加到文库';
  @override
  String get convertChapterName => '第 {n} 章';
  @override
  String get convertOpening => '前置页';
  @override
  String get convertContents => '目录';
  @override
  String get epubConvertPickTitle => '选择要转换的 EPUB';
  @override
  String get htmlConvertCommand => '将 HTML 转换为 Markdown…';
  @override
  String get htmlConvertSettingsTitle => '将 HTML 文件转换为 Markdown';
  @override
  String get htmlConvertPickTitle => '选择要转换的 HTML 文件';
  @override
  String get htmlConvertReading => '正在读取网页…';
  @override
  String htmlConvertMany(int count) => 'HTML 文件：$count 个';
  @override
  String htmlConvertUnreadable(String name) => '无法读取“$name”';
  @override
  String get htmlConvertTooLarge => '这个网页太大，无法转换';
  @override
  String get htmlConvertCharset => '不支持此网页的文本编码';
  @override
  String get htmlDropTitle => '如何处理拖入的 HTML？';
  @override
  String get htmlDropConvertDetail => '将网页连同图片制成一条笔记';
  @override
  String get htmlDropAttach => '附加';
  @override
  String get htmlDropAttachDetail => '将文件原样保留在当前打开的笔记中';
  @override
  String get htmlDropBoth => '附加并转换';
  @override
  String get htmlDropBothDetail => '将文件保留在当前打开的笔记中，并将网页制成笔记';
  @override
  String get htmlDropNeedsNote => '附加文件需要在资料库中打开一条笔记';
  @override
  String get openFileTitle => '打开文件';
  @override
  String get outsideFileNote => '不属于任何资料库：原地保存，不建索引，无历史，不跟随链接';
  @override
  String get typewriterOn => '开启打字机模式';
  @override
  String get typewriterOff => '关闭打字机模式';
  @override
  String get typewriterTitle => '打字机模式';
  @override
  String get formatNoteTitle => '整理 Markdown';
  @override
  String get formatNoteDone => '已整理该笔记。';
  @override
  String get exportTitle => '导出';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => '应用之外';
  @override
  String get exportDestinationOutsideDetail => '保存到您选择的位置，使用系统对话框';
  @override
  String get exportDestinationLibrary => '到文库中';
  @override
  String get exportDestinationLibraryDetail => '写入此文库的某个文件夹';
  @override
  String exportDestinationWhat(String format, String name) =>
      '将“$name”导出为 $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => '导出';
  @override
  String get pdfPaperTitle => 'PDF 纸张';
  @override
  String get pdfPaperSubtitle => '导出的 PDF 所用的纸张，对所有文库生效';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => '已导出到 $place';
  @override
  String exportFailed(Object error) => '导出失败：$error';
  @override
  String get exportSelectionName => '所选内容';
  @override
  String get exportLibraryTitle => '导出库…';
  @override
  String get exportNoteTitle => '导出笔记…';
  @override
  String get exportNoteOpenOne => '打开笔记后即可导出';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => '没有元数据的书籍';
  @override
  String get exportEpubNoIndex =>
      '此文件夹的根目录中没有 index.md。书籍将以文件夹名称命名，且没有作者、封面或系列。';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md 没有 frontmatter。书籍将以文件夹名称命名，且没有作者、封面或系列。';
  @override
  String get exportAnyway => '仍然导出';
  @override
  String get exportPdfPicture => 'PDF 是页面的图片；安装浏览器后文字可选择。';

  @override
  String exportPdfEngineFailed(Object reason) => 'PDF 引擎失败（$reason）：笔记已绘制为图片。';

  @override
  String get exportPdfNoEngineTitle => 'PDF 为页面图片';

  @override
  String get exportPdfNoEngine =>
      '此计算机上未找到浏览器引擎。笔记将绘制为页面图片：文本既不能选择也不能搜索，长笔记需要更长时间。';
  @override
  String get lintFixAll => '全部修正';
  @override
  String get lintTooLong => '此笔记太长，无法在此检查。';
  @override
  String get formatNoteAlreadyTidy => '这条笔记已经很整齐了。';
  @override
  String get lintRulesTitle => 'Markdown 规则';
  @override
  String get lintRulesSubtitle => '整理会处理：列表空行、任务复选框、标记后的空格和代码块。';
  @override
  String get lintRulesReset => '恢复默认';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? '全部 $all 条' : '$all 条中的 $on 条';
  @override
  String get lintRuleTightLists => '紧凑列表';
  @override
  String get lintRuleTaskMarker => '任务复选框';
  @override
  String get lintRuleListSpacing => '列表空格';
  @override
  String get lintRuleClosingFence => '代码块闭合';
  @override
  String get lintRuleFenceLanguage => '代码块语言';
  @override
  String get lintRuleJoinWrappedItems => '合并换行的列表项';
  @override
  String get lintRuleJoinParagraphLines => '合并换行的段落';
  @override
  String get lintRuleSplitParagraphLines => '将每行拆分为段落';
  @override
  String get lintRuleHardBreaksAsParagraphs => '将强制换行转为段落';
  @override
  String get tidyOnCloseTitle => '关闭时整理 Markdown';
  @override
  String get tidyOnCloseSubtitle =>
      '关闭编辑过的笔记时，其 Markdown 会像“整理 Markdown”命令一样被整理。超过 4 MB 的笔记保持原样。';
  @override
  String get typewriterSubtitle => '让正在书写的行保持在编辑器中央';
  @override
  String get zenMode => '禅模式';
  @override
  String get zoomIn => '放大';
  @override
  String get zoomOut => '缩小';
  @override
  String get zoomReset => '重置缩放';
  @override
  String get zenModeEnter => '进入禅模式';
  @override
  String get zenModeLeave => '退出禅模式';
  @override
  String get keySpace => '空格';
  @override
  String get keyEnter => '回车';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => '退格';
  @override
  String get keyDelete => '删除';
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
  String get shortcutNone => '无快捷键';
  @override
  String get shortcutRestoreDefaults => '恢复默认';
  @override
  String get shortcutRestoreDefaultsConfirm => '要把所有快捷键恢复为 Niman 的默认设置吗？';
  @override
  String get shortcutRevert => '恢复为默认';
  @override
  String get shortcutClear => '移除快捷键';
  @override
  String get shortcutCapturePrompt => '请按下按键。Esc 和 Tab 也会被记录：请用“取消”退出。';
  @override
  String get shortcutCaptureNeedsModifier => '请加上 Ctrl、Alt 或 Meta：单独一个键用于输入。';
  @override
  String get shortcutMove => '移过来';
  @override
  String get shortcutUseAnyway => '仍然使用';
  @override
  String get shortcutUndo => '撤销';
  @override
  String get shortcutRedo => '重做';
  @override
  String shortcutCaptureTitle(String command) => '“$command”的按键';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys 已属于“$other”。要移到这里吗？“$other”将没有快捷键。';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys 在文本框和编辑器中也是“$what”。在那里将由你的命令接管。';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys 在文本框和编辑器中也是“$what”。在那里将由这个光标键接管。';
  @override
  String get openFileMissing => '这篇笔记的文件不在磁盘上';
  @override
  String get openFileFailed => '无法在 Niman 之外打开这篇笔记';
  @override
  String get attachmentUnreadable => '无法显示此文件。';
  @override
  String get attachmentMissing => '此文件不在磁盘上。';
  @override
  String get attachmentOpenFailed => '无法在 Niman 之外打开此文件。';
  @override
  String get pictureEditAction => '旋转并裁剪';
  @override
  String get pictureRotateLeft => '向左旋转';
  @override
  String get pictureRotateRight => '向右旋转';
  @override
  String get pictureSaveCopy => '另存为副本';
  @override
  String get pictureReplace => '替换原图';
  @override
  String pictureSaved(String name) => '已另存为 $name';
  @override
  String get pictureReplaced => '已替换。旧图片在回收站中。';
  @override
  String get pictureEditFailed => '无法保存图片。';
  @override
  String get copyPlaceLink => '复制指向此处的链接';
  @override
  String get placeLinkCopied => '链接已复制';
  @override
  String pdfPageLabel(String name, int page) => '$name，第 $page 页';
  @override
  String get annotationsFolderTitle => '批注文件夹';
  @override
  String get annotationsFolderSubtitle => '为 PDF 或书籍添加批注的笔记';
  @override
  String get captureFolderTitle => '网页收藏文件夹';
  @override
  String get captureFolderSubtitle => '保存为新笔记的网页和引文';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => '导出文件夹';
  @override
  String get exportOpensInSubtitle => '导出的保存对话框打开的位置';
  @override
  String get exportOpensInSystem => '由系统决定的位置';
  @override
  String get exportOpensInLibrary => '本文库的文件夹';
  @override
  String get annotationNoteSuffix => '批注';
  @override
  String get annotateAction => '添加批注';
  @override
  String get annotationCommentHint => '你的评论';
  @override
  String get annotationSaved => '批注已保存';
  @override
  String get annotationOpenNote => '打开笔记';
  @override
  String get annotationFailed => '无法保存批注';

  @override
  String get bookmarks => '书签';

  @override
  String get bookmark => '书签';

  @override
  String get bookmarkAdd => '在此处添加书签';

  @override
  String get bookmarkRemove => '移除书签';

  @override
  String get bookmarkRemoved => '已移除书签';

  @override
  String get bookmarkFailed => '无法保存书签';

  @override
  String get bookmarkNeedsLibrary => '添加到资料库后即可保存书签。';

  // Reading in incognito.
  @override
  String get incognitoRead => '以无痕模式阅读';

  @override
  String get incognitoStop => '关闭无痕模式';

  @override
  String get incognitoOn => '无痕模式：不保存阅读位置';

  @override
  String get incognitoTurnOff => '关闭';

  @override
  String get incognitoAsk => '返回已保存的位置，还是从这里继续？如果继续，这里将成为已保存的位置。';

  @override
  String get incognitoGoBack => '返回已保存的位置';

  @override
  String get incognitoGoOn => '从这里继续';

  @override
  String get bookmarksFilter => '筛选书签';

  @override
  String get bookmarksEmpty => '还没有书签。书签按钮会记住您正在阅读的位置。';

  @override
  String get bookmarkRename => '重命名书签';

  @override
  String get movedToTrash => '已移入回收站';
  @override
  String get movedMessage => '已移动';
  @override
  String treeMarkedCount(int count) => '已选：$count';
  @override
  String get holidaysTitle => '节日';
  @override
  String get holidaysShownTitle => '节日装饰';
  @override
  String get holidaysShownSubtitle => '节日当天在主页显示一幅图画,绝不出现在笔记中';
  @override
  String get holidaysMotionTitle => '动画';
  @override
  String get holidaysMotionSubtitle => '每天一次,不到三秒';
  @override
  String get holidaysDaysTitle => '日子';
  @override
  String get holidaysDaysSubtitle => '起初为你的语言对应的节日,可逐个选择';
  @override
  String holidaysDaysValue(int on, int all) => '$on/$all';
  @override
  String get holidaysForEveryone => '所有人';
  @override
  String get holidaysForLanguage => '你的语言';
  @override
  String get holidaysOthers => '其他';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => '元旦',
    Holiday.valentine => '情人节',
    Holiday.easter => '复活节',
    Holiday.bookDay => '世界读书日',
    Holiday.halloween => '万圣节',
    Holiday.christmas => '圣诞节',
    Holiday.epiphany => '主显节',
    Holiday.lunarNewYear => '春节',
    Holiday.carnival => '狂欢节',
    Holiday.firstMarch => '三月一日(Mărțișor)',
    Holiday.midsummer => '仲夏节',
    Holiday.diwali => '排灯节',
    Holiday.saintNicholas => '圣尼古拉节',
  };
  @override
  String get treeBoxesTitle => '始终显示复选框';
  @override
  String get treeBoxesSubtitle => '文件列表每一行末尾显示一个复选框，单击即可勾选；打开笔记时勾选保持不变。仅限桌面端。';
  @override
  String get selectRowAction => '选择';
  @override
  String get selectAllInFolderAction => '选择文件夹中的所有文件';
  @override
  String get deselectInFolderAction => '取消选择文件夹中的文件';
  @override
  String get selectionCloseTooltip => '取消全部选择';
  @override
  String get deletedMessage => '已删除';
  @override
  String deleteForeverConfirm(String name) => '$name 将被永久删除';

  @override
  String deleteNotesToo(int count) => '同时删除与之相关的 $count 条笔记';

  @override
  String get deleteFileOnly => '仅删除文件';
  @override
  String get chooseDestination => '选择目标位置';
  @override
  String get libraryRoot => '文库根目录';
  @override
  String moveTitle(String name) => '移动 $name';
  @override
  String headingLevelLabel(int level) => '标题 $level 级';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty => '还没有快速笔记。选择一篇现有的或新建一篇 — 快速笔记会在这里打开。';
  @override
  String get quickNoteChooseAction => '选择笔记…';
  @override
  String get quickNoteCreateAction => '新建笔记…';
  @override
  String get quickNoteNewTitle => '新建快速笔记';
  @override
  String get quickNotePickerTitle => '选择快速笔记';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => '新建文件夹';
  @override
  String get folderPickerEmpty => '还没有文件夹';
  @override
  String get folderPickerFilter => '筛选文件夹';
  @override
  String get listFolderTitle => '列表文件夹';
  @override
  String get attachmentsFolderTitle => '附件文件夹';

  // Trash (M1).
  @override
  String get trashEmpty => '回收站是空的';
  @override
  String get trashFilterHint => '按名称筛选';
  @override
  String get trashNoMatches => '没有匹配项';
  @override
  String get trashEmptyAction => '清空回收站';
  @override
  String get trashEmptyConfirm => '这将永久删除回收站文件夹里的所有内容，包括 Niman 没有放进去的条目。';
  @override
  String trashDeleteConfirm(String name) => '$name 将被永久删除（无法恢复）';
  @override
  String get trashDeletePermanently => '永久删除';
  @override
  String get trashActionFailed => '无法恢复或删除笔记';
  @override
  String get trashEmptyFailed => '无法清空回收站';

  // The open/create library screen.
  @override
  String get openLibraryIntro => '把一个 Markdown 笔记文件夹作为文库打开';
  @override
  String get openLibraryExisting => '打开已有的';
  @override
  String get openLibraryCreate => '创建新的';
  @override
  String get openLibraryCreateTitle => '创建新文库';
  @override
  String get openLibraryFolderName => '文件夹名称';
  @override
  String get openLibraryChooseFolder => '选择文库文件夹';
  @override
  String get openLibraryNoneInDocuments => '这里还没有资料库：请创建一个。';
  @override
  String get openLibraryChooseParent => '选择将创建文库的文件夹';
  @override
  String get openLibraryUnsupported => '该文件夹不受支持。请选择设备存储中的文件夹。';
  @override
  String get indexingTitle => '正在建立索引…';
  @override
  String get indexingPartial => '索引仍在建立中，结果可能不完整。';
  @override
  String indexingCount(int done, int total) => '已索引 $done / $total 篇笔记';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => '你的文库';
  @override
  String get libraryUnreachable => '无法访问';
  @override
  String get libraryOpenedToday => '今天打开过';
  @override
  String get libraryOpenedYesterday => '昨天打开过';
  @override
  String libraryOpenedDaysAgo(int days) => '$days 天前打开过';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return '${when.year}年$m月$d日打开过';
  }

  @override
  String get libraryOpenNow => '立即打开';
  @override
  String get switchLibraryTitle => '切换文库';
  @override
  String get libraryForget => '移除';
  @override
  String libraryForgetTitle(String name) => '移除「$name」？';
  @override
  String get libraryForgetExplained => '它将从此列表消失。文件夹、笔记和文库设置都留在原地，重新打开即可恢复。';

  @override
  String get libraryForgetOpenExplained =>
      '这个库当前是打开的：会先关闭，然后从列表中移除。里面的文件夹、笔记和库设置都原样保留，再次打开就会回到列表。';

  // Android storage access.
  @override
  String get storageAccessAction => '授予文件访问权限';
  @override
  String get storageAccessNeeded => '没有「所有文件访问权限」，Niman 无法读取你的笔记。请授权以打开文库。';
  @override
  String get storageAccessExplained =>
      'Niman 把笔记当作普通文件读取，因此 Android 需要授予所有文件访问权限。'
      '不会上传任何东西，且只读取你选择的那个文库文件夹。';
  @override
  String folderAccessDenied(Object error) => '系统未授予该文件夹的访问权限：$error';
  @override
  String folderPickFailed(Object error) => '无法选择文件夹：$error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => '文库路径';
  @override
  String get reindexTitle => '立即重建索引';
  @override
  String get reindexDone => '索引重建完成';
  @override
  String get reindexFailed => '无法重新读取文库';
  @override
  String get closeLibraryTitle => '关闭文库';
  @override
  String get exportLogTitle => '导出调试日志';
  @override
  String get exportLogSubtitle => '把已记录的事件保存到你选择的文件';
  @override
  String get exportLogEmpty => '调试日志缓冲区为空';
  @override
  String get quickNoteUnset => '尚未设置';
  @override
  String exportLogDone(Object target) => '调试日志已导出到 $target';
  @override
  String exportLogFailed(Object error) => '导出失败：$error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) => '未找到整词「$term」';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      '已在 $notes 篇笔记中替换 $occurrences 处「$term」';
  @override
  String replaceSkipped(int skipped) => '（跳过 $skipped 篇打开的笔记）';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      '没有找到整词「$term」的完全匹配'
      '${only == null ? '' : '，$only 中也没有'}';
  @override
  String get replaceScopeWholeLibrary => '整个文库';
  @override
  String replaceScopeNote(String note) => '$note 中';
  @override
  String replaceScopeNotes(int count) => count == 1 ? '笔记 1 篇' : '$count 篇笔记';
  @override
  String replaceWriteFailed(int count) =>
      count == 1 ? '（1 篇笔记无法写入）' : '（$count 篇笔记无法写入）';

  // About (issue #80).
  @override
  String get versionTitle => '版本';
  @override
  String get changelogTitle => '更新日志';
  @override
  String get changelogEmpty => '暂无更新日志内容';
  @override
  String get changelogProjectsNotice =>
      '项目功能正在密集开发中：'
      '其工作方式在今后的更新中仍可能改变。';

  @override
  String changelogWhatsNew(String version) => '$version 的新内容';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => '历史记录';
  @override
  String get noteMenuTooltip => '笔记操作';
  @override
  String get historyCurrentVersion => '当前版本';
  @override
  String get historyCurrentSubtitle => '笔记的当前内容';
  @override
  String get historyToday => '今天';
  @override
  String get historyYesterday => '昨天';
  @override
  String get historyReasonSession => '编辑前';
  @override
  String get historyReasonInterval => '编辑中';
  @override
  String get historyReasonRestore => '恢复前';
  @override
  String get historyReasonSync => '同步前';
  @override
  String get historyReasonReplace => '替换前';
  @override
  String get historyReasonExternal => '在 Niman 之外被修改';
  @override
  String get historyReasonUnknown => '已找回';
  @override
  String get historySyncBase => '同步基准';
  @override
  String get historyEmpty =>
      '暂无版本。开始编辑笔记时 Niman 会保留一个版本，之后在书写期间'
      '最多每隔几分钟保留一个。';
  @override
  String historyKept(int kept, int limit) => '已保留 $kept 个版本（上限 $limit 个）';
  @override
  String get historyBaseKept => '同步基准不受上限限制，始终保留。';
  @override
  String get historyOff => '此文库的历史记录已关闭（设置，回收站和版本）。';
  @override
  String get historyKeepAction => '保留此版本…';
  @override
  String get historyKeepTitle => '将此版本保留为';
  @override
  String historyKeptDone(String name) => '已保留为“$name”';
  @override
  String get historyReasonKept => '手动保留';
  @override
  String get historyKeptRelease => '不再保留';
  @override
  String get historyCompareTooltip => '比较两个版本';
  @override
  String get historyCompareAction => '比较';
  @override
  String get historyComparePick => '请选择要比较的两个版本';
  @override
  String get historyCompareVersionsSubtitle => '从较旧版本到较新版本的变化';
  @override
  String get historyLoadFailed => '无法读取历史记录';
  @override
  String get historyCompareSubtitle => '与当前版本比较';
  @override
  String get historyTabChanges => '更改';
  @override
  String get historyTabVersion => '版本';
  @override
  String get historyNoChanges => '文本与当前版本相同。';
  @override
  String get historyRestoreAction => '恢复此版本';
  @override
  String historyRestoreConfirmTitle(String when) => '恢复 $when 的版本？';
  @override
  String get historyRestoreConfirmBody => '当前文本会先保存到历史记录中，因此随时可以回退。';
  @override
  String get historyRestoreConfirm => '恢复';
  @override
  String historyRestored(String when) => '已恢复 $when 的版本';
  @override
  String get historyRestoreFailed => '无法恢复该版本';
  @override
  String get actionUndo => '撤销';
  @override
  String diffLineRange(int start, int end) => '第 $start–$end 行';
  @override
  String diffLineSingle(int line) => '第 $line 行';
  @override
  String diffUnchanged(int count) => '$count 行未更改';
  @override
  String get historyTakeHunk => '恢复此处';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? '恢复 1 处更改' : '恢复 $count 处更改';
  @override
  String get historyRestoreSelectedConfirmBody =>
      '所选更改将回到此版本的文本。笔记的当前内容会先保存为一个版本，因此可以撤销。';
  @override
  String get historyNoteChangedReloaded => '你在此期间笔记发生了变化 — 比较已刷新。';
  @override
  String get historyVersionsTitle => '保留版本数';
  @override
  String get historyVersionsSubtitle => '每篇笔记';
  @override
  String historyVersionsValue(int count) => count == 0 ? '无' : '$count';
  @override
  String get historyIntervalTitle => '新版本最短间隔';
  @override
  String get historyIntervalSubtitle => '书写期间生效；开始编辑笔记时总会保留一个版本';
  @override
  String get historyIntervalOff => '未保留任何版本';
  @override
  String historyIntervalValue(int minutes) => '$minutes 分钟';
  @override
  String get settingsSectionTranscription => '转写';
  @override
  String get transcriptionModelTitle => '模型';
  @override
  String get transcriptionModelNone => '无';
  @override
  String get transcriptionLanguageTitle => '语言';
  @override
  String get transcriptionLanguageSubtitle => '录音中所说的语言。指定语言比自动检测更准确。';
  @override
  String transcriptionLanguageApp(String language) => '与应用相同（$language）';
  @override
  String get transcriptionLanguageDetect => '自动检测';
  @override
  String get transcriptionModelsTitle => '转写模型';
  @override
  String transcriptionModelsUsed(String size) => '已使用 $size';
  @override
  String get transcriptionModelsInstalled => '已下载';
  @override
  String get transcriptionModelsDownloading => '正在下载';
  @override
  String get transcriptionModelsAvailable => '可下载';
  @override
  String get transcriptionModelsFooter => '模型保存在本设备的应用存储中，不会复制到笔记库，也不会同步。';
  @override
  String get transcriptionModelDefault => '默认';
  @override
  String get transcriptionModelSlow => '较慢';
  @override
  String get transcriptionModelHintTiny => '最快，准确度最低';
  @override
  String get transcriptionModelHintBase => '速度与准确度兼顾';
  @override
  String get transcriptionModelHintSmall => '更准确，约慢 3 倍';
  @override
  String get transcriptionModelHintMedium => '非常准确，在手机上较慢';
  @override
  String get transcriptionModelHintLarge => '最准确，需要大量内存';
  @override
  String transcriptionModelDeleteTitle(String model) => '删除 $model 模型？';
  @override
  String transcriptionModelDeleteBody(String size) => '将释放 $size。之后可以重新下载该模型。';
  @override
  String get downloadFailed => '下载失败。请检查网络连接后重试。';
  @override
  String get actionRetry => '重试';
  @override
  String get decimalSeparator => '.';
  @override
  String get downloadRetrying => '连接中断，正在重试…';
  @override
  String downloadPaused(String progress) => '已暂停：$progress';
  @override
  String get actionResume => '继续';
  @override
  String get audioTranscribe => '转写';
  @override
  String get audioTrim => '裁剪';
  @override
  String get audioTrimWavOnly => '只能裁剪 WAV 剪辑';
  @override
  String get audioTrimFailed => '无法裁剪剪辑。';
  @override
  String get audioTrimReplaced => '已替换。旧剪辑在回收站中。';
  @override
  String get audioTranscriptNote => '将转录保存为笔记';
  @override
  String audioTranscriptNoteExists(String name) => '$name 已存在。要替换吗？';
  @override
  String get audioTranscriptNoteFailed => '无法保存笔记。';
  @override
  String get audioTranscribeUnsupported => '此设备仅支持 WAV 录音';
  @override
  String get transcriptionQueued => '排队中';
  @override
  String get transcriptionPreparing => '正在准备音频…';
  @override
  String transcriptionRunning(int percent) => '正在转写… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      '正在下载 $model · $percent%';
  @override
  String get transcriptionSaved => '转写内容已添加到描述';
  @override
  String get transcriptionNoSpeech => '此录音中未识别到语音';
  @override
  String get transcriptionFailed => '转写失败';
  @override
  String get transcriptionPickModelTitle => '选择模型';
  @override
  String get transcriptionPickModelBody => '转写在本设备上进行，录音不会上传。模型只需下载一次。';
  @override
  String get transcriptionPickModelAction => '下载并转写';
  @override
  String get transcriptionModelRecommended => '推荐';
  @override
  String get transcriptionExistingTitle => '此录音已有描述';
  @override
  String get transcriptionExistingBody => '用转写内容替换它，还是将转写内容添加在下方？';
  @override
  String get transcriptionAppend => '添加在下方';
  @override
  String get transcriptionReplace => '替换';
  @override
  String get settingsSectionSync => '同步';
  @override
  String get syncNotConfigured => '此文库尚未设置同步';
  @override
  String get syncNeverSynced => '从未同步';
  @override
  String syncLastSynced(String when) => '同步于 $when';
  @override
  String get syncRunning => '正在同步…';
  @override
  String syncScreenSubtitle(String library) => '文库 $library';
  @override
  String get syncUrlLabel => '文件夹地址';
  @override
  String get syncUrlRequired => '输入服务器地址';
  @override
  String get syncUrlHint => '文件夹必须已存在。请按服务器显示的样子复制地址。';
  @override
  String get syncBackendWebdav => 'WebDAV 服务器';
  @override
  String get syncBackendFolder => '本地文件夹';
  @override
  String get syncFolderLabel => '文件夹';
  @override
  String get syncFolderChoose => '选择文件夹…';
  @override
  String get syncFolderHint =>
      '此设备上由其他工具保持同步的文件夹——Syncthing、Dropbox、OneDrive、Google '
      'Drive。资料库会像与服务器那样与它同步。';
  @override
  String get syncFolderRequired => '请先选择文件夹';
  @override
  String get syncHttpWarning => '未加密的连接：在 VPN 或本地网络中使用没有问题。';
  @override
  String get syncUserLabel => '用户';
  @override
  String get syncUserHint => '如果服务器不要求凭据，请留空。';
  @override
  String get syncPasswordLabel => '密码';
  @override
  String get syncPasswordHint => '保存在此设备的钥匙串中，绝不写入文库文件。';
  @override
  String get syncPasswordKeepHint => '留空则保留已保存的密码。';
  @override
  String get syncShowPassword => '显示密码';
  @override
  String get syncHidePassword => '隐藏密码';
  @override
  String get syncTestAction => '测试连接';
  @override
  String get syncTesting => '正在测试…';
  @override
  String get syncRetargetWarning => '更换地址或用户后，下次同步将作为首次同步重新开始。';
  @override
  String get syncTestOk => '连接正常';
  @override
  String get syncModeFull => '完整模式';
  @override
  String get syncModeCompatible => '兼容模式';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => '读取、写入和删除';
  @override
  String get syncCapEtags => '文件指纹（ETag）';
  @override
  String get syncCapNoEtags => '无文件指纹（ETag）';
  @override
  String get syncCapNoEtagsDetail => '比较大小和日期；有疑问时重新下载';
  @override
  String get syncCapGuarded => '受保护的写入';
  @override
  String get syncCapUnguarded => '不受保护的写入';
  @override
  String get syncCapUnguardedDetail => '写入前先检查服务器上的文件';
  @override
  String get syncCapMove => '重命名无需重新上传';
  @override
  String get syncCapNoMove => '服务器不支持重命名';
  @override
  String get syncCapNoMoveDetail => '重命名会变为删除加重新上传';
  @override
  String get syncCompatibleNote => '兼容模式下同步效果相同，只是请求会多一些。';
  @override
  String get syncTestInvalidUrl => '地址无效';
  @override
  String get syncTestInvalidUrlHint =>
      '请输入 http:// 或 https:// 地址，地址中不要包含用户名或密码。';
  @override
  String get syncTestOffline => '无法连接服务器';
  @override
  String get syncTestOfflineHint => 'VPN 已开启吗？10.x 或 192.168.x 地址只能在同一网络内访问。';
  @override
  String get syncTestAuth => '用户或密码被拒绝';
  @override
  String get syncTestAuthHint => '请检查后再次测试。';
  @override
  String get syncTestNotFound => '文件夹不存在';
  @override
  String get syncTestNotFoundHint => '请在服务器上创建它，或修正地址。';
  @override
  String get syncTestUnsupported => '不是 WebDAV 文件夹';
  @override
  String get syncTestUnsupportedHint => '服务器有响应，但不是 WebDAV。';
  @override
  String get syncTestFailed => '测试失败';
  @override
  String get syncSaveFailed => '设置未保存：密码无法保存在此设备上。';
  @override
  String get syncTestCertificate => '该证书不受信任';
  @override
  String get syncTestCertificateHint => '无法验证该证书。仅当其指纹与服务器显示的一致时才信任它。';
  @override
  String get syncCertTrustTitle => '信任此证书？';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      '无法验证 $host 的证书。\n\nSHA-256 '
      '指纹：\n$fingerprint\n\n仅当这是你预期的证书时才信任它。Niman 仅为该目标接受这一个证书，不接受其他证书。';
  @override
  String get syncCertTrustAction => '信任此证书';
  @override
  String get syncCertTrustedTitle => '证书已受信任';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => '忘记此证书？';
  @override
  String get syncCertForgetBody => '该目标将重新对照设备证书存储进行验证，自签名证书需要再确认一次。其他内容不变。';
  @override
  String get syncCertForgetAction => '忘记';
  @override
  String get syncNowAction => '立即同步';
  @override
  String get syncSectionServer => '服务器';
  @override
  String get syncServerRow => '地址、用户和密码';
  @override
  String get syncRetestTitle => '重新测试服务器';
  @override
  String syncProbedAgo(String when) => '上次测试 $when';
  @override
  String get syncDisconnectTitle => '断开此文库';
  @override
  String get syncDisconnectSubtitle => '文件会保留在本地和服务器上';
  @override
  String get syncDisconnectConfirmTitle => '断开同步？';
  @override
  String get syncDisconnectConfirmBody =>
      '此文库将不再在此设备上同步。不会删除任何文件，本地和服务器上都不会。如果重新连接，首次同步会从头开始。';
  @override
  String get syncDisconnectConfirm => '断开';
  @override
  String get syncFirstTitle => '首次同步';
  @override
  String get syncFirstIntro => '已将文库与服务器上的文件夹进行比较：';
  @override
  String get syncFirstUpload => '待上传';
  @override
  String get syncFirstDownload => '待下载';
  @override
  String get syncFirstBoth => '两边都有';
  @override
  String get syncFirstBothHint => '相同：无需传输。不同：需要解决';
  @override
  String get syncFirstNoDelete => '首次同步不会删除任何内容，本地和服务器上都不会。';
  @override
  String get syncStartAction => '开始';
  @override
  String syncMassTrashTitle(int count) => '将 $count 个文件移入回收站？';
  @override
  String syncMassTrashBody(int count, int total) =>
      '在已同步的 $total 个文件中，有 $count 个在服务器上缺失。这通常意味着地址错误、NAS '
      '磁盘未挂载，或文件夹被误清空。';
  @override
  String get syncMassTrashHint => '如果你确实在其他设备上删除了它们，请确认：它们在这里会移入回收站。';
  @override
  String get syncMassTrashConfirm => '移入回收站';
  @override
  String syncMassDeleteTitle(int count) => '从服务器删除 $count 个文件？';
  @override
  String syncMassDeleteBody(int count, int total) =>
      '在已同步的 $total 个文件中，有 $count 个在本地缺失。如果不是你删除的，请取消并检查文库文件夹。';
  @override
  String get syncMassDeleteConfirm => '从服务器删除';
  @override
  String get syncStageConnecting => '正在连接服务器…';
  @override
  String get syncStageComparing => '正在与服务器比较…';
  @override
  String syncStageApplying(int done, int total) => '正在同步 · $done / $total';
  @override
  String get syncStatusWarnings => '已同步，但有警告';
  @override
  String syncConflictsHeader(int count) => '本地和服务器上都有更改 · $count';
  @override
  String get syncConflictHint => '两个版本都未被改动';
  @override
  String get syncResolveAction => '解决';
  @override
  String syncFailuresHeader(int count) => '未同步 · $count';
  @override
  String get syncFailuresHint => '将在下次同步时重试';
  @override
  String get syncAbortAuth => '服务器拒绝了密码';
  @override
  String get syncAbortMissingPassword => '没有保存的密码';
  @override
  String get syncAbortOffline => '无法连接服务器';
  @override
  String get syncAbortRemoteMissing => '服务器上的文件夹已不存在';
  @override
  String get syncAbortUnsupported => '服务器不再以 WebDAV 方式工作';
  @override
  String get syncAbortFailed => '同步失败';
  @override
  String get syncAbortNotConfirmed => '同步已取消';
  @override
  String get syncAbortNothingTouched => '没有改动任何文件。你的更改会保留在本地，直到下次同步成功。';
  @override
  String syncLastSuccess(String when) => '上次成功同步 $when';
  @override
  String get syncNoSuccessYet => '尚无成功的同步';
  @override
  String get syncUpdatePasswordAction => '更新密码';
  @override
  String get syncRetryAction => '重试';
  @override
  String get syncOpenSettingsAction => '设置';
  @override
  String syncTrashedSnack(int count) => '已同步 · $count 个在其他地方删除的文件已移入回收站';
  @override
  String syncConflictsSnack(int count) => '已同步 · $count 个冲突待解决';
  @override
  String get syncShowAction => '显示';
  @override
  String get syncConflictTitle => '解决冲突';
  @override
  String get syncConflictBinary => '不是文本文件：请选择要保留的副本。';
  @override
  String get syncConflictKeepNote => '未保留的副本会留在笔记的历史记录中。';
  @override
  String get syncKeepLocal => '保留此设备的版本';
  @override
  String get syncKeepRemote => '保留服务器的版本';
  @override
  String get syncConflictLoadFailed => '无法读取两个版本';
  @override
  String get syncResolveFailed => '无法解决冲突';
  @override
  String get syncResolved => '冲突已解决';
  @override
  String get syncConflictMoved => '其中一个版本在此期间已更改：已重新读取冲突，请重新选择。';
  @override
  String get syncSectionWhen => '何时同步';
  @override
  String get syncAutoTitle => '自动';
  @override
  String get syncAutoSubtitle => '编辑后、打开时及定期同步';
  @override
  String get syncIntervalTitle => '服务器检查间隔';
  @override
  String get syncIntervalSubtitle => '仅在应用打开时';
  @override
  String get syncIntervalDialogBody =>
      '用于在应用打开时看到其他设备上的更改。选择「从不」时，仅在编辑后和打开时同步。';
  @override
  String syncIntervalMinutes(int count) => '$count 分钟';
  @override
  String get syncIntervalNever => '从不';
  @override
  String get syncWifiOnlyTitle => '仅限 Wi-Fi';
  @override
  String get syncWifiOnlySubtitle => '使用移动数据时仅手动同步';
  @override
  String syncPendingChanges(int count) => '$count 项更改待同步';
  @override
  String syncRetryIn(String wait) => '$wait后重试';
  @override
  String syncWaitSeconds(int seconds) => '$seconds 秒';
  @override
  String syncWaitMinutes(int minutes) => '$minutes 分钟';
  @override
  String get syncWaitingForWifi => '正在等待 Wi-Fi';
  @override
  String get syncWaitingForNetwork => '正在等待网络连接';
  @override
  String get syncMobileDataHint => '「立即同步」仍会使用移动数据。';
  @override
  String get syncQueueKeptHint => '更改会保留在这里，即使关闭应用也不会丢失，服务器响应后会自动发送。';
  @override
  String get syncAutoPaused => '自动同步已暂停';
  @override
  String get syncPausedAuthHint => '更新密码或手动同步后即可恢复。';
  @override
  String get syncPausedServerHint => '修正地址或手动同步后即可恢复。';
  @override
  String get syncPausedConfirmHint => '「立即同步」会先显示将被删除的内容，并请求确认。';
  @override
  String get syncNeedsConfirmation => '等待你的确认';
  @override
  String get syncMergeIntro => '不重叠的更改已自动合并；重叠的部分请选择保留哪一边。';
  @override
  String get syncMergeClean => '两个版本可以自动合并：没有重叠。';
  @override
  String get syncMergeNoBase => '没有可用于合并的共同版本：两个副本的每处不同都由你选择。';
  @override
  String syncMergeOverlap(int index, int total) => '第 $index 处重叠，共 $total 处';
  @override
  String get syncMergeFromLocal => '来自此设备';
  @override
  String get syncMergeFromRemote => '来自服务器';
  @override
  String get syncMergeRemovedLines => '已删除的行';
  @override
  String get syncMergeAbsentLines => '此副本中没有';
  @override
  String get syncMergeKeepLocal => '我的';
  @override
  String get syncMergeKeepRemote => '服务器的';
  @override
  String get syncMergeKeepBoth => '两者';
  @override
  String get syncMergeSave => '保存合并结果';
  @override
  String get syncMergeKeepWhole => '或保留其中一个完整副本';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => '跳过';
  @override
  String get welcomeNext => '下一步';
  @override
  String get welcomeBack => '上一步';
  @override
  String get welcomeStart => '开始写作';
  @override
  String get welcomeClose => '关闭';
  @override
  String get welcomeNotesTitle => '你的笔记就是文件';
  @override
  String get welcomeNotesBody =>
      '一条笔记就是一个 .md 文件，放在你选择的文件夹里。没有账号，'
      '也没有我们的专有格式：没有 Niman，它们依然属于你，还能与你'
      '自己的服务器同步。';
  @override
  String get welcomeModesTitle => '用你喜欢的方式写';
  @override
  String get welcomeModesBody =>
      '边写边看到排好版的笔记，或者直接写 Markdown。输入 [['
      ' 即可链接另一条笔记；公式和图表会自动绘制。';
  @override
  String get welcomeKindsTitle => '笔记不只是笔记';
  @override
  String get welcomeKindsBody =>
      '购物清单、看板、一叠卡片、一份演示。变的只是查看方式：文件仍是一'
      '条笔记。';
  @override
  String get welcomeWorkTitle => '着手做一件大事';
  @override
  String get welcomeWorkBody =>
      '一个项目可以装下一部小说、一门课程、一篇论文或一个软件。在白板上'
      '摆放笔记和图片，再用箭头把它们连起来。';
  @override
  String get welcomeReadTitle => '阅读与学习';
  @override
  String get welcomeReadBody =>
      'PDF、书籍和漫画会从你上次停下的地方打开。你高亮的内容会进入一'
      '条笔记，还能变成用来复习的卡片。';
  @override
  String get welcomeDaysTitle => '把握每一天';
  @override
  String get welcomeDaysBody =>
      '带截止日期和提醒的任务、日记里每天一条笔记、日历上的事件。主页汇'
      '集你今天需要的一切。';
  @override
  String get welcomeQuestionTitle => '你写过 Markdown 吗？';
  @override
  String get welcomeQuestionNote => '这只决定应用如何启动。你随时可以在 设置 → 编辑器 里打开或关闭任何编辑器。';
  @override
  String get welcomeAnswerNone => '从没写过';
  @override
  String get welcomeAnswerNoneHint => '使用实时编辑器，打开前不会提供 Markdown 源码。';
  @override
  String get welcomeAnswerSome => '会一点';
  @override
  String get welcomeAnswerSomeHint => '实时编辑器打开笔记；Markdown 源码只差一个开关。';
  @override
  String get welcomeAnswerFluent => '一直在用';
  @override
  String get welcomeAnswerFluentHint => 'Markdown 源码，与应用默认一致。';
  @override
  String get welcomeTourOffer => '带我看看这个应用';
  @override
  String get welcomeTourOfferNote => '第一个文库打开后，导览就会开始，并指向真实的控件。';
  @override
  String get welcomeDeckCommand => 'Niman 能做什么';
  @override
  String get welcomeTourCommand => '开始导览';
  @override
  String get tourDone => '完成';
  @override
  String get tourOfferTitle => '带你逛一圈？';
  @override
  String get tourOfferBody => '几步走过这个应用，指向真实的控件。你可以在任何一步停下，之后从命令面板继续。';
  @override
  String get tourOfferYes => '带我看看';
  @override
  String get tourOfferNo => '暂时不用';
  @override
  String get tourTreeTitle => '你的文库';
  @override
  String get tourTreeBody => '这就是你选的文件夹，一层一层。在 Niman 之外对文件做的任何改动，一落地就会出现在这里。';
  @override
  String get tourCreateTitle => '新建一条笔记';
  @override
  String get tourCreateBody => '笔记、列表、语音笔记、模板、文件夹和快速笔记都从这里开始。';
  @override
  String get tourNoteTitle => '一次一条笔记';
  @override
  String get tourNoteBody => '屏幕上的笔记；你打开过的会留在上面的标签页里，宽窗口时旁边还能再开一个面板。';
  @override
  String get tourModesTitle => '三种写法';
  @override
  String get tourModesBody =>
      '写 Markdown 源码、边写边看，或直接阅读——这个开关按笔记生效，打开哪种由文库设置决定。';
  @override
  String get tourToolbarTitle => '工具栏';
  @override
  String get tourToolbarBody => '对当前行设置格式，右键也有同样的操作。Niman 能读的每种语法都在速查表里。';
  @override
  String get tourCheatsheetTitle => '每种语法，就在旁边';
  @override
  String get tourCheatsheetBody => '这就是速查表。每个示例都可以复制，「插入」会把它放进你打开的笔记里。';
  @override
  String get tourCheatsheetOpen => '打开它';
  @override
  String get tourDockTitle => '大纲、标签、历史';
  @override
  String get tourDockBody => '笔记的大纲、标签和过去的版本，就在旁边。手机上笔记菜单会打开同样这三样。';
  @override
  String get tourLibraryTitle => '文库菜单';
  @override
  String get tourLibraryBody =>
      '你的文库名称显示在侧栏最上方。它的菜单可以打开另一个文库、查看同步、'
      '导入文件夹，或关闭当前文库。';
  @override
  String get tourPlacesBody =>
      '主页、笔记、待办、日记、书籍、学习、项目和统计，各有各的名字。右'
      '键点击其中一个会打开它的菜单：在笔记旁边打开，或从侧栏隐藏。';
  @override
  String get tourBarBody => '你最常用的四个位置，在“设置 → 导航”中选择。其余的在“更多”里。';
  @override
  String get tourColumnTitle => '每个位置一列';
  @override
  String get tourColumnBody =>
      '笔记旁边，每个位置都有自己的一列：笔记的树、待办的视图、日记的月份、'
      '书籍的书架、学习的牌组。点按当前所在的位置，可显示或隐藏这一列。';
  @override
  String get tourSearchBody => '笔记、任务、命令和设置合在一个搜索里：输入即可跳转到其中一项，或运行它。';
  @override
  String get tourCreatePhoneBody =>
      '“+”会打开“新建”面板：笔记、任务、事件、今天的日记条目等。长按则'
      '立即创建这个位置本身的内容。';
  @override
  String get tourMoreBody => '底栏放不下的位置，然后是文库——切换、同步、导入、回收站——和设置。';
  @override
  String get tourNotePhoneBody => '屏幕上的笔记。你打开的笔记保持打开：底栏里的数字会打开它们的列表。';
  @override
  String welcomePageOf(int page, int of) => '第 $page / $of 页';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => '勾选嵌套的复选框';
  @override
  String get cascadeChecklistSubtitle => '勾选一个复选框会同时勾选嵌套在它下面的。取消勾选则保持原样。';
  @override
  String get linkPreviewTitle => '链接预览';
  @override
  String get linkPreviewSubtitle =>
      '在阅读视图中将指针悬停在链接上，或在编辑器中按住 Ctrl（Mac 上为 '
      '⌘）悬停，即可在小卡片中查看链接指向的笔记。在触摸屏上，请在阅读视图中长按链接。';
  @override
  String get linkPreviewOpen => '打开';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => '重建索引';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => '你指的是 $fix 吗？';
  @override
  String get templateHintNoFix => '没有可用的修正 — 文本保持原样。';
  @override
  String get templateHintFixAction => '修正';
  @override
  String get templateHintDismissAction => '忽略';
  @override
  String templateProblems(int count) => '此模板中有 $count 个问题';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => '$named中的标题';
  @override
  String wikilinkBlocksIn(String named) => '$named中的区块';
  @override
  String get wikilinkHeadingsEverywhere => '整个资料库的标题';
  @override
  String get wikilinkBlocksEverywhere => '整个资料库的区块';
  @override
  String wikilinkPlacesIn(String named) => '$named中的位置';
  @override
  String get wikilinkThisNote => '本笔记';
  @override
  String wikilinkNoMatchHeading(String query) => '没有标题与「$query」匹配。';
  @override
  String wikilinkNoMatchBlock(String query) => '没有区块与「$query」匹配。';
  @override
  String wikilinkNoMatchNote(String query) => '没有笔记与「$query」匹配。';
  @override
  String wikilinkNoMatchFile(String query) => '没有与“$query”匹配的文件。';
  @override
  String get wikilinkNoHeading => '本笔记没有该名称的标题';
  @override
  String get wikilinkNoBlock => '本笔记没有该 ID 的区块';
  @override
  String get wikilinkNoHeadingAnywhere => '资料库中没有笔记含有这样的标题';
  @override
  String get wikilinkNoBlockAnywhere => '资料库中没有笔记含有该 ID 的区块';
  @override
  String get wikilinkNoNote => '资料库中没有这个名称或别名的内容';
  @override
  String wikilinkAlias(String alias) => '别名 $alias';
  @override
  String get wikilinkBookNote => '页码不是从列表中选择的，请直接输入数字。';
  @override
  String get wikilinkFooterMove => '移动';
  @override
  String get wikilinkFooterOr => '或';
  @override
  String get wikilinkFooterInsert => '插入';
  @override
  String get wikilinkFooterClose => '关闭';
  @override
  String get suggesterPageHint => '输入一个数字';
  @override
  String get suggesterChapterHint => '输入书中的一个文件名';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces => '左花括号没有闭合：没有任何内容关闭这个占位符';
  @override
  String get templateProblemEmptyPlaceholder => '空占位符：花括号之间没有名称';
  @override
  String templateProblemUnknownPlaceholder(String name) => '未知占位符「$name」';
  @override
  String templateProblemAskNoLabel(String name) => '「$name」没有标签：它什么都不问，占位符原样保留';
  @override
  String templateProblemCounterNoName(String name) =>
      '「$name」没有名称：它什么都不计数，占位符原样保留';
  @override
  String templateProblemCursorFilters(String name) =>
      '「$name」不接受筛选器：光标不会被放置，占位符原样保留';
  @override
  String get templateProblemUnclosedQuote => '日期格式中的引号没有闭合：其后的内容都按普通文本读取';
  @override
  String templateProblemUnknownDateToken(String token) => '未知的日期标记「$token」';
  @override
  String get templateProblemEmptyFilter => '空过滤器：「|」之后没有名称';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '「$filter」 移动日期：只有 $formats 接受移动，而且只能在其他任何过滤器之前';
  @override
  String templateProblemNotADateMove(String filter) =>
      '「$filter」 不是日期移动：移动是数量和单位，例如 「+7d」 或 「-1w」';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '「$filter」 对齐到 $units，而不是 「$unit」';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '「$filter」 的宽度需要一个数字，而 「$argument」 不是数字';
  @override
  String templateProblemUnknownFilter(String name) => '未知过滤器「$name」';
  @override
  String get diagramTitle => '图表';

  @override
  String get fullScreen => '全屏';
  @override
  String get commandInsertDiagram => '插入图表…';

  @override
  String get toolbarDiagram => '图表';

  @override
  String diagramAllKinds(int count) => '全部 $count 种';

  @override
  String get diagramCommonKinds => '常用类型';

  @override
  String diagramOpensBuilder(String kind) => '$kind，打开构建器';

  @override
  String diagramInsertsStarter(String kind) => '$kind，插入起始模板';

  @override
  String get diagramKindFlowchart => '流程图';

  @override
  String get diagramHintFlowchart => '步骤与分支';

  @override
  String get diagramKindSequence => '时序图';

  @override
  String get diagramHintSequence => '消息按先后顺序';

  @override
  String get diagramKindPie => '饼图';

  @override
  String get diagramHintPie => '整体的占比';

  @override
  String get diagramKindGantt => '甘特图';

  @override
  String get diagramHintGantt => '按日期安排任务';

  @override
  String get diagramKindMindMap => '思维导图';

  @override
  String get diagramHintMindMap => '围绕中心的想法';

  @override
  String get diagramKindTimeline => '时间线';

  @override
  String get diagramHintTimeline => '按顺序排列事件';

  @override
  String get diagramKindClass => '类图';

  @override
  String get diagramHintClass => '类型与关系';

  @override
  String get diagramKindState => '状态图';

  @override
  String get diagramHintState => '状态与转换';

  @override
  String get diagramKindEr => '实体关系图';

  @override
  String get diagramHintEr => '实体与关系';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => '人员与系统';

  @override
  String get diagramKindRequirement => '需求图';

  @override
  String get diagramHintRequirement => '需求及其满足方式';

  @override
  String get diagramKindJourney => '用户旅程';

  @override
  String get diagramHintJourney => '任务如何进行';

  @override
  String get diagramKindGitGraph => 'Git 图';

  @override
  String get diagramHintGitGraph => '分支与提交';

  @override
  String get diagramKindKanban => '看板';

  @override
  String get diagramHintKanban => '列中的卡片';

  @override
  String get diagramKindQuadrant => '象限图';

  @override
  String get diagramHintQuadrant => '两轴上的点';

  @override
  String get diagramKindXyChart => 'XY 图';

  @override
  String get diagramHintXyChart => '柱形与折线';

  @override
  String get diagramKindSankey => '桑基图';

  @override
  String get diagramHintSankey => '节点间的流向';

  @override
  String get diagramKindBlock => '块图';

  @override
  String get diagramHintBlock => '网格中的块';

  @override
  String get diagramKindPacket => '数据包图';

  @override
  String get diagramHintPacket => '按位划分字段';

  @override
  String get diagramKindRadar => '雷达图';

  @override
  String get diagramHintRadar => '各轴上的曲线';

  @override
  String get diagramKindTreemap => '矩形树图';

  @override
  String get diagramHintTreemap => '用面积表示树';

  @override
  String get diagramKindArchitecture => '架构图';

  @override
  String get diagramHintArchitecture => '服务与连接';

  @override
  String get commandExpandSelection => '扩大选区';

  @override
  String get commandShrinkSelection => '缩小选区';

  @override
  String get commandGoToHeading => '转到标题';

  @override
  String get commandGoToLine => '转到行';

  @override
  String get commandNextHeading => '下一个标题';

  @override
  String get commandPreviousHeading => '上一个标题';

  @override
  String get commandToggleFold => '切换折叠';

  @override
  String get commandFoldAll => '全部折叠';

  @override
  String get commandUnfoldAll => '全部展开';

  @override
  String goToLineHint(int line, int lines) =>
      '第 $line 行，共 $lines 行。输入行号，或 行:列。';

  @override
  String get commandInsertTemplate => '插入模板';
  @override
  String get commandInsertColumns => '插入分栏';

  @override
  String get commandInsertEisenhower => '插入艾森豪威尔矩阵';

  @override
  String get eisenhowerMatrix => '艾森豪威尔矩阵';

  @override
  String get commandInsertMindMap => '插入思维导图';

  @override
  String get commandConvertListToMindMap => '将列表转换为思维导图';
  @override
  String get commandMoveLineUp => '上移行';
  @override
  String get commandMoveLineDown => '下移行';
  @override
  String get commandDuplicateLineUp => '向上复制行';
  @override
  String get commandDuplicateLineDown => '向下复制行';
  @override
  String get commandDeleteLine => '删除行';
  @override
  String get commandInsertLineBelow => '在下方插入行';
  @override
  String get commandInsertLineAbove => '在上方插入行';
  @override
  String get commandSelectLine => '选择行';

  @override
  String get commandFormatTable => '格式化表格';
  @override
  String get commandGoToMatchingBracket => '转到匹配的括号';
  @override
  String get commandToggleComment => '切换注释';
  @override
  String get commandJoinLines => '合并行';
  @override
  String get commandUpperCase => '转换为大写';
  @override
  String get commandLowerCase => '转换为小写';
  @override
  String get commandTitleCase => '转换为标题大小写';
  @override
  String get commandSortLinesAscending => '升序排序行';
  @override
  String get commandSortLinesDescending => '降序排序行';
  @override
  String get toolMindMapSubtitle => '将光标处的列表替换为思维导图';

  @override
  String get toolMindMapNeedsList => '光标不在列表中';

  @override
  String get toolEisenhowerSubtitle => '紧急与重要任务的网格';

  @override
  String get eisenhowerUrgent => '紧急';

  @override
  String get eisenhowerNotUrgent => '不紧急';

  @override
  String get eisenhowerImportant => '重要';

  @override
  String get eisenhowerNotImportant => '不重要';

  @override
  String get toolNeedsEditor => '笔记未在编辑器中打开';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => '文字识别';

  @override
  String get ocrIntro =>
      '将扫描的 PDF 和图片中的文字识别到旁边的一篇笔记中。全部在本设备上运行：引擎和每种语言只在首次需要时下载一次。';

  @override
  String get ocrEngineTitle => '引擎';

  @override
  String get ocrEngineSystem => '系统库';

  @override
  String get ocrEngineBundled => '已包含在应用中';

  @override
  String get ocrEngineUnavailable => '此设备没有可用的引擎';

  @override
  String get ocrEngineDeleteTitle => '删除引擎？';

  @override
  String get ocrQualityTitle => '质量';

  @override
  String get ocrQualityFast => '快速';

  @override
  String get ocrQualityBest => '最佳';

  @override
  String get ocrQualityHint =>
      '快速：每种语言 1–4 MB，在任何设备上都很快。最佳：每种语言 10–15 '
      'MB，对难以识别的扫描件更准确，但慢两到三倍。每种质量各有自己的语言文件。';

  @override
  String get ocrLanguageTitle => '默认语言';

  @override
  String get ocrAlsoTitle => '第二语言';

  @override
  String get ocrAlsoSubtitle => '用于混合两种语言的页面';

  @override
  String get ocrAlsoNone => '无';

  @override
  String ocrOnDevice(String size) => '本设备上 · $size';

  @override
  String get ocrOtherLanguages => '其他语言';

  @override
  String ocrSearchLanguages(int count) => '搜索 $count 种语言';

  @override
  String get ocrLanguageDefault => '默认';

  @override
  String ocrLanguageDeleteTitle(String language) => '删除 $language？';

  @override
  String ocrDeleteBody(String size) => '这将释放 $size。文字识别需要时会重新下载。';

  @override
  String get ocrRecognizeAction => '识别文字';

  @override
  String get ocrPagesTitle => '页面';

  @override
  String ocrPagesAll(int count) => '全部 $count 页';

  @override
  String ocrPagesThis(int page) => '本页（第 $page 页）';

  @override
  String get ocrPagesFrom => '从';

  @override
  String get ocrPagesTo => '到';

  @override
  String get ocrSavedAs => '保存为';

  @override
  String get ocrSavedAsHint => '文件旁的一篇笔记，每页一节。搜索可以像找其他笔记一样找到它。';

  @override
  String get ocrPdfHasText => '此 PDF 已包含文本，可能无需识别。';

  @override
  String ocrNeedsDownload(String size) => '首先需要下载 $size';

  @override
  String get ocrNeedsDownloadHint => '只需一次：之后可离线使用。';

  @override
  String get ocrDownloadAndRecognize => '下载并识别';

  @override
  String ocrRecognizing(int page, int total) => '正在识别第 $page 页，共 $total 页';

  @override
  String get ocrPreparing => '正在下载识别所需的文件…';

  @override
  String ocrRecognized(int words) => '文字已识别 · $words 个词';

  @override
  String get ocrOpenText => '打开文字';

  @override
  String get ocrFailed => '文字识别失败';

  @override
  String get commandNeedOcrFile => '需要屏幕上有 PDF 或图片';

  @override
  String get ocrTextTitle => '文字';

  @override
  String get ocrScanTitle => '扫描件';

  @override
  String get ocrOpenAsNote => '作为笔记打开';

  @override
  String get ocrShowText => '显示文字';

  @override
  String get ocrHideText => '隐藏文字';

  @override
  String get ocrCopyText => '复制';
  @override
  String get ocrAreaTitle => '识别出的文字';
  @override
  String get ocrAreaAction => '区域文字';
  @override
  String get ocrAreaNothing => '未找到文字。';

  @override
  String ocrLostPlaces(int page, int lines) =>
      '第 $page 页：$lines 行在扫描件上失去了位置。那里的批注将对应整页。';

  @override
  String ocrRecognizeAgain(int page) => '重新识别第 $page 页';

  @override
  String get captureWebPage => '保存网页';

  @override
  String get capturePageField => '页面';

  @override
  String get captureFromClipboard => '取自剪贴板。';

  @override
  String get captureInvalidUrl => '网址以 http:// 或 https:// 开头。';

  @override
  String get captureRead => '读取';

  @override
  String get captureDownloading => '正在下载…';

  @override
  String captureDownloaded(String size) => '已下载 · $size';

  @override
  String captureFewWords(int words) => '仅找到 $words 个词';

  @override
  String get captureRunningBrowser => '正在浏览器中运行页面…';

  @override
  String get captureBrowserPrivacy =>
      '浏览器在后台运行，使用其专属的配置文件，结束后即删除：不会触及你的浏览器及其登录信息。';

  @override
  String get captureReadInBrowser => '在浏览器中运行页面后读取';

  @override
  String get captureNoArticle => '未找到文章：笔记将保留标题、描述和链接。';

  @override
  String get captureTitleField => '标题';

  @override
  String get captureFolderField => '文件夹';

  @override
  String get captureAddTag => '添加标签';

  @override
  String get capturePreview => '预览';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words 词 · $minutes 分钟';

  @override
  String captureDownloadPictures(int count, String folder) =>
      '将 $count 张图片下载到 $folder/';

  @override
  String get captureRemoved => '已移除';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts 个脚本和 $styles 个样式';

  @override
  String get captureRemovedMenu => '导航菜单';

  @override
  String get captureRemovedBanner => 'Cookie 横幅';

  @override
  String captureRemovedAround(int words) => '页面其余部分 · $words 词';

  @override
  String get captureSaveNote => '保存笔记';

  @override
  String get captureSaving => '正在保存…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman 无法读取此页面：它只在登录后或运行某个无法执行的脚本后才显示文字。[打开链接](<$url>)即可阅读。';

  @override
  String get captureFailScheme => '只能保存 http 和 https 页面。';

  @override
  String get captureFailRedirects => '该页面重定向次数过多。';

  @override
  String get captureFailTimeout => '页面未及时响应。';

  @override
  String get captureFailTooLarge => '页面大于 10 MB。';

  @override
  String get captureFailNotHtml => '这不是网页：而是文件、PDF 或图片。';

  @override
  String captureFailStatus(String code) => '网站返回了错误（$code）。';

  @override
  String get captureFailNetwork => '无法访问该页面：请检查网络连接。';

  @override
  String get captureDropHint => '松开以保存此页面';

  @override
  String get captureDropDetail => '将以此页面打开保存窗口。';

  @override
  String get captureSaveToNiman => '保存到 Niman';

  @override
  String get captureBackgroundHint => '你会返回浏览器；笔记准备好后会有通知告诉你。';

  @override
  String get captureAppendToNote => '追加到笔记';

  @override
  String get captureAppend => '追加';

  @override
  String captureReadingHost(String host) => '正在读取 $host…';

  @override
  String captureSavedTitle(String title) => '已保存：$title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words 词 · $images 张图片';

  @override
  String get captureSavedUnreadable => '已保存（无正文）';

  @override
  String captureUnreadableBody(String host) => '无法读取 $host：已保留标题、描述和链接';

  @override
  String captureQuoteAdded(String note) => '引用已追加到 $note';

  @override
  String captureQuoteFrom(String title) => '来自《$title》';

  @override
  String captureFailedTitle(String host) => '无法保存 $host';

  @override
  String get captureShowFolder => '显示文件夹';

  @override
  String get captureOpen => '打开';

  @override
  String get captureQuote => '引文';

  @override
  String captureNewNoteIn(String folder) => '在 $folder 中新建笔记';

  @override
  String captureDownloadPicturesTo(String folder) => '将图片下载到 $folder/';

  @override
  String get highlightAction => '高亮';

  @override
  String get highlightMark => '高亮';
  @override
  String get gatherHighlightsAction => '汇总高亮';
  @override
  String get gatherHighlightsEmpty => '尚无高亮或批注。';
  @override
  String get gatherHighlightsKeep => '保存到批注笔记';
  @override
  String get gatherHighlightsKept => '已保存到批注笔记。';
  @override
  String get gatherHighlightsHeading => '高亮';

  @override
  String get highlightRemove => '移除高亮';

  @override
  String get highlightFailed => '无法保存高亮';

  @override
  String get highlightYellow => '黄色';

  @override
  String get highlightGreen => '绿色';

  @override
  String get highlightBlue => '蓝色';

  @override
  String get highlightPink => '粉色';

  @override
  String get selectionListen => '朗读';

  @override
  String get highlightInYellow => '用黄色高亮';

  @override
  String get highlightInGreen => '用绿色高亮';

  @override
  String get highlightInBlue => '用蓝色高亮';

  @override
  String get highlightInPink => '用粉色高亮';

  @override
  String get otherApps => '其他应用';

  @override
  String otherAppsCount(int count) => '翻译、助手、搜索：$count 个应用';

  @override
  String get otherAppsPinned => '已固定';

  @override
  String get otherAppsAll => '全部';

  @override
  String get otherAppsPinHint => '图钉会把应用放到第一个面板，位于“其他应用”上方。';

  @override
  String otherAppsFailed(String app) => '$app 无法接收文本';

  @override
  String get otherAppsBack => '返回“更多”';

  @override
  String get highlightCopy => '复制';

  @override
  String get pasteAsMarkdown => '粘贴为 Markdown';

  @override
  String get pastedAsTable => '已粘贴为表格';

  @override
  String get pastedAsLink => '已粘贴为链接';

  @override
  String get pasteAsText => '粘贴为文本';

  @override
  String attachFailed(String name) => '无法附加 $name';

  @override
  String get pastedAsMarkdown => '已粘贴为 Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) => '已粘贴为 Markdown · 附 $host 的链接';

  @override
  String get settingsAreaNavigation => '导航';

  @override
  String get navigationIntro =>
      '把位置拖到你想要的地方；隐藏的位置仍可在命令面板中找到。在电脑上，左侧栏按此顺序显示除隐藏项以外的所有位置。';

  @override
  String get navigationScopeLibrary => '此资料库';

  @override
  String get navigationScopeDevice => '仅限此设备';

  @override
  String get tabMore => '更多';
  @override
  String get navigationPhoneBar => '手机栏';
  @override
  String get navigationSectionBar => '在栏中';
  @override
  String get navigationSectionMore => '在“更多”中';
  @override
  String get navigationSectionHidden => '已隐藏';
  @override
  String get navigationNothingHidden => '没有隐藏任何位置';
  @override
  String get navigationMoveToBar => '移到栏中';
  @override
  String get navigationMoveUnderMore => '移到“更多”';
  @override
  String get navigationBarFull => '栏中最多放四个位置：请先移出一个';
  @override
  String get navigationLastInBar => '栏中始终保留一个位置';
  @override
  String navigationNotInBar(String place) => '$place不能放在栏中';
  @override
  String backToPlace(String place) => '返回$place';
  @override
  String get morePlaces => '位置';
  @override
  String get moreImportConvert => '导入与转换';
  @override
  String moreSyncConflicts(int count) => count == 1 ? '1 个冲突' : '$count 个冲突';
  @override
  String get navigationAlwaysShown => '始终显示';
  @override
  String get featuresTitle => '功能';
  @override
  String get featureOffInFeatures => '在“功能”中已关闭';
  @override
  String get featureOffInLibrary => '在此文库中已关闭';
  @override
  String featureOffInLibraryNamed(String feature) => '$feature 在此文库中已关闭';
  @override
  String get featureNameSearch => '搜索';
  @override
  String get featureNameQuickNote => '快速笔记';
  @override
  String get featureNameTemplates => '模板';
  @override
  String get featureNameCapture => '网页保存';
  @override
  String get featureNameTodo => '待办与提醒';
  @override
  String get featureNameJournal => '日记';
  @override
  String get featureNameCalendar => '日历';
  @override
  String get featureNameLists => '列表';
  @override
  String get featureNameShopping => '购物清单';
  @override
  String get featureNameAudio => '语音笔记';
  @override
  String get featureNameTranscription => '转写';
  @override
  String get featureNameSlides => '幻灯片';
  @override
  String get featureNameFlashcards => '闪卡与学习';
  @override
  String get featureNameReaders => 'PDF、EPUB 和漫画阅读器';
  @override
  String get featureNameAnnotations => '批注';
  @override
  String get featureNameOcr => '文字识别';
  @override
  String get featureNameHome => '主页';
  @override
  String get featureNameWidgets => '主屏幕组件';
  @override
  String get featuresDescription => '此文库使用的内容。关闭某项不会从你的文件中删除任何内容。';
  @override
  String get featuresPresetLabel => '预设';
  @override
  String get featurePresetEverything => '全部';
  @override
  String get featurePresetWriting => '写作';
  @override
  String get featurePresetNotesOnly => '仅笔记';
  @override
  String get featurePresetTasks => '待办与日记';
  @override
  String get featurePresetCustom => '自定义';
  @override
  String get featurePresetEverythingHint => '整个应用';
  @override
  String get featurePresetWritingHint => '笔记、搜索、模板、阅读器';
  @override
  String get featurePresetNotesOnlyHint => '笔记、搜索、链接';
  @override
  String get featurePresetTasksHint => '待办、日记、日历、主页';
  @override
  String get featuresSectionFinding => '查找与写作';
  @override
  String get featuresSectionPlanning => '规划';
  @override
  String get featuresSectionKinds => '笔记类型';
  @override
  String get featuresSectionReading => '阅读';
  @override
  String get featuresSectionAround => '应用周边';
  @override
  String featureNeeds(String feature) => '需要$feature';
  @override
  String get featureAboutSearch => '在所有笔记中查找词语';
  @override
  String get featureAboutQuickNote => '一篇随手可用的笔记';
  @override
  String get featureAboutTemplates => '一开始就填好内容的新笔记';
  @override
  String get featureAboutCapture => '把网页和引文保存为笔记';
  @override
  String get featureAboutTodo => 'todo.txt 中的待办事项，带提醒';
  @override
  String get featureAboutJournal => '每天一篇笔记';
  @override
  String get featureAboutCalendar => 'calendar.txt 中的日程，带提醒';
  @override
  String get featureAboutLists => '带有可勾选项目的笔记';
  @override
  String get featureAboutShopping => '要买什么、买多少';
  @override
  String get featureAboutAudio => '保存在笔记里的语音录音';
  @override
  String get featureAboutTranscription => '把语音录音转成文字';
  @override
  String get featureAboutSlides => '以演示文稿的形式展示笔记';
  @override
  String get featureAboutFlashcards => '一问一答的卡片，帮助记忆';
  @override
  String get featureAboutKanban => '随着工作推进在各列之间移动的卡片';
  @override
  String get featureAboutReaders => '在 Niman 中打开 PDF、图书和漫画';
  @override
  String get featureAboutAnnotations => '为所读内容添加高亮和评论';
  @override
  String get featureAboutCatalogs => '从在线目录查找并下载图书';
  @override
  String get featureAboutOcr => '读取图片和扫描件中的文字';
  @override
  String get featureAboutHome => '由你选择磁贴的起始页';
  @override
  String get featureAboutWidgets => '手机主屏幕上的待办和笔记';
  @override
  String get featureOffSearch => '关闭：没有搜索界面和命令';
  @override
  String get featureOffQuickNote => '关闭：分享的文本改为进入导入';
  @override
  String get featureOffTemplates => '关闭：新笔记和日记条目以默认内容开始';
  @override
  String get featureOffCapture => '关闭：不捕获网页；链接仍是普通链接';
  @override
  String get featureOffTodo => '关闭：todo.txt 仍是普通文件；没有提醒';
  @override
  String get featureOffJournal => '关闭：条目仍是普通笔记';
  @override
  String get featureOffCalendar => '关闭：calendar.txt 仍是普通文件；没有日程提醒';
  @override
  String get featureOffKind => '关闭：这些笔记按普通笔记打开';
  @override
  String get featureOffTranscription => '关闭：没有转写操作；语音笔记仍可录制和播放';
  @override
  String get featureOffReaders => '关闭：它们在系统应用中打开';
  @override
  String get featureOffAnnotations => '关闭：没有高亮和标记；已有的笔记保留';
  @override
  String get featureOffOcr => '关闭：没有扫描；已识别的文字保留';
  @override
  String get featureOffHome => '关闭：没有主页界面和磁贴';
  @override
  String get featureOffWidgets => '关闭：小组件会显示此功能已关闭';
  @override
  String get featuresIntroTitle => '选择此文库使用的内容';
  @override
  String get featuresIntroBody =>
      'Niman 现在让你选择此文库使用的内容。目前全部开启；请关闭你不需要的。你以后可以在设置 → 功能中更改。';
  @override
  String get featuresIntroDone => '完成';
  @override
  String get featuresCreatedTitle => '这个文库用来做什么？';
  @override
  String get featuresCreatedBody =>
      '选一个起点。它只会设置下面的开关；你可以逐个切换，现在或以后在设置 → 功能中都可以。';
  @override
  String get featuresShowIntroTitle => '再次显示此简介';
  @override
  String get featuresShowIntroBody => '解释此界面的卡片。它不会更改任何开关。';
  @override
  String get featuresShowIntroAction => '显示';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '已取消 1 条提醒' : '已取消 $count 条提醒';
  @override
  String get navigationStart => '启动时打开';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden 已隐藏：应用将打开 $start。';

  @override
  String get newSlidesTitle => '新建幻灯片';

  @override
  String get newSlidesDefault => '我的幻灯片';

  @override
  String get showSlidesTooltip => '显示幻灯片';

  @override
  String get slidesPresent => '放映';

  @override
  String get slidesPresenterView => '演讲者视图';

  @override
  String get slidesMarkdownPreview => 'Markdown 预览';

  @override
  String get slidesExportPdf => '将幻灯片导出为 PDF';

  @override
  String get slidesSpeakerNotes => '演讲者备注';

  @override
  String get slidesOverview => '概览';

  @override
  String get slidesNotes => '备注';

  @override
  String get slidesExit => '退出';

  @override
  String get slidesPrevious => '上一张';

  @override
  String get slidesNext => '下一张';

  @override
  String get slidesNow => '当前';

  @override
  String get slidesElapsed => '已用时间';

  @override
  String get slidesSlideOnly => '仅幻灯片';

  @override
  String get slidesPause => '暂停';

  @override
  String get slidesRestart => '重新开始';

  @override
  String get slidesSwipeToExit => '向下滑动以退出';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => '需要打开的幻灯片笔记';

  @override
  String get slidesTemplateSecond => '第二张幻灯片';

  @override
  String get slidesTemplatePoint => '要点';

  @override
  String get slidesTemplateNote => '这里要说的话——只有你能看到。';

  @override
  String get tabHome => '主页';

  @override
  String get homeTileActions => '操作';

  @override
  String get homeTileJournalToday => '今日日志';

  @override
  String get homeTileTasksDue => '待办任务';

  @override
  String get homeTileRecent => '最近修改';
  @override
  String get homeTileContinueReading => '继续阅读';

  @override
  String get homeTilePinned => '已置顶';

  @override
  String get homeTileJournalCalendar => '日志日历';

  @override
  String get homeTileTopTags => '常用标签';

  @override
  String get homeTileRandomNote => '随机笔记';

  @override
  String get homeTileSearch => '已保存的搜索';

  @override
  String get homeJournalEmpty => '今天还没有写任何内容。';

  @override
  String get homeJournalWrite => '写今天的日志';

  @override
  String get homeTasksEmpty => '没有未完成的任务。';
  @override
  String get homeTileEventsToday => '今日事件';
  @override
  String get homeEventsEmpty => '今天没有事件';

  @override
  String get homeNotesEmpty => '还没有笔记。';
  @override
  String get homeReadingEmpty => '尚未开始阅读任何书籍、漫画或 PDF。';

  @override
  String get homePinnedEmpty => '置顶一条笔记，它就会显示在这里。';

  @override
  String get homeTagsEmpty => '还没有标签。';

  @override
  String get homeSearchEmpty => '没有匹配项。';

  @override
  String get homeSearchNoQuery => '还没有查询。';

  @override
  String get homeRandomAnother => '换一条';

  @override
  String get homeEdit => '编辑主页';

  @override
  String get homeEditDone => '完成';

  @override
  String get homeReset => '重置';

  @override
  String get homeResetTitle => '要重置主页吗？';

  @override
  String get homeResetBody => '所有磁贴都会恢复为默认主页。';

  @override
  String get homeUseLibraryTitle => '要使用资料库的主页吗？';

  @override
  String get homeUseLibraryBody => '此设备自己的主页将被丢弃，这里会重新显示资料库的主页。';

  @override
  String get homeUseLibraryConfirm => '丢弃';

  @override
  String get homeAddTiles => '添加磁贴';

  @override
  String get homeHiddenTiles => '已隐藏';

  @override
  String get homeTileOnHome => '已在主页';

  @override
  String get homeTileHide => '隐藏';

  @override
  String get homeTileShow => '显示';

  @override
  String get homeTileMove => '移动和调整大小';

  @override
  String get homeMoveLeft => '左移';

  @override
  String get homeMoveRight => '右移';

  @override
  String get homeMoveUp => '上移';

  @override
  String get homeMoveDown => '下移';

  @override
  String get homeWider => '加宽';

  @override
  String get homeNarrower => '变窄';

  @override
  String get homeTaller => '加高';

  @override
  String get homeShorter => '降低';

  @override
  String get homeTileSettings => '磁贴设置';

  @override
  String get homeSearchName => '名称';

  @override
  String get homeSearchQuery => '查询';

  @override
  String get homeSearchQueryHint => '词语，或 键 = 值';

  @override
  String get homeGridHint => '拖动磁贴可移动它，拖动它的角可调整大小。';

  @override
  String get homeColumnHint => '按住磁贴再拖动即可移动它，拖动它的角可调整大小。';

  @override
  String get homeActionAdd => '添加操作';

  @override
  String get homeActionAsk => '询问';

  @override
  String get homeActionAskHint => '按下按钮时询问';

  @override
  String get homeActionCaptureFolder => '捕获文件夹';

  @override
  String get homeActionDefaultFolder => '新笔记的位置';

  @override
  String get homeActionContext => '情境';

  @override
  String get homeActionEdit => '编辑操作';

  @override
  String get homeActionFieldAdd => '添加字段';

  @override
  String get homeActionFieldKey => 'Frontmatter 键';

  @override
  String get homeActionFields => '字段';

  @override
  String get homeActionFixed => '固定';

  @override
  String get homeActionFixedHint => '文字，或 {{date}}';

  @override
  String get homeActionFolder => '文件夹';

  @override
  String get homeActionIcon => '图标';

  @override
  String get homeActionKind => '执行';

  @override
  String get homeActionKindOpenNote => '打开笔记';

  @override
  String get homeActionLabel => '标签';

  @override
  String get homeActionNoNote => '未选择笔记';

  @override
  String get homeActionNote => '笔记';

  @override
  String get homeActionNoTemplate => '无：空白笔记';

  @override
  String get homeActionNoteName => '名称';

  @override
  String get homeActionOpenAfter => '创建后打开';

  @override
  String get homeActionProject => '项目';

  @override
  String get homeActionTemplate => '模板';

  @override
  String homeActionMissing(String path) => '$path 已不在资料库中';

  @override
  String get flashcardsName => '闪卡';
  @override
  String get newFlashcardsTitle => '新建闪卡';
  @override
  String get newFlashcardsDefault => '我的闪卡';
  @override
  String get showFlashcardsTooltip => '显示闪卡';
  @override
  String get flashcardsNoCategory => '无分类';
  @override
  String flashcardsDueCount(int count) => '$count 张待复习';
  @override
  String flashcardsNewCount(int count) => '$count 张新卡';
  @override
  String flashcardsCardCount(int count) => '$count 张卡片';
  @override
  String flashcardsStudyCount(int count) => '学习 $count';
  @override
  String flashcardsStudyCards(int count) => '学习 $count 张卡片';
  @override
  String get flashcardsStudyDeck => '学习此牌组';
  @override
  String get flashcardsAddCard => '添加卡片';
  @override
  String get flashcardsQuestion => '问题';
  @override
  String get flashcardsAnswer => '答案';
  @override
  String get flashcardsNextColumn => '下次';
  @override
  String get flashcardsDue => '待复习';
  @override
  String get flashcardsNew => '新卡';
  @override
  String flashcardsInDays(int count) => '$count 天后';
  @override
  String flashcardsInMonths(int count) => '$count 个月后';
  @override
  String flashcardsInYears(int count) => '$count 年后';
  @override
  String get flashcardsRepeated => '重复';
  @override
  String get flashcardsRepeatedTip => '此问题在牌组中出现多次';
  @override
  String get flashcardsEmpty => '还没有卡片';
  @override
  String get flashcardsEditCard => '编辑卡片';
  @override
  String get highlightCardsAction => '制作卡片';
  @override
  String get highlightCardsCommand => '用本书的高亮制作卡片…';
  @override
  String get highlightCardsTitle => '高亮制成的卡片';
  @override
  String get highlightCardsCategory => '牌组类别';
  @override
  String get highlightCardsExisting => '现有牌组…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      '已制作的卡片：$made · 已有：$already · $deck';
  @override
  String get highlightCardsNotDeck => '该笔记不是卡片牌组';
  @override
  String get highlightCardsNone => '没有可制作卡片的高亮';
  @override
  String get flashcardsSuspend => '暂停卡片';
  @override
  String get flashcardsResume => '恢复卡片';
  @override
  String get flashcardsBury => '推迟到明天';
  @override
  String get flashcardsSuspended => '已暂停';
  @override
  String get flashcardsBuried => '已推迟';
  @override
  String get flashcardsLeech => '难记';
  @override
  String get flashcardsSentence => '句子';
  @override
  String get flashcardsEditNote => '只要问题不变，复习进度就会保留。Niman 会在笔记中改写这张卡片。';
  @override
  String flashcardsKindRows(int count) => '表格行 $count';
  @override
  String flashcardsKindLines(int count) => '“::”行 $count';
  @override
  String flashcardsKindClozes(int count) => '填空 $count';
  @override
  String get flashcardsEditMarkdown => '以 Markdown 编辑';
  @override
  String get flashcardsColumnsTitle => '问题和答案列';
  @override
  String get flashcardsQuestionColumn => '问题列';
  @override
  String get flashcardsAnswerColumn => '答案列';
  @override
  String get flashcardsColumnsNone => '此笔记中没有超过两列的表格。';
  @override
  String get flashcardsResetAction => '重置此牌组的复习';
  @override
  String get flashcardsResetTitle => '重置复习？';
  @override
  String get flashcardsResetBody => '此牌组的每张卡片都会重新变为新卡。笔记不会改变。';
  @override
  String get flashcardsResetConfirm => '重置';
  @override
  String get commandNeedFlashcardNote => '需要打开一个闪卡笔记';

  @override
  String get flashcardsCardsLabel => '卡片';
  @override
  String get flashcardsShowAnswer => '显示答案';
  @override
  String get flashcardsGradeAgain => '重来';
  @override
  String get flashcardsGradeHard => '困难';
  @override
  String get flashcardsGradeGood => '良好';
  @override
  String get flashcardsGradeEasy => '简单';
  @override
  String get flashcardsToday => '今天';
  @override
  String get flashcardsTomorrow => '明天';
  @override
  String flashcardsReviewTitle(String deck) => '学习 · $deck';
  @override
  String flashcardsAgainCount(int count) => '重来 $count';
  @override
  String get flashcardsDoneToday => '今天完成了';
  @override
  String flashcardsReviewedCount(int count) => '已复习 $count';
  @override
  String flashcardsMinutes(int count) => '$count 分钟';
  @override
  String flashcardsNextOn(String when) => '下次：$when';
  @override
  String get flashcardsNothingScheduled => '没有已安排的卡片';
  @override
  String get flashcardsNextDeck => '下一个牌组';
  @override
  String get flashcardsBackToDeck => '返回牌组';
  @override
  String get flashcardsEndReview => '结束复习';
  @override
  String get tabStudy => '学习';
  @override
  String get studyEmpty => '还没有牌组';
  @override
  String get studyEmptyHint => '带有 type: flashcard 的笔记就是一个卡片牌组。';
  @override
  String get studyStatsTitle => '统计';
  @override
  String get studyStatsForecast => '未来14天待复习';
  @override
  String get studyStatsReviewed => '过去14天最后一次复习的卡片';
  @override
  String studyStatsRetention(int percent) => '记住：$percent%';
  @override
  String studyStatsStreak(int days) => '连续天数：$days';
  @override
  String get studyStatsToday => '今天';
  @override
  String get statisticsWeek => '周';
  @override
  String get statisticsMonth => '月';
  @override
  String get statisticsYear => '年';
  @override
  String get statisticsTasks => '完成的任务';
  @override
  String get statisticsJournal => '写日记的天数';
  @override
  String get statisticsBooks => '读完的书';
  @override
  String get statisticsReading => '阅读时间';
  @override
  String get statisticsStudy => '学习时间';
  @override
  String get statisticsCards => '复习的卡片';
  @override
  String get statisticsWords => '写下的字词';
  @override
  String get statisticsNotes => '新建的笔记';
  @override
  String statisticsSince(String date) => '自 $date 起';
  @override
  String statisticsHours(int hours) => '$hours 小时';
  @override
  String get statisticsFromFiles => '任务、写日记的天数和读完的书都从你的文件中统计，文件有多久就算多久。';
  @override
  String get statisticsFromRecord => '其他数字从开启记录的那天算起。';
  @override
  String get statisticsNothing => '这一天没有内容';
  @override
  String statisticsActiveDays(int days) => '活跃天数：$days';
  @override
  String get statisticsLess => '少';
  @override
  String get statisticsMore => '多';
  @override
  String get statisticsRecorded => '记录哪些内容';
  @override
  String get statisticsAskTitle => '要记录你在这个文库中的活动吗？';
  @override
  String get statisticsAskBody =>
      'Niman 已经从你的文件中统计任务、写日记的天数和读完的书。以下内容只能从现在开始统计：';
  @override
  String get statisticsReadingHint => '每天的分钟数，包括图书、PDF 和漫画';
  @override
  String get statisticsStudyHint => '每天的分钟数和卡片数';
  @override
  String get statisticsWordsHint => '每天写下的字词和新建的笔记，所有笔记合计';
  @override
  String get statisticsAskPrivacy =>
      '只保存每天的总数，放在文库自己的文件夹里：没有标题，也没有正文。它们'
      '会随文库同步。在与他人共享的文库中，是所有人的合计，不含姓名。';
  @override
  String get statisticsRecord => '记录';
  @override
  String get statisticsPrevious => '上一个时段';
  @override
  String get statisticsNext => '下一个时段';
  @override
  String get homeTileActivity => '活动';
  @override
  String get statisticsThisWeek => '本周';
  @override
  String get studyStatsRecorded => '过去 14 天复习的卡片';
  @override
  String get statisticsGoals => '目标';
  @override
  String get statisticsGoalsHint => '显示在统计页面和活动磁贴上。没有通知';
  @override
  String get statisticsGoalBooks => '一年读完的书';
  @override
  String get statisticsGoalMinutes => '每天阅读分钟数';
  @override
  String statisticsBooksIn(String year) => '$year 年的书';
  @override
  String get statisticsReadToday => '今天阅读';
  @override
  String statisticsOf(String done, String goal) => '$done / $goal';
  @override
  String get statisticsGoalNeedsReading => '需要记录阅读时间';
  @override
  String get featureAboutStatistics => '完成的任务、写日记的天数、读完的书，以及你允许统计的时间和字词';
  @override
  String get featureOffStatistics => '关闭：没有页面，也不记录任何内容。已记录的内容会保留';
  @override
  String get settingsWordsStatistics => '活动, 跟踪, 阅读时间, 字词, 隐私';
  @override
  String get settingsNewCardsPerDay => '每日新卡片';
  @override
  String get settingsNewCardsPerDayHint => '每个牌组。0 表示不显示新卡片。';
  @override
  String get settingsSuspendLeeches => '暂停难记卡片';
  @override
  String settingsSuspendLeechesHint(int lapses) => '忘记 $lapses 次的卡片不再出现。';
  @override
  String get settingsStudyStartOver => '重新开始';
  @override
  String get settingsResetAllReviews => '重置所有复习';
  @override
  String get resetAllReviewsTitle => '重置所有复习？';
  @override
  String get resetAllReviewsBody => '每个牌组的每张卡片都会重新变为新卡。不会更改任何笔记。';
  @override
  String get makeFlashcardsTitle => '制作闪卡';
  @override
  String get makeFlashcardsDeck => '牌组';
  @override
  String get makeFlashcardsDeckHint => '分类用 / 分隔。留空：无分类。';
  @override
  String get makeFlashcardsWrites => '写入 frontmatter';
  @override
  String makeFlashcardsAction(int count) => '制作 $count 张卡片';
  @override
  String get makeFlashcardsNone => '此笔记没有可制作卡片的表格、:: 行或高亮。';
  @override
  String get commandNeedPlainNote => '需要打开一个没有类型的笔记';
  @override
  String get commandNeedEditorOpen => '需要在编辑器中打开的笔记';
  @override
  String get studyNothingToday => '今天没有要学习的内容';
  @override
  String get featureNameKanban => '看板';
  @override
  String get newKanbanHere => '在此新建看板';
  @override
  String get newKanbanTitle => '新建看板';
  @override
  String get newKanbanDefault => '我的看板';
  @override
  String get featureNameWhiteboards => '白板';
  @override
  String get featureAboutWhiteboards => '自由排列卡片与箭头的画布';
  @override
  String get featureNameProjects => '项目';
  @override
  String get featureAboutProjects => '小说和其他作品，带有自己的笔记类型';
  @override
  String get novelType => '小说';
  @override
  String get novelManuscript => '书稿';
  @override
  String get novelScenes => '场景集';
  @override
  String get novelCharacters => '人物集';
  @override
  String get novelWorld => '世界';
  @override
  String get novelScene => '场景';
  @override
  String get novelCharacter => '人物';
  @override
  String get novelPlace => '地点';
  @override
  String get novelEvent => '事件';
  @override
  String get newProjectTitle => '新建项目';
  @override
  String get projectMakeFolder => '将此文件夹设为项目';
  @override
  String get projectFolderTaken => '这里已有同名的内容';
  @override
  String get projectTypeEmpty => '空白';
  @override
  String get projectTypeEmptyAbout => '只有一篇项目笔记';
  @override
  String get projectTypeNovelAbout => '场景、人物、地点、事件和书稿';
  @override
  String get courseType => '课程';
  @override
  String get projectTypeCourseAbout => '课、作业、主题和资料';
  @override
  String get researchType => '研究';
  @override
  String get projectTypeResearchAbout => '问题、资料、实验和草稿';
  @override
  String get thesisType => '论文';
  @override
  String get projectTypeThesisAbout => '问题、资料、实验和书稿';
  @override
  String get softwareType => '软件';
  @override
  String get projectTypeSoftwareAbout => '决定、版本、工作和问题';
  @override
  String get softwareBody => '这个程序做什么，为谁而做。';
  @override
  String get softwareDecision => '决定';
  @override
  String get softwareDecisions => '全部决定';
  @override
  String get softwareVersions => '全部版本';
  @override
  String get softwareWork => '工作';
  @override
  String get softwareWorks => '全部工作';
  @override
  String get softwareProblem => '问题';
  @override
  String get softwareProblems => '全部问题';
  @override
  String get softwareTaken => '决定日期';
  @override
  String get softwareWhy => '原因';
  @override
  String get softwareProposed => '提议';
  @override
  String get softwareInForce => '有效';
  @override
  String get softwareSuperseded => '已被取代';
  @override
  String get softwareReplaces => '取代';
  @override
  String get softwareReleaseDay => '发布日期';
  @override
  String get softwarePlanned => '计划中';
  @override
  String get softwareReleased => '已发布';
  @override
  String get softwareSeverity => '严重程度';
  @override
  String get softwareSevere => '严重';
  @override
  String get softwareMedium => '中等';
  @override
  String get softwareMinor => '轻微';
  @override
  String get softwareOpen => '未解决';
  @override
  String get softwareSolved => '已解决';
  @override
  String get softwareRejected => '放弃的方案';
  @override
  String get softwareNews => '新内容';
  @override
  String get softwareRepeat => '如何重现';
  @override
  String get softwareCause => '起因';
  @override
  String get softwareOpenProblems => '未解决的问题';
  @override
  String get softwareDecided => '有效的决定';
  @override
  String get softwareUnexplained => '没有原因的决定';
  @override
  String get researchBody => '你想弄清什么，以及为什么。';
  @override
  String get researchQuestions => '全部问题';
  @override
  String get researchSource => '资料';
  @override
  String get researchSources => '全部资料';
  @override
  String get researchExperiment => '实验';
  @override
  String get researchExperiments => '全部实验';
  @override
  String get researchDraft => '草稿';
  @override
  String get researchDrafts => '全部草稿';
  @override
  String get researchOpen => '未解决';
  @override
  String get researchPartly => '部分';
  @override
  String get researchSettled => '已解决';
  @override
  String get researchAnswer => '目前的答案';
  @override
  String get researchAgainst => '与之矛盾';
  @override
  String get researchToRead => '待读';
  @override
  String get researchRead => '已读';
  @override
  String get researchStart => '开始';
  @override
  String get researchEnd => '结束';
  @override
  String get researchToPrepare => '待准备';
  @override
  String get researchConcluded => '已结束';
  @override
  String get researchResult => '结果';
  @override
  String get researchCited => '引用的资料';
  @override
  String get researchToWrite => '待写';
  @override
  String get researchWriting => '写作中';
  @override
  String get researchRevising => '修改中';
  @override
  String get researchFinished => '已完成';
  @override
  String get researchMethod => '方法';
  @override
  String get researchObservations => '观察';
  @override
  String get researchUnderWay => '进行中的实验';
  @override
  String get researchOpposing => '相反的资料';
  @override
  String get researchUnasked => '没有问题的实验';
  @override
  String get courseBody => '这门课程讲什么。';
  @override
  String get courseProgress => '进度';
  @override
  String get courseNext => '接下来的作业';
  @override
  String get courseReview => '待复习';
  @override
  String get courseLesson => '课';
  @override
  String get courseLessons => '全部课';
  @override
  String get courseAssignment => '作业';
  @override
  String get courseAssignments => '全部作业';
  @override
  String get courseTopic => '主题';
  @override
  String get courseTopics => '全部主题';
  @override
  String get courseMaterial => '资料';
  @override
  String get courseMaterials => '全部资料';
  @override
  String get courseDue => '截止';
  @override
  String get courseToAttend => '待上';
  @override
  String get courseAttended => '已上';
  @override
  String get courseReviewed => '已复习';
  @override
  String get courseDoing => '进行中';
  @override
  String get courseHandedIn => '已提交';
  @override
  String get courseGrade => '成绩';
  @override
  String get courseUnderstood => '理解';
  @override
  String get courseNo => '否';
  @override
  String get coursePartly => '部分';
  @override
  String get courseYes => '是';
  @override
  String get courseNeeds => '先修';
  @override
  String get projectTypeOwnAbout => '来自你自己的模板';
  @override
  String get projectWillCreate => '将会创建';
  @override
  String projectWordsOf(int words, int goal) => '$words / $goal 字';
  @override
  String get projectsEmpty => '还没有项目';
  @override
  String get projectsEmptyHint => '项目把一部作品的笔记放在一起：一部小说，连同它的场景、人物和地点';
  @override
  String get projectsFolderTitle => '项目文件夹';
  @override
  String get projectsFolderSubtitle => '新项目';
  @override
  String sheetNoTemplate(String kind) => '该项目类型没有「$kind」的模板';
  @override
  String get sheetBrokenTemplate => '无法从模板中读取这类笔记的字段';
  @override
  String get sheetOpenTemplate => '打开模板';
  @override
  String get manuscriptColumns => '列';
  @override
  String get manuscriptList => '列表';
  @override
  String get manuscriptOrder => '排序方式';
  @override
  String get manuscriptGroup => '分组方式';
  @override
  String get manuscriptNoGroup => '不分组';
  @override
  String get manuscriptChapter => '章';
  @override
  String get manuscriptWords => '字数';
  @override
  String get manuscriptAddChapter => '添加章';
  @override
  String get manuscriptChapterHint => '章标题';
  @override
  String get manuscriptDeleteChapter => '删除章';
  @override
  String get manuscriptTakeOut => '从书中移出';
  @override
  String get manuscriptNotPlaced => '未安排';
  @override
  String get manuscriptNotPlacedAbout => '项目中没有任何章提到的笔记';
  @override
  String get showManuscriptTooltip => '显示书稿';
  @override
  String get whiteboardFromProject => '来自项目';
  @override
  String get whiteboardOnlyAbsent => '仅限此处没有的';
  @override
  String get whiteboardTurnInto => '转换为';
  @override
  String get whiteboardPlainNote => '普通笔记';
  @override
  String get whiteboardLayOutScenes => '按章排列';
  @override
  String get overviewLast => '从这里继续';
  @override
  String get overviewChecks => '待整理';
  @override
  String get overviewCustomise => '自定义';
  @override
  String get overviewAddPanel => '添加面板';
  @override
  String get overviewFromNotes => '来自项目的笔记';
  @override
  String get overviewFromScratch => '从头开始';
  @override
  String get overviewOwnView => '自己的视图';
  @override
  String get overviewOwnText => '一段文本';
  @override
  String get overviewPresent => '已经有了';
  @override
  String get overviewStandard => '恢复标准概览';
  @override
  String get overviewHalf => '半宽';
  @override
  String get overviewFull => '全宽';
  @override
  String get viewEdit => '编辑视图';
  @override
  String get viewInsert => '笔记视图';
  @override
  String get viewHow => '如何显示';
  @override
  String get viewParts => '现成部分';
  @override
  String get viewCounts => '计数';
  @override
  String get viewHintTable => '每条笔记一行，每个属性一列';
  @override
  String get viewHintCards => '每条笔记一张卡片，有图片时显示图片';
  @override
  String get viewHintColumns => '看板：把卡片移到另一列会修改它的笔记';
  @override
  String get viewHintCounts => '每个值有多少条笔记';
  @override
  String get viewHintProgress => '已写字数与目标的对比';
  @override
  String get viewHintProjects => '属于它的项目';
  @override
  String get viewHintChapters => '各章及其字数';
  @override
  String get viewHintTimeline => '按发生顺序列出发生的事';
  @override
  String get viewHintChecks => '还需要整理的内容';
  @override
  String get viewWhich => '哪些笔记';
  @override
  String get viewWhichHint => '一个或多个种类；不选则为所有种类的笔记';
  @override
  String get viewAddCondition => '添加条件';
  @override
  String get viewIs => '是';
  @override
  String get viewIsNot => '不是';
  @override
  String get viewHas => '存在';
  @override
  String get viewLacks => '缺少';
  @override
  String get viewRest => '其他要搜索的词';
  @override
  String get viewRestHint => '与搜索框写法相同：#tag、modified:2026-11、rating:>=4';
  @override
  String get viewWhere => '在哪里查找';
  @override
  String get viewHere => '此项目';
  @override
  String get viewEverywhere => '整个资料库';
  @override
  String get viewSees => '显示每条笔记的哪些内容';
  @override
  String get viewSeesHint => '按此顺序；拖动可移动';
  @override
  String get viewOrder => '分组和排序';
  @override
  String get viewNoGroup => '不分组';
  @override
  String get viewNoSort => '按搜索找到的顺序';
  @override
  String get viewMost => '最多';
  @override
  String get viewGroupHint => '每个值一个标题、一列或一个计数';
  @override
  String get viewShowText => '在笔记中显示文本';
  @override
  String get viewFix => '用编辑器修正';
  @override
  String get formatPanelNoView => '资料库之外没有可显示的笔记';
  @override
  String get viewNoProject => '这篇笔记不在任何项目中。';
  @override
  String get projectTypesTitle => '项目类型';
  @override
  String get projectTypesAbout => '已写好的笔记不会被改写：在这里移除的属性仍留在其中。';
  @override
  String get projectOverview => '概览';
  @override
  String get typeOverviewAbout => '这种类型的每个新项目都以这些面板开始。已有的项目保持不变。';
  @override
  String get typeOverviewNotesOf => '使用此项目的笔记';
  @override
  String get kindNewAbout => '一种笔记有自己的属性，就像场景有状态。之后再添加。';
  @override
  String get kindOne => '单个的名称';
  @override
  String get kindOneHint => '新建按钮上的名称。';
  @override
  String get kindMany => '统称';
  @override
  String get kindManyHint => '文件夹和面板的名称。';
  @override
  String get kindInOverview => '在概览中显示';
  @override
  String get kindInOverviewHint => '在此类型的新项目中加一个面板。';
  @override
  String get kindInProjects => '也加到已有的项目';
  @override
  String get kindInProjectsHint => '面板放在它们概览的末尾。';
  @override
  String get fieldNameHint => '在笔记的信息页上看到的名称。';
  @override
  String get fieldTextHint => '几个字，照你写的样子。';
  @override
  String get fieldNumberHint => '一个数字，用于比较和排序。';
  @override
  String get fieldDateHint => '日历中的一天。';
  @override
  String get fieldStoryDateHint => '故事中的一天，使用故事自己的历法。';
  @override
  String get fieldBooleanHint => '是或否，用复选框勾选。';
  @override
  String get fieldPictureHint => '资料库中的图片，显示在信息页上。';
  @override
  String get fieldFileHint => '资料库中的文件，从信息页打开。';
  @override
  String get fieldChoiceHint => '用于状态、角色、优先级：固定的值，可以计数，也可以分列。';
  @override
  String get fieldLinkHint => '另一篇笔记，点一下即可打开。';
  @override
  String get fieldLinksHint => '多篇笔记，每篇点一下即可打开。';
  @override
  String get fieldChoicesHint => '列和计数按此顺序排列。';
  @override
  String get fieldChoiceAdd => '添加值';
  @override
  String get fieldListHint => '在笔记列表中，标题旁边。';
  @override
  String get fieldTimelineHint => '在当天的卡片上：需要日期。';
  @override
  String get fieldWhiteboardHint => '笔记在白板上时，标题下方。';
  @override
  String get fieldSheetHint => '在笔记的信息页上始终显示。';
  @override
  String get fieldExample => '在笔记中的样子';
  @override
  String get fieldWritten => '在笔记中的写法';
  @override
  String get typeIntro => '什么是项目类型？';
  @override
  String get typeIntroOverview => '新项目打开时显示的面板。';
  @override
  String get typeIntroKinds => '笔记种类';
  @override
  String get typeIntroKindsHint => '场景、人物、地点：你需要的那些。';
  @override
  String get typeIntroFieldsHint => '每种记录什么，显示在哪里。';
  @override
  String get guideOpen => '打开指南';
  @override
  String get projectKindAdd => '添加笔记种类';
  @override
  String get projectTypeNews => '应用类型中的新内容';
  @override
  String get projectTypeNewsAbout => '此类型是一份副本。勾选的内容会添加进来，其他都不变。';
  @override
  String get fieldStoryDate => '故事日期';
  @override
  String get fieldPicture => '图片';
  @override
  String get fieldFile => '文件';
  @override
  String get fileFromDevice => '从此设备…';
  @override
  String get fieldChoice => '选项';
  @override
  String get fieldLink => '指向一篇笔记的链接';
  @override
  String get fieldLinks => '指向多篇笔记的链接';
  @override
  String get fieldChoices => '值，每行一个';
  @override
  String get fieldLinkAny => '任意笔记';
  @override
  String get fieldShownIn => '同时显示于';
  @override
  String get fieldRenameNotes => '也在笔记中重命名吗？';
  @override
  String get projectPartOf => '所属项目';
  @override
  String get overviewMisplaced => '属于自身，或属于不存在的项目';
  @override
  String get overviewLoose => '未归入章的笔记';
  @override
  String get overviewAlone => '未出场的人物';
  @override
  String get manuscriptSceneTitles => '笔记标题';
  @override
  String get manuscriptGone => '已不存在的笔记';
  @override
  String get storyRealCalendar => '真实历法';
  @override
  String get storyNewCalendar => '新建历法';
  @override
  String get storyMainCalendar => '主历法';
  @override
  String get storyMakeMain => '设为主历法';
  @override
  String get storyOtherCalendar => '一种读写日期的方式：笔记保留主历法的日期。';
  @override
  String get storyMonths => '月份';
  @override
  String get storyAddMonth => '添加月份';
  @override
  String get storyMonthBroken => '缺少天数';
  @override
  String get storyDays => '天数';
  @override
  String get storyLeapDays => '闰日';
  @override
  String get storyLeapEvery => '每几年一次';
  @override
  String get storyWeek => '星期名称';
  @override
  String get storyEra => '年份之后';
  @override
  String get storyEraBefore => '第一年之前';
  @override
  String get storyFirstDay => '它的第一天是';
  @override
  String get storySharedDay => '指定两者共同的一天';
  @override
  String get storySameDays => '两种历法中的同一天';
  @override
  String get storyTime => '时间';
  @override
  String get storyOutside => '历法中不存在的日期';
  @override
  String get storyDatesMoved => '这些日期将指向另一天';
  @override
  String get storyDatesLeave => '保留日期';
  @override
  String get storyDatesMove => '移动日期';
  @override
  String get timelineTitle => '时间线';
  @override
  String get timelineChronology => '事件顺序';
  @override
  String get timelinePlot => '情节';
  @override
  String get timelineCompact => '紧凑';
  @override
  String get timelineToScale => '按比例';
  @override
  String get timelineOutOfOrder => '不按时间顺序讲述';
  @override
  String get timelineNoDate => '没有日期';
  @override
  String get timelineAbout => '给笔记加上日期，它就会按事情发生的顺序出现在这里。';
  @override
  String get timelineChanged => '未完成：笔记已更改。请重试。';
  @override
  String get timelineBoth => '事件顺序与情节';
  @override
  String get timelinePresent => '在场';
  @override
  String get timelineTwice => '同时出现在两个场景';
  @override
  String get timelineSetTime => '设置时间';
  @override
  String get timelineRows => '行…';
  @override
  String get timelineAllRows => '全部';
  @override
  String get novelUntil => '直到';
  @override
  String get novelWhen => '时间';
  @override
  String get novelPov => '视角';
  @override
  String get novelStatus => '状态';
  @override
  String get novelPortrait => '肖像';
  @override
  String get novelRole => '角色';
  @override
  String get novelAge => '年龄';
  @override
  String get novelBorn => '出生';
  @override
  String get novelHome => '住处';
  @override
  String get novelWants => '渴望';
  @override
  String get novelFears => '恐惧';
  @override
  String get novelTies => '关系';
  @override
  String get novelPicture => '图片';
  @override
  String get novelIdea => '构思';
  @override
  String get novelDraft => '草稿';
  @override
  String get novelRevision => '修订';
  @override
  String get novelDone => '完成';
  @override
  String get novelProtagonist => '主角';
  @override
  String get novelAlly => '盟友';
  @override
  String get novelAntagonist => '反派';
  @override
  String get novelSpeaks => '说话方式';
  @override
  String get novelChanges => '什么会改变';
  @override
  String templateProblemFieldEmpty(String name) =>
      '「$name」 下面需要写它的设置，例如 label: 名称';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      '未知的字段类型 「$name」；可用的类型有: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      '未知的设置 「$name」；字段可以有: $settings';
  @override
  String get templateProblemFieldChoice => 'choice: 需要一个列表，例如 [a, b]';
  @override
  String get newWhiteboardHere => '在此新建白板';
  @override
  String get newWhiteboardTitle => '新建白板';
  @override
  String get newWhiteboardDefault => '我的白板';
  @override
  String get whiteboardChangedSize => '已调整大小';
  @override
  String get whiteboardChangedText => '文本已更改';
  @override
  String get whiteboardChangedColor => '颜色已更改';
  @override
  String get whiteboardChangedName => '已重命名';
  @override
  String get whiteboardChangedFile => '另一个文件';
  @override
  String get whiteboardChangedPart => '文件的另一部分';
  @override
  String get whiteboardChangedAddress => '另一个地址';
  @override
  String get whiteboardChangedBackground => '背景已更改';
  @override
  String get whiteboardChangedKind => '另一种卡片';
  @override
  String get whiteboardChangedOther => '其他详情已更改';
  @override
  String get whiteboardChangedLabel => '标签已更改';
  @override
  String get whiteboardChangedCards => '连接其他卡片';
  @override
  String get whiteboardChangedEnds => '连接边或端点已更改';
  @override
  String get whiteboardEmpty => '此白板为空。';
  @override
  String get whiteboardUnreadable => '无法读取此白板。';
  @override
  String whiteboardKeptTwice(String name) =>
      '“$name”：一段文本在两处被更改。两个版本都已保留，并排显示。';
  @override
  String get whiteboardChangedOnDisk => '另一个程序更改了此白板。该版本保留在历史记录中。';
  @override
  String get whiteboardSaveFailed => '无法保存此白板。Niman 会再试一次。';
  @override
  String get whiteboardGone => '此白板已不在磁盘上，其内容保留在这里。';
  @override
  String get whiteboardSaveAgain => '重新保存';
  @override
  String get whiteboardAddText => '添加文本卡片';
  @override
  String get whiteboardFit => '适应屏幕';
  @override
  String get whiteboardCards => '卡片';
  @override
  String get whiteboardArrows => '箭头';
  @override
  String get whiteboardTurnUndoNotice => '卡片已恢复为文本；笔记仍保留在文库中。';
  @override
  String get whiteboardIdTwice => '未更改：文件中的另一张卡片或箭头使用了相同的 ID。';
  @override
  String get whiteboardOutsideGroups => '不在分组中';
  @override
  String get whiteboardNoteMissing => '未找到笔记';
  @override
  String get whiteboardLookFor => '查找';
  @override
  String whiteboardInGroup(String group) => '分组：$group';
  @override
  String whiteboardArrowTo(String names) => '箭头指向：$names';
  @override
  String whiteboardArrowFrom(String names) => '箭头来自：$names';
  @override
  String whiteboardArrowBoth(String names) => '双向箭头：$names';
  @override
  String whiteboardArrowLine(String names) => '连线至：$names';
  @override
  String get whiteboardConnectCard => '连接到其他卡片';
  @override
  String get whiteboardMoveToGroup => '移动到其他分组';
  @override
  String get whiteboardAddToGroup => '在此添加卡片';
  @override
  String get whiteboardAddHere => '添加到屏幕中央';
  @override
  String get whiteboardAddLibraryNote => '文库中的笔记或文件';
  @override
  String get whiteboardAddSystemFile => '图片或文件';
  @override
  String get whiteboardAddFromLibrary => '添加笔记或文件';
  @override
  String get whiteboardFindFile => '搜索笔记和文件';
  @override
  String get whiteboardAlreadyHere => '已在此白板上';
  @override
  String get whiteboardEditText => '编辑文本';
  @override
  String get whiteboardFileMissing => '未找到文件';
  @override
  String get whiteboardKindText => '文本';
  @override
  String get whiteboardKindNote => '笔记';
  @override
  String get whiteboardKindPicture => '图片';
  @override
  String get whiteboardKindBook => '图书';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => '漫画';
  @override
  String get whiteboardKindAudio => '音频';
  @override
  String get whiteboardKindVideo => '视频';
  @override
  String get whiteboardKindWhiteboard => '白板';
  @override
  String get whiteboardKindFile => '文件';
  @override
  String get whiteboardKindPage => '网页';
  @override
  String get whiteboardKindGroup => '分组';
  @override
  String get whiteboardKindOther => '卡片';
  @override
  String get whiteboardEmptyText => '空文本';
  @override
  String get whiteboardUnnamedGroup => '未命名分组';
  @override
  String get whiteboardOpenAddressTitle => '用其他应用打开？';
  @override
  String get whiteboardOpenAddressBody => '此地址不是网页，将由其他应用打开：';
  @override
  String get whiteboardConnectPrompt => '点按箭头要指向的卡片';
  @override
  String get whiteboardAddCard => '添加';
  @override
  String get whiteboardGroupName => '分组名称';
  @override
  String get whiteboardArrowLabel => '箭头标签';
  @override
  String whiteboardArrowFromTo(String from, String to) => '从“$from”到“$to”的箭头';
  @override
  String get whiteboardArrowHeadStart => '起点带箭头';
  @override
  String get whiteboardArrowHeadEnd => '终点带箭头';
  @override
  String get whiteboardConnect => '连接';
  @override
  String whiteboardConnectFrom(String name) => '从“$name”';
  @override
  String get whiteboardBringToFront => '移到最前';
  @override
  String get whiteboardSendToBack => '移到最后';
  @override
  String get whiteboardTurnIntoNote => '转换为笔记';
  @override
  String get whiteboardCopyCards => '复制卡片';
  @override
  String get whiteboardPaste => '粘贴';
  @override
  String get whiteboardColorCyan => '青色';
  @override
  String get whiteboardChooseText => '选择文本';
  @override
  String whiteboardTextsTwice(int count) => '保留了两份的文本: $count';
  @override
  String whiteboardChosen(int count) => '已选择: $count';
  @override
  String get whiteboardFirstText => '第一份文本';
  @override
  String get whiteboardSecondText => '第二份文本';
  @override
  String get whiteboardMergedAlready => '已合并';
  @override
  String get whiteboardFromElsewhere => '来自其他位置';
  @override
  String get whiteboardExportPdf => '导出为 PDF';
  @override
  String get whiteboardZoomTo100 => '缩放到 100%';
  @override
  String get whiteboardNameNewNote => '笔记名称';
  @override
  String get whiteboardWebAddress => '网页地址';
  @override
  String get whiteboardSelectionLabel => '所选内容';
  @override
  String get kanbanColumnTodo => '待办';
  @override
  String get kanbanColumnDoing => '进行中';
  @override
  String get kanbanColumnDone => '已完成';
  @override
  String get showKanbanTooltip => '显示看板';
  @override
  String get kanbanAddCard => '添加卡片';
  @override
  String get kanbanAddColumn => '添加列';
  @override
  String get kanbanCardHint => '卡片标题';
  @override
  String get kanbanColumnHint => '列名称';
  @override
  String get kanbanCardActions => '卡片操作';
  @override
  String get kanbanColumnActions => '列操作';
  @override
  String get kanbanDeleteColumn => '删除列';
  @override
  String get kanbanMoveLeft => '向左移动';
  @override
  String get kanbanMoveRight => '向右移动';
  @override
  String get kanbanMoveUp => '向上移动';
  @override
  String get kanbanMoveDown => '向下移动';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      '第 $position 张卡片，共 $total 张，列：$column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      '已移至「$column」，第 $position 位，共 $total 位';
  @override
  String get kanbanMoveTo => '移动到…';
  @override
  String get kanbanLongPressHint => '长按卡片可移动';
  @override
  String get kanbanEmptyColumn => '此列中没有卡片';
  @override
  String get kanbanEditCard => '编辑卡片';
  @override
  String get kanbanSetLimit => '设置卡片上限…';
  @override
  String get kanbanClearLimit => '移除上限';
  @override
  String get kanbanLimitHint => '列中卡片数量上限';
  @override
  String get kanbanCollapseColumn => '折叠列';
  @override
  String get kanbanExpandColumn => '展开列';
  @override
  String get kanbanUnsorted => '无列';
  @override
  String get kanbanQueryNoColumns => '在 frontmatter 中添加 columns: 列表，以设定看板的列。';
  @override
  String kanbanQueryEmpty(String tag) => '还没有笔记带有 #$tag 标签';
  @override
  String taskLinkOpenTooltip(String path) => '打开 $path';
  @override
  String get tasksForNoteTitle => '本笔记的任务';
  @override
  String get tasksForNoteEmpty => '没有任务链接到本笔记';
  @override
  String get tasksForNoteNew => '新建任务';
  @override
  String get tasksForNoteNewHere => '为本笔记新建任务';
  @override
  String get moveToTasks => '移至任务';
  @override
  String get moveToTasksConfirm => '移动';
  @override
  String get movedToTasksOne => '已移至任务';
  @override
  String movedToTasks(int n) => '已将 $n 项移至任务';
  @override
  String get moveToTasksHasSubItems => '含有子项 — 请先移动子项';
  @override
  String get moveToTasksNeedsItem => '请将光标放在带复选框的项目上';
  @override
  String get moveToTasksSubtitle => '将带复选框的项目转为任务，并从笔记中移除';
  @override
  String get todoBlockTitle => '任务';
  @override
  String get todoBlockLinkedHere => '链接到此笔记';
  @override
  String todoBlockLinkedTo(String note) => '链接到 $note';
  @override
  String todoBlockProject(String name) => '项目 $name';
  @override
  String todoBlockContext(String name) => '情境 $name';
  @override
  String todoBlockTag(String name) => '标签 $name';
  @override
  String viewNot(String what) => '非 $what';
  @override
  String viewWith(String what) => '有 $what';
  @override
  String viewWithout(String what) => '无 $what';
  @override
  String get todoBlockDueOverdue => '已逾期';
  @override
  String get todoBlockDueToday => '今天到期';
  @override
  String todoBlockDueWithin(int days) => '$days 天内到期';
  @override
  String todoBlockDueOn(String date) => '到期 $date';
  @override
  String todoBlockDueBetween(String from, String to) => '到期 $from 至 $to';
  @override
  String todoBlockPriority(String range) => '优先级 $range';
  @override
  String get todoBlockDoneOnly => '已完成';
  @override
  String get todoBlockOpenAndDone => '未完成和已完成';
  @override
  String get todoBlockSortPriority => '按优先级';
  @override
  String get todoBlockSortFile => '按文件顺序';
  @override
  String todoBlockUnknownKey(String key) => '未知的键 $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      '未知的键 $key — 您是指 $suggestion 吗？';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      '无法读取 $key 的“$value”。应为：$expected';
  @override
  String todoBlockMissingValue(String key) => '$key 需要一个值';
  @override
  String get todoBlockNoColon => '应为“键: 值”';
  @override
  String todoBlockRepeatedKey(String key) => '$key 被指定了两次';
  @override
  String todoBlockLine(int n) => '代码块的第 $n 行';
  @override
  String todoBlockNoNote(String name) => '没有笔记与 $name 匹配';
  @override
  String todoBlockSeveralNotes(String name) => '有多篇笔记与 $name 匹配';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? '每天' : '每$n天';
  @override
  String recurWeeks(int n) => n == 1 ? '每周' : '每$n周';
  @override
  String recurMonths(int n) => n == 1 ? '每月' : '每$n个月';
  @override
  String recurYears(int n) => n == 1 ? '每年' : '每$n年';
  @override
  String recurBusinessDays(int n) => n == 1 ? '每个工作日' : '每$n个工作日';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule（$days）';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['第1个', '第2个', '第3个', '第4个', '最后一个'][i];
    return '$rule$ord${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule（从截止日起）';
  @override
  String get todoRepeat => '重复';
  @override
  String get todoRepeatNever => '从不';
  @override
  String get todoRepeatCustom => '自定义…';
  @override
  String get recurEvery => '每隔';
  @override
  String get recurUnitDays => '天';
  @override
  String get recurUnitWeeks => '周';
  @override
  String get recurUnitMonths => '个月';
  @override
  String get recurUnitYears => '年';
  @override
  String get recurFromDueDate => '从截止日起';
  @override
  String get recurFromCompletion => '从完成日起';

  @override
  String get settingsSectionDictionaries => '词典';

  @override
  String get dictionariesIntro => '词义会在本设备上保存的词典中查找，每种语言一部。查词从不联网。';

  @override
  String get dictionariesInstalled => '已安装';

  @override
  String get dictionariesDownload => '下载词典';

  @override
  String get dictionariesSearchHint => '搜索语言';

  @override
  String get dictionariesNoneInstalled => '尚未安装任何词典。';

  @override
  String get dictionariesUnavailable => '暂时没有可下载的词典。';

  @override
  String get dictionariesNoMatch => '没有与搜索相符的语言。';

  @override
  String get dictionariesAllInstalled => '所有可用的词典均已安装。';

  @override
  String dictionaryDefinitions(String language) => '释义语言：$language';

  @override
  String dictionaryServes(String languages) => '适用于：$languages';

  @override
  String dictionaryDeleteTitle(String language) => '删除$language词典？';

  @override
  String dictionaryDeleteBody(String size) => '将释放 $size。你可以再次下载。';

  @override
  String get dictionaryUnpacking => '正在解压…';

  @override
  String dictionaryIndexing(int percent) => '正在建立索引… $percent%';

  @override
  String dictionaryUnusable(String reason) => '无法使用：$reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      '无法删除$language词典：$reason';

  @override
  String get dictionaryPdfLanguageTitle => 'PDF 的语言';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF 不会说明自己使用哪种语言，因此在你于词义面板中更改之前，会使用文库的第一种拼写检查语言。该选择会按文件保存。';

  @override
  String get dictionaryNotice =>
      '词典保存在应用的数据文件夹中，而不是文库里：它们不会同步，也不是笔记。词典的索引被删除后会自动重建。';

  @override
  String get dictionaryLicense =>
      '文本来自 Wiktionary（CC BY-SA 4.0 和 GFDL），由 wiktextract 提取。';

  @override
  String dictionaryIndexFailed(String reason) => '无法建立索引：$reason';

  // Look up (#1383).
  @override
  String get lookUpAction => '查词';

  @override
  String get lookUpSelectWord => '选择一个词以查词';

  @override
  String get lookUpCopy => '复制释义';

  @override
  String get lookUpAnnotate => '以释义添加批注';

  @override
  String get lookUpLanguageTitle => '查询语言';

  @override
  String get lookUpBack => '返回上一次查词';

  @override
  String lookUpFromForm(String form) => '来自“$form”';

  @override
  String lookUpFromFormTags(String form, String tags) => '来自“$form”，$tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '“$lemma”的$tags';

  @override
  String lookUpFormOfPlain(String lemma) => '“$lemma”的变形';

  @override
  String get lookUpForms => '变形';

  @override
  String lookUpAlsoSpelled(String spelling) => '亦写作“$spelling”';

  @override
  String get lookUpDefinitionEnglish => '英文释义';

  @override
  String get lookUpDidYouMean => '您是不是要找';

  @override
  String get lookUpNearby => '相邻词条';

  @override
  String lookUpNoDefinition(String language) => '$language · 无释义';

  @override
  String lookUpNotFound(String language) => '$language 词典中没有此词条，也没有可据以推导的形式。';

  @override
  String lookUpNoPack(String language) => '此设备上没有 $language 词典。';

  @override
  String lookUpDownloadPack(String language, String size) =>
      '下载 $language · $size';

  @override
  String get lookUpOrChangeLanguage => '或更换语言';

  @override
  String lookUpNoPackOffered(String language) => '暂无可下载的 $language 词典。';

  @override
  String lookUpUnavailable(String language) => '无法使用 $language 词典。';

  @override
  String get lookUpOpenSettings => '在“设置”中打开词典';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': '名词',
    'name': '专有名词',
    'verb': '动词',
    'adj': '形容词',
    'adv': '副词',
    'pron': '代词',
    'det': '限定词',
    'prep': '介词',
    'postp': '后置词',
    'conj': '连词',
    'intj': '感叹词',
    'num': '数词',
    'article': '冠词',
    'particle': '助词',
    'prefix': '前缀',
    'suffix': '后缀',
    'phrase': '短语',
    'proverb': '谚语',
    'abbrev': '缩写',
    'contraction': '缩约形式',
    'masculine': '阳性',
    'feminine': '阴性',
    'neuter': '中性',
    'common': '通性',
    'singular': '单数',
    'plural': '复数',
    'dual': '双数',
    'first-person': '第一人称',
    'second-person': '第二人称',
    'third-person': '第三人称',
    'present': '现在时',
    'past': '过去时',
    'future': '将来时',
    'imperfect': '未完成过去时',
    'preterite': '简单过去时',
    'participle': '分词',
    'infinitive': '不定式',
    'gerund': '动名词',
    'indicative': '陈述式',
    'subjunctive': '虚拟式',
    'conditional': '条件式',
    'imperative': '祈使式',
    'comparative': '比较级',
    'superlative': '最高级',
    'diminutive': '指小形式',
    'nominative': '主格',
    'accusative': '宾格',
    'genitive': '属格',
    'dative': '与格',
    'definite': '定指',
    'indefinite': '不定指',
    'active': '主动',
    'passive': '被动',
    'alternative': '变体形式',
  };

  @override
  String get shortcutReaderSection => '阅读图书和 PDF';

  @override
  String get diagramBuilderTitleFlowchart => '新建流程图';
  @override
  String get diagramBuilderTitleSequence => '新建时序图';
  @override
  String get diagramBuilderTitlePie => '新建饼图';
  @override
  String get diagramBuilderTitleMindMap => '新建思维导图';
  @override
  String get diagramBuilderEditTitleMindMap => '编辑思维导图';
  @override
  String diagramBuilderSummaryMindMap(int topics) => '思维导图。主题：$topics。';
  @override
  String get diagramBuilderAddTopicUnder => '在此主题下添加主题';
  @override
  String get diagramBuilderAddTopicBeside => '在此主题旁添加主题';
  @override
  String get diagramBuilderDeleteTopicTitle => '删除这个主题？';
  @override
  String diagramBuilderDeleteTopicBody(int count) => '删除后，它下面的主题也会一并删除：$count。';
  @override
  String get diagramBuilderShapePlain => '无边框';
  @override
  String get diagramBuilderShapeCloud => '云朵';
  @override
  String get diagramBuilderShapeBang => '爆炸';
  @override
  String get diagramBuilderTitleGantt => '新建甘特图';
  @override
  String get diagramBuilderEditTitleGantt => '编辑甘特图';
  @override
  String diagramBuilderSummaryGantt(int tasks) => '甘特图。任务：$tasks。';
  @override
  String get diagramBuilderEmptyGantt => '添加任务以查看图表。';
  @override
  String get diagramBuilderAddTask => '任务';
  @override
  String get diagramBuilderAddTaskAfter => '在此任务之后添加任务';
  @override
  String get diagramBuilderTaskStarts => '开始';
  @override
  String get diagramBuilderTaskEnds => '结束';
  @override
  String get diagramBuilderTaskPrevious => '前一个任务结束时';
  @override
  String get diagramBuilderTaskOnDate => '指定日期';
  @override
  String diagramBuilderTaskUntil(String name) => '直到开始：$name';
  @override
  String get diagramBuilderTaskLasts => '持续';
  @override
  String get diagramBuilderTaskHours => '小时';
  @override
  String get diagramBuilderTaskMinutes => '分钟';
  @override
  String diagramBuilderTaskDateInvalid(String format) => '请按 $format 格式填写';
  @override
  String get diagramBuilderTaskProgress => '进度';
  @override
  String get diagramBuilderTaskPlanned => '计划中';
  @override
  String get diagramBuilderTaskActive => '进行中';
  @override
  String get diagramBuilderTaskDone => '已完成';
  @override
  String get diagramBuilderTaskCritical => '关键';
  @override
  String get diagramBuilderTaskMilestone => '里程碑';
  @override
  String get diagramBuilderDaysOff => '休息日';
  @override
  String get diagramBuilderDayOff => '日期';
  @override
  String get diagramBuilderAxisFormat => '坐标轴上的日期';
  @override
  String get diagramBuilderTitleTimeline => '新建时间线';
  @override
  String get diagramBuilderEditTitleTimeline => '编辑时间线';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      '时间线。时期：$periods。事件：$events。';
  @override
  String get diagramBuilderEmptyTimeline => '添加时期以查看时间线。';
  @override
  String get diagramBuilderAddPeriod => '时期';
  @override
  String get diagramBuilderDeletePeriodTitle => '删除这个时期？';
  @override
  String diagramBuilderDeletePeriodBody(int count) => '删除后，它的事件也会一并删除：$count。';
  @override
  String get diagramBuilderTitleState => '新建状态图';
  @override
  String get diagramBuilderEditTitleState => '编辑状态图';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      '状态图。状态：$states。箭头：$arrows。';
  @override
  String get diagramBuilderEmptyState => '添加状态以查看图表。';
  @override
  String diagramBuilderStatesTab(int count) => '状态 $count';
  @override
  String get diagramBuilderAddState => '状态';
  @override
  String get diagramBuilderAddStateAfter => '在此状态之后添加状态';
  @override
  String get diagramBuilderAddStateBeside => '在此状态旁添加状态';
  @override
  String get diagramBuilderShapeStart => '开始';
  @override
  String get diagramBuilderShapeEnd => '结束';
  @override
  String get diagramBuilderShapeFork => '分叉或汇合';
  @override
  String get diagramBuilderNoStates => '还没有状态。请在下方添加。';
  @override
  String get diagramBuilderNoStateArrows => '还没有箭头。用箭头连接两个状态。';
  @override
  String get diagramBuilderDeleteStateTitle => '删除这个状态？';
  @override
  String diagramBuilderGroupStates(int count) => '包含的状态：$count';
  @override
  String get diagramBuilderNoStateGroups => '还没有分组。分组是包含其他状态的状态。';
  @override
  String diagramBuilderNoteOn(String name) => '注释对象：$name';
  @override
  String get diagramBuilderClose => '关闭';
  @override
  String get diagramBuilderInsert => '插入';
  @override
  String get diagramBuilderDiscardTitle => '放弃这个图表？';
  @override
  String get diagramBuilderDiscardBody => '你在这里做的内容还没有进入笔记。';
  @override
  String get diagramBuilderDiscard => '放弃';
  @override
  String get diagramBuilderKeepEditing => '继续编辑';
  @override
  String get diagramBuilderPreviewCaption => '由 Niman 绘制，与在笔记中的显示一致';
  @override
  String get diagramBuilderMermaidText => 'Mermaid 文本';
  @override
  String get diagramBuilderFit => '适应视图';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      '流程图。步骤：$steps。箭头：$arrows。';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      '时序图。参与者：$participants。消息和备注：$items。';
  @override
  String diagramBuilderSummaryPie(int slices) => '饼图。扇区：$slices。';
  @override
  String get diagramBuilderEmptyFlowchart => '添加一个步骤即可看到流程图。';
  @override
  String get diagramBuilderEmptySequence => '添加一个参与者即可看到图表。';
  @override
  String get diagramBuilderEmptyPie => '添加一个数值大于零的扇区即可看到饼图。';
  @override
  String get diagramBuilderCannotDraw => '暂时无法绘制。';
  @override
  String get diagramBuilderMore => '更多操作';
  @override
  String get diagramBuilderDragHandle => '拖动以重新排序';
  @override
  String get diagramBuilderLabel => '标签';
  @override
  String get diagramBuilderText => '文本';
  @override
  String get diagramBuilderFrom => '从';
  @override
  String get diagramBuilderTo => '到';
  @override
  String get diagramBuilderTitle => '标题';
  @override
  String get diagramBuilderShowValues => '显示数值';
  @override
  String get diagramBuilderSlices => '扇区';
  @override
  String diagramBuilderTotal(String total) => '共 $total';
  @override
  String get diagramBuilderAddSlice => '扇区';
  @override
  String get diagramBuilderValue => '数值';
  @override
  String get diagramBuilderValueDown => '减小数值';
  @override
  String get diagramBuilderValueUp => '增大数值';
  @override
  String get diagramBuilderValueInvalid => '请输入大于零的数字';
  @override
  String get diagramBuilderDirection => '方向';
  @override
  String get diagramBuilderDirectionDown => '向下';
  @override
  String get diagramBuilderDirectionRight => '向右';
  @override
  String get diagramBuilderDirectionUp => '向上';
  @override
  String get diagramBuilderDirectionLeft => '向左';
  @override
  String diagramBuilderStepsTab(int count) => '步骤 $count';
  @override
  String diagramBuilderArrowsTab(int count) => '箭头 $count';
  @override
  String get diagramBuilderAddStep => '步骤';
  @override
  String get diagramBuilderAddChoice => '判断';
  @override
  String get diagramBuilderAddArrow => '箭头';
  @override
  String get diagramBuilderShape => '形状';
  @override
  String get diagramBuilderShapeBox => '方框';
  @override
  String get diagramBuilderShapeRounded => '圆角框';
  @override
  String get diagramBuilderShapePill => '胶囊形';
  @override
  String get diagramBuilderShapeChoice => '判断';
  @override
  String get diagramBuilderShapeCircle => '圆形';
  @override
  String get diagramBuilderNoSteps => '还没有步骤。请在下方添加。';
  @override
  String get diagramBuilderNoArrows => '还没有箭头。用箭头连接两个步骤。';
  @override
  String get diagramBuilderDeleteStepTitle => '删除这个步骤？';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      '删除后，与它相连的箭头也会一并删除：$arrows。';
  @override
  String get diagramBuilderEdit => '编辑';
  @override
  String get diagramBuilderNewArrow => '新建箭头';
  @override
  String get diagramBuilderEditArrow => '编辑箭头';
  @override
  String get diagramBuilderSwap => '交换起点和终点';
  @override
  String get diagramBuilderLine => '线条';
  @override
  String get diagramBuilderLineSolid => '实线';
  @override
  String get diagramBuilderLineDotted => '点线';
  @override
  String get diagramBuilderLineThick => '粗线';
  @override
  String get diagramBuilderLineHidden => '隐藏';
  @override
  String get diagramBuilderEnds => '端点';
  @override
  String get diagramBuilderEndsArrow => '箭头';
  @override
  String get diagramBuilderEndsBoth => '双向';
  @override
  String get diagramBuilderEndsNone => '无';
  @override
  String get diagramBuilderEndsCircle => '圆点';
  @override
  String get diagramBuilderEndsCross => '叉号';
  @override
  String get diagramBuilderArrowAdd => '添加箭头';
  @override
  String get diagramBuilderArrowSave => '保存';
  @override
  String get diagramBuilderAddAfter => '在此步骤之后添加步骤';
  @override
  String get diagramBuilderAddBeside => '在此步骤旁添加步骤';

  @override
  String get diagramBuilderDrawingTab => '图形';

  @override
  String get diagramBuilderListTab => '列表';

  @override
  String get diagramBuilderDragToConnect => '拖动以连接';

  @override
  String get diagramBuilderAddParticipantAfter => '在此参与者之后添加参与者';
  @override
  String get diagramBuilderShapeDoubleCircle => '双圆形';
  @override
  String get diagramBuilderShapeSubroutine => '子流程';
  @override
  String get diagramBuilderShapeDatabase => '数据库';
  @override
  String get diagramBuilderShapeHexagon => '六边形';
  @override
  String get diagramBuilderShapeFlag => '旗形';
  @override
  String get diagramBuilderShapeParallelogram => '向右倾斜的平行四边形';
  @override
  String get diagramBuilderShapeParallelogramAlt => '向左倾斜的平行四边形';
  @override
  String get diagramBuilderShapeTrapezoid => '梯形';
  @override
  String get diagramBuilderShapeTrapezoidAlt => '倒梯形';
  @override
  String get diagramBuilderColour => '颜色';
  @override
  String get diagramBuilderColourNone => '无';
  @override
  String get diagramBuilderColourGrey => '灰色';
  @override
  String get diagramBuilderColourRed => '红色';
  @override
  String get diagramBuilderColourOrange => '橙色';
  @override
  String get diagramBuilderColourYellow => '黄色';
  @override
  String get diagramBuilderColourGreen => '绿色';
  @override
  String get diagramBuilderColourTeal => '青色';
  @override
  String get diagramBuilderColourBlue => '蓝色';
  @override
  String get diagramBuilderColourPurple => '紫色';
  @override
  String get diagramBuilderColourOther => '其他…';
  @override
  String get diagramBuilderColourCustom => '自定义';
  @override
  String diagramBuilderColourClass(String name) => '类：$name';
  @override
  String diagramBuilderGroupsTab(int count) => '分组 $count';
  @override
  String get diagramBuilderGroup => '分组';
  @override
  String get diagramBuilderGroupNone => '无分组';
  @override
  String get diagramBuilderGroupNew => '新建分组';
  @override
  String diagramBuilderGroupSteps(int count) => '包含的步骤：$count';
  @override
  String get diagramBuilderNoGroups => '还没有分组。分组是围住若干步骤、带标题的外框。';
  @override
  String get diagramBuilderDirectionAsChart => '与流程图相同';
  @override
  String get diagramBuilderRemoveGroupTitle => '移除这个分组？';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      '其中的内容会保留。与分组相连的箭头也会一并移除：$arrows。';
  @override
  String get diagramBuilderEmptyGroupTitle => '删除一些箭头？';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      '箭头不能连到空分组，也不能把分组与其内部的内容相连。将删除的箭头：$arrows。';
  @override
  String get diagramBuilderKept => '原样保留';
  @override
  String diagramBuilderKeptAfter(String name) => '位于其后：$name';
  @override
  String get diagramBuilderKeptAtStart => '在开头';
  @override
  String get diagramBuilderBlock => '块';
  @override
  String get diagramBuilderBlockAlt => '多选一';
  @override
  String get diagramBuilderBlockOpt => '可选';
  @override
  String get diagramBuilderBlockLoop => '循环';
  @override
  String get diagramBuilderBlockPar => '并行';
  @override
  String get diagramBuilderBlockCritical => '关键';
  @override
  String get diagramBuilderBlockBreak => '中断';
  @override
  String get diagramBuilderBlockRect => '彩色背景';
  @override
  String get diagramBuilderBlockSection => '分支';
  @override
  String get diagramBuilderBlockAddSection => '添加分支';
  @override
  String diagramBuilderBlockEnd(String block) => '块结束：$block';
  @override
  String get diagramBuilderBlockWrap => '放入块中';
  @override
  String get diagramBuilderActivationStart => '变为激活';
  @override
  String get diagramBuilderActivationEnd => '不再激活';
  @override
  String get diagramBuilderActivity => '激活状态';
  @override
  String get diagramBuilderActivityNone => '不变';
  @override
  String get diagramBuilderActivityReceiver => '接收方变为激活';
  @override
  String get diagramBuilderActivitySender => '发送方不再激活';
  @override
  String get diagramBuilderActivityStray => '它在此处并未激活，因此其他 Mermaid 应用会拒绝此图表。';
  @override
  String get diagramBuilderNumbering => '消息编号';
  @override
  String get diagramBuilderNumberingOn => '从此处显示';
  @override
  String get diagramBuilderNumberingOff => '从此处隐藏';
  @override
  String get diagramBuilderNumberingStart => '起始编号';
  @override
  String get diagramBuilderNumberingStep => '递增值';
  @override
  String get diagramBuilderBox => '外框';
  @override
  String get diagramBuilderBoxNone => '无外框';
  @override
  String get diagramBuilderBoxNew => '新建外框';
  @override
  String get diagramBuilderParticipants => '参与者';
  @override
  String get diagramBuilderParticipant => '参与者';
  @override
  String get diagramBuilderActor => '角色';
  @override
  String get diagramBuilderName => '名称';
  @override
  String get diagramBuilderMoveLeft => '左移';
  @override
  String get diagramBuilderMoveRight => '右移';
  @override
  String get diagramBuilderRemoveParticipantTitle => '移除这个参与者？';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      '移除后，提到它的消息和备注也会一并移除：$count。';
  @override
  String get diagramBuilderRemove => '移除';
  @override
  String get diagramBuilderMessages => '消息（按顺序）';
  @override
  String get diagramBuilderNoMessages => '还没有消息。';
  @override
  String get diagramBuilderAddMessage => '消息';
  @override
  String get diagramBuilderAddNote => '备注';
  @override
  String get diagramBuilderReply => '回复';
  @override
  String get diagramBuilderMessageKind => '箭头样式';
  @override
  String get diagramBuilderMsgRequest => '请求';
  @override
  String get diagramBuilderMsgLine => '实线';
  @override
  String get diagramBuilderMsgDashedLine => '虚线';
  @override
  String get diagramBuilderMsgCross => '叉号';
  @override
  String get diagramBuilderMsgDashedCross => '虚线叉号';
  @override
  String get diagramBuilderMsgAsync => '异步';
  @override
  String get diagramBuilderMsgDashedAsync => '虚线异步';
  @override
  String get diagramBuilderNotePlacement => '位置';
  @override
  String get diagramBuilderNoteLeft => '在左侧';
  @override
  String get diagramBuilderNoteRight => '在右侧';
  @override
  String get diagramBuilderNoteOver => '覆盖';
  @override
  String get diagramBuilderNoteAcross => '跨越到';
  @override
  String get diagramBuilderNoteAcrossNone => '仅一个';

  @override
  String get diagramBuilderEditTitleFlowchart => '编辑流程图';
  @override
  String get diagramBuilderEditTitleSequence => '编辑时序图';
  @override
  String get diagramBuilderEditTitlePie => '编辑饼图';
  @override
  String get diagramBuilderSave => '保存';
  @override
  String get diagramEdit => '编辑图表';
  @override
  String get diagramEditAsText => '以文本形式编辑';
  @override
  String get diagramSaveImage => '保存为图片';
  @override
  String get diagramRefusedTitle => '此图表无法在此编辑';
  @override
  String diagramRefusedLine(int line, String reason) => '第 $line 行：$reason';
  @override
  String get diagramRefusedTooLarge => '此图表行数过多，无法在此方便地编辑。请以文本形式编辑。';
  @override
  String get diagramRefusedNested => '此图表位于引用或列表中，可视化编辑器无法处理。请以文本形式编辑。';
  @override
  String get diagramChangedTitle => '图表已更改';
  @override
  String get diagramChangedBody => '笔记中的图表与您打开的不是同一个：它在此期间已被修改。保存会覆盖该修改。';
  @override
  String get diagramChangedAddBelow => '作为新图表添加到下方';
  @override
  String get diagramIssueComment => '包含注释（以 %% 开头的一行）。';
  @override
  String get diagramIssueDirective => '包含 %%{ }%% 指令。';
  @override
  String get diagramIssueFrontMatter => '包含 front matter 块（---）。';
  @override
  String get diagramIssueStyling => '包含可视化编辑器无法对应到其目标的样式行（class 或 linkStyle）。';
  @override
  String get diagramIssueSubgraph =>
      '包含可视化编辑器无法保留的 subgraph：名称已被使用、为空却有箭头指向它，或方向写在所有 subgraph 之外。';
  @override
  String get diagramIssueBlock => '包含与所属块不匹配的 else、and、option 或 end。';
  @override
  String get diagramIssueGroup => '包含空的 box，或其中不只是并排参与者的 box。';
  @override
  String get diagramIssueLifeline => '某个参与者在过程中被创建或销毁（create 或 destroy）。';
  @override
  String get diagramIssueMetadata => '包含可视化编辑器不会保留的无障碍文本。';
  @override
  String get diagramIssueEdge => '某个箭头的写法是可视化编辑器不提供的。';
  @override
  String get diagramIssueRepeatedDefinition => '某项以两种不同的方式被定义了两次。';
  @override
  String get diagramIssueMessageArrow => '某条消息使用了可视化编辑器不提供的箭头。';
  @override
  String get diagramIssueNotePlacement => '某个备注以可视化编辑器不提供的方式放置在参与者上。';
  @override
  String get diagramIssueIdentifier => '某个 id 无法原样保留。';
  @override
  String get diagramIssueValue => '某个扇区的数值不大于零。';
  @override
  String get diagramIssueUnknownStatement => '可视化编辑器不认识此语句。';
  @override
  String get diagramIssueSyntaxError => 'Mermaid 无法读取此行。';
  @override
  String get diagramIssueWrongKind => '这种图表没有对应的表单。';
  @override
  String get diagramIssueNotEquivalent => '可视化编辑器无法将此图表按绘制的样子原样写回。';
  @override
  String get commandNeedDiagramAtCaret => '需要光标位于饼图、流程图或时序图中';
  @override
  String get commandNeedReadsAloud => '需要支持朗读的设备';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      '第 $page 页，共 $pages 页 · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      '第 $first–$last 页，共 $pages 页 · $percent%';
  @override
  String get comicLookTitle => '漫画外观';
  @override
  String get comicMoreTooltip => '此漫画的更多操作';
  @override
  String get comicProgressHint => '点按或拖动以跳转到某页';
  @override
  String get comicAppliesTo => '适用于';
  @override
  String get comicScopeThis => '此漫画';
  @override
  String get comicScopeLibrary => '此文库中的所有漫画';
  @override
  String get comicScopeDevice => '从外部打开的所有漫画';
  @override
  String comicScopeThisHint(String name) => '$name：这些选择仅在此处有效。';
  @override
  String get comicScopeLibraryHint => '此文库中每部漫画的起点。';
  @override
  String get comicScopeDeviceHint => '此设备上从文库外部打开的每部漫画的起点。';
  @override
  String get comicModeTitle => '阅读';
  @override
  String get comicModePages => '一次一页';
  @override
  String get comicModeStream => '连续滚动';
  @override
  String get comicWidthTitle => '页面宽度';
  @override
  String get comicWidthAutomatic => '自动';
  @override
  String get comicWidthCustom => '自定义';
  @override
  String get comicWidthWindow => '整个窗口';
  @override
  String get comicWidthHint => '在更窄的屏幕上，页面会占满屏幕。';
  @override
  String get comicAxisTitle => '翻页方向';
  @override
  String get comicAxisHorizontal => '水平';
  @override
  String get comicAxisVertical => '垂直';
  @override
  String get comicDirectionTitle => '阅读方向';
  @override
  String get comicDirectionLtr => '从左到右';
  @override
  String get comicDirectionRtl => '从右到左';
  @override
  String get comicSpreadsTitle => '双页展开';
  @override
  String get comicSpreadsNever => '从不';
  @override
  String get comicSpreadsWide => '在宽屏上';
  @override
  String get comicSpreadsAlways => '始终';
  @override
  String get comicCoverAloneTitle => '封面单独显示';
  @override
  String get comicCoverAloneHint => '如果双页对不上，则将配对错开一页。';
  @override
  String get comicRecognisedManga => '根据 ComicInfo 识别为 manga';
  @override
  String get comicRecognisedWebtoon => '识别为 webtoon';
  @override
  String get comicRecognisedStrips => '其页面为长条图';
  @override
  String get comicUseLibraryLook => '使用文库的外观';
  @override
  String get comicUseDeviceLook => '使用从外部打开的漫画的外观';
  @override
  String get comicLookSubtitle => '分页或连续、方向、主题';
  @override
  String comicPageLabel(int page) => '第 $page 页';
  @override
  String get comicCopyAreaLink => '复制此区域的链接';
  @override
  String get annotationPictureHint => '图片会存入笔记,保存在附件文件夹中,并附带返回此处的链接。';
  @override
  String get annotationPictureFailed => '无法为此批注生成图片。';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => '目录';
  @override
  String get shelfYourLibrary => '你的资料库';
  @override
  String get featureOffCatalogs => '关闭：只有资料库自己的书';
  @override
  String get shelfAddCatalog => '添加目录';
  @override
  String get shelfNoCatalogs => '还没有目录。添加一个即可浏览其中的书。';
  @override
  String get catalogEdit => '编辑';
  @override
  String get catalogEditTitle => '编辑目录';
  @override
  String get catalogRemove => '移除';
  @override
  String catalogRemoveTitle(String name) => '移除“$name”?';
  @override
  String get catalogRemoveBody => '该目录会在所有设备上从资料库中移除,其密码也会从本设备删除。已下载的书会保留。';
  @override
  String get catalogAddressLabel => '目录地址';
  @override
  String get catalogName => '名称';
  @override
  String get catalogPasswordNote =>
      '密码保留在本设备上,存放于系统的安全存储中。目录的名称、地址和用户会随资料库同步:其他设备只需输入密码。';
  @override
  String get catalogTry => '试连';
  @override
  String get catalogAdd => '添加';
  @override
  String get catalogPlainWarning => '地址是 http://:密码和书会以明文传输。在家庭网络或 VPN 中这没有问题。';
  @override
  String catalogFound(String title) => 'OPDS 目录“$title”。';
  @override
  String catalogFoundAccount(String title) => 'OPDS 目录“$title”。需要用户和密码。';
  @override
  String get catalogNeedsCredentials => '该目录需要用户和密码。';
  @override
  String get catalogCredentialsRefused => '目录不接受此用户和密码。';
  @override
  String get catalogNotOpds => '该地址有响应,但不是 OPDS 目录。';
  @override
  String get catalogNotFound => '该地址下没有内容。';
  @override
  String get catalogUnreachable => '无法连接到该目录。';
  @override
  String get catalogAddressEmpty => '请输入目录地址。';
  @override
  String get catalogAddressScheme => '地址必须以 http:// 或 https:// 开头。';
  @override
  String get catalogAddressCredentials => '不要把用户和密码写进地址:它们有各自的输入框。';
  @override
  String get catalogAddressInvalid => '这不是网址。';
  @override
  String catalogPasswordTitle(String name) => '“$name”的密码';
  @override
  String catalogPasswordPrompt(String user) =>
      '本设备还没有 $user 的密码。它将保存在这里,存放于系统的安全存储中。';
  @override
  String get catalogEnterPassword => '输入密码';
  @override
  String get catalogBack => '返回';
  @override
  String get catalogSearchHint => '在目录中搜索';
  @override
  String get catalogEmpty => '这里什么都没有。';
  @override
  String get catalogMoreFailed => '无法加载下一页。';
  @override
  String get catalogStateDrm => '受 DRM 保护:Niman 无法打开';
  @override
  String get catalogStateNoFormat => '没有 Niman 能打开的格式';
  @override
  String catalogDownloading(String percent) => '正在下载 $percent%';
  @override
  String get catalogDownloadingUnknown => '正在下载…';
  @override
  String get catalogFormats => '格式';
  @override
  String get catalogFormatNoOpen => '无法在 Niman 中打开';
  @override
  String catalogFromCatalog(String name) => '来自目录 $name';
  @override
  String get catalogDownloadIntoLibrary => '下载到资料库';
  @override
  String get tabShelf => '书籍';
  @override
  String get shelfInLibrary => '资料库中';
  @override
  String shelfFromCatalog(String name) => '来自 $name';
  @override
  String get shelfFromACatalog => '来自某个目录';
  @override
  String get shelfReading => '在读';
  @override
  String get shelfAll => '全部';
  @override
  String get shelfFound => '已找到';
  @override
  String get shelfUnread => '未读';
  @override
  String get shelfRead => '已读';
  @override
  String get shelfComics => '漫画';
  @override
  String get shelfKind => '格式';
  @override
  String get shelfState => '阅读状态';
  @override
  String get shelfRating => '评分';
  @override
  String get shelfRatingAny => '任意评分';
  @override
  String get shelfRated => '已评分';
  @override
  String get shelfUnrated => '未评分';
  @override
  String shelfStarsAtLeast(int stars) => '$stars 星及以上';
  @override
  String shelfStars(int stars) => '5 星中的 $stars 星';

  @override
  String shelfChapters(int count) => '共$count章';
  @override
  String get shelfWithReview => '有书评';
  @override
  String get shelfWithHighlights => '有高亮';
  @override
  String get shelfOrigin => '来源';
  @override
  String get shelfOriginAny => '任意来源';
  @override
  String get shelfInFolderOnly => '仅在文件夹中';
  @override
  String get shelfAuthor => '作者';
  @override
  String get shelfAuthorAny => '任意作者';
  @override
  String get shelfSeries => '系列';
  @override
  String get shelfSeriesAny => '任意系列';
  @override
  String get shelfFindName => '查找名称';
  @override
  String get shelfYourRating => '你的评分';
  @override
  String get shelfRatingHint => '再次点按所选的星即可清除评分';
  @override
  String get shelfReview => '书评';
  @override
  String get shelfReviewHint => '你觉得怎么样？';
  @override
  String get shelfReviewWhere => '保存在本书批注笔记的开头';
  @override
  String shelfReadOn(String date) => '读完于 $date';
  @override
  String get shelfMarkRead => '标记为已读';
  @override
  String get shelfMarkUnread => '标记为未读';
  @override
  String get shelfReadAgain => '从头重读';
  @override
  String get shelfBookDetails => '关于本书';
  @override
  String get shelfVerdictFailed => '无法写入本书的笔记';
  @override
  String get shelfSaveCopy => '保存副本…';
  @override
  String shelfBatchFailed(int failed, int total) => '$total 本书中有 $failed 本未成功';
  @override
  String get shelfTrashOff => '回收站已关闭：在此删除的书将无法找回';
  @override
  String get shelfOpenPlace => '打开该处';
  @override
  String get shelfSearch => '搜索书籍';
  @override
  String get shelfSearchHint => '书名或作者';
  @override
  String get shelfSort => '排序方式';
  @override
  String get shelfSortLastRead => '最近阅读';
  @override
  String get shelfSortUnread => '未读优先';
  @override
  String get shelfSortTitle => '书名';
  @override
  String get shelfSortAdded => '添加日期';
  @override
  String get shelfSortChapters => '章节';
  @override
  String get shelfFilters => '筛选';
  @override
  String get shelfClearFilters => '清除筛选';
  @override
  String get shelfNoBooks => '还没有书籍。资料库中的 EPUB、PDF 和漫画会显示在这里。';
  @override
  String get shelfNoMatch => '没有符合这些筛选条件的书籍。';
  @override
  String get shelfLoadFailed => '无法读取这些书籍。';
  @override
  String get catalogStorageFull => '设备上没有剩余空间了。';
  @override
  String get catalogStorageFailed => '无法写入资料库的文件夹。';
  @override
  String get catalogDownloadNotBook => '目录没有发来书。';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '“$title”未能下载。$reason';
  @override
  String get booksFolderDefault => '书籍';
  @override
  String get unknownAuthorFolder => '作者不详';
  @override
  String get catalogDownloadFolderTitle => '下载文件夹';
  @override
  String get catalogDownloadFolderHint => '书会放在这里,每位作者一个文件夹。';
  @override
  String get catalogReadOnline => '在线阅读';
  @override
  String get catalogPageNotPicture => '目录没有发来图片。';
  @override
  String get catalogPagesNotListed => '目录没有发来这本漫画的页面列表。';
  @override
  String get catalogPublicTitle => '公共目录';
  @override
  String get catalogPublicAdded => '已添加';
  @override
  String get catalogPublicGutenberg => '公共领域的免费图书,多种语言';
  @override
  String get catalogPublicTextos => '免费的西班牙语文学经典';
  @override
  String get catalogPublicWolneLektury => '免费的波兰语文学与学校读物';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => '格式';
  @override
  String get convertHow => '方式';
  @override
  String get convertWhere => '位置';
  @override
  String get convertHowBooks => '图书的转换方式';
  @override
  String get convertHowFile => '每个笔记一个文件';
  @override
  String get convertHowFileDetail => '子文件夹保持原样';
  @override
  String get convertHowBook => '一本书';
  @override
  String get convertHowBookDetail => '每个笔记为一章';
  @override
  String get convertHowZip => '全部打包为一个 zip';
  @override
  String get convertHowZipDetail => '只需发送一个文件';
  @override
  String get convertHowOnePdf => '一个 PDF';
  @override
  String get convertHowOnePdfDetail => '每篇笔记另起一页，目录在前';
  @override
  String get convertReasonPdfTooLarge => '笔记太大，无法放进一个 PDF。请制作 zip。';
  @override
  String get convertPerChapterBooks => '每本书一个文件夹';
  @override
  String get convertWhereOutsideFiles => '在您选择的位置新建文件夹';
  @override
  String get convertWhereOutsideMixed => '仅笔记的文件；图书和网页会成为文库中的笔记';
  @override
  String convertWhereLibraryAt(String folder) => '在 $folder · 点按可更改';
  @override
  String get convertWhereBeside => '原文件旁边';
  @override
  String get convertWhereBesideDetail => '每个结果放在其源文件旁';
  @override
  String convertLeftOut(String names) => '没有可转换的内容，已跳过：$names';
  @override
  String convertKindNotes(int n) => '笔记：$n';
  @override
  String convertKindBooks(int n) => '图书：$n';
  @override
  String convertKindPages(int n) => '网页：$n';
  @override
  String get convertOriginalsStay => '原文件保留在原处。';
  @override
  String get convertCounting => '正在统计笔记…';
  @override
  String get convertNoNotes => '这里没有可转换的笔记。';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => '无法读取此文件。';
  @override
  String get convertReasonPrint => '无法打印此页面。';
  @override
  String get convertReasonOther => '此文件出了点问题。';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => '停止';
  @override
  String get convertStopping => '正在停止…';
  @override
  String get convertPaused => '应用在后台时已暂停';
  @override
  String get convertPreparing => '正在准备…';
  @override
  String get convertBusy => '已有另一个转换正在运行。';
  @override
  String get convertReportDone => '转换完成';
  @override
  String get convertReportProblems => '部分文件未能转换';
  @override
  String get convertReportStopped => '转换已停止';
  @override
  String get convertReportNone => '没有任何内容被转换';
  @override
  String convertReportConverted(int n) => '已转换：$n';
  @override
  String convertReportIn(String place) => '位于 $place';
  @override
  String convertReportFailed(int n) => '未转换：$n';
  @override
  String convertReportNotReached(int n) => '未处理：$n';
  @override
  String get convertReportDiskFull => '磁盘已满，其余文件未转换。';
  @override
  String get convertReportNoEngine => 'PDF 打印程序已不存在，其余文件未转换。';
  @override
  String get convertClose => '关闭';
  @override
  String get convertNeedsLibrary => '请先打开文库，再转换文件。';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => '转换失败：$error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => '转换…';
  @override
  String get convertLibraryCommand => '转换库…';
  @override
  String get convertBookCommand => '转换一本书…';
  @override
  String get convertPageCommand => '转换网页…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => '附件';
  @override
  String get attachmentsManage => '管理附件';
  @override
  String get attachmentsManageSubtitle => '文库中的所有文件，附大小和使用它们的笔记';
  @override
  String attachmentsSummary(int count, String size) => '$count 个文件，$size';
  @override
  String get attachmentsNone => '还没有附件';
  @override
  String get attachmentsImages => '图片';
  @override
  String get attachmentsAudio => '音频';
  @override
  String get attachmentsDocuments => '文档';
  @override
  String get attachmentsOther => '其他';
  @override
  String get attachmentsUnused => '未使用';
  @override
  String get attachmentsDuplicates => '重复';
  @override
  String attachmentUsedIn(int notes) => '在 $notes 篇笔记中使用';
  @override
  String attachmentNotes(int notes) => '$notes 篇笔记';
  @override
  String get attachmentNotUsed => '未使用';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      '$count 个未使用的文件，$size';
  @override
  String get attachmentsUnusedNone => '所有文件都在使用';
  @override
  String get attachmentsUnusedWait => '仍在读取文库，完成后会列出未使用的文件。';
  @override
  String get attachmentsUnusedBooks => '书籍、PDF 和漫画不会列在这里。';
  @override
  String get attachmentNoUse => '未发现使用';
  @override
  String get attachmentsCheckFirst => '请先检查';
  @override
  String get attachmentsCheckFirstHint => '没有链接指向这里，但有笔记的正文中出现了该名称。';
  @override
  String attachmentNamedIn(String note) => '在 $note 中提到';
  @override
  String get attachmentNamedInTrash => '在回收站的笔记中提到';
  @override
  String attachmentsTrashed(int count) => '已移入回收站：$count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      '永久删除 $count 个文件（$size）？';
  @override
  String get attachmentsDeleteBody =>
      '此文库的回收站已关闭，因此无法恢复这些文件。笔记的旧版本不会被检查，其中可能仍提到它们。';
  @override
  String attachmentsKept(int count) => '因仍在使用而保留：$count';
  @override
  String get attachmentsNotSaved => '有一篇打开的笔记无法保存，因此未移动任何文件。';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      '$groups 组，可节省 $size';
  @override
  String get attachmentsDuplicatesHint => '读取并比较大小相同的文件。';
  @override
  String get attachmentsDuplicatesFind => '查找重复文件';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      '正在读取文件：$done / $total';
  @override
  String get attachmentsDuplicatesNone => '没有重复的文件';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count 个相同的文件，每个 $size';
  @override
  String get attachmentKeepOne => '保留一个';
  @override
  String get attachmentsKeepOneHint => '使用其他副本的笔记会改为指向你保留的文件，其他副本会移入回收站。';
  @override
  String get attachmentsStayTitle => '部分副本未移动';
  @override
  String get attachmentUsedElsewhere => '在笔记之外使用';
  @override
  String get attachmentNameUnsure => '无法搜索此名称';
  @override
  String get attachmentsUnusedUnread => '部分文件无法读取，因此无法判断哪些未使用。未移动任何文件。';
  @override
  String attachmentFrees(String size) => '可释放 $size';
  @override
  String get attachmentStayLink => '指向该文件的链接无法更改';
  @override
  String get attachmentStayNamed => '仍有文本包含此名称';
  @override
  String get attachmentStayChanged => '已不是同一个文件';
  @override
  String get attachmentStayFile => '无法移动该文件';
  @override
  String attachmentsUndoLeft(int count) => '无法恢复：$count';
  @override
  String attachmentsUnread(int count) => '无法读取：$count';

  @override
  String get renameRulesTitle => '按规则重命名';

  @override
  String get renameRulesHint => '规则自上而下依次应用。';

  @override
  String get renameRulesRecipe => '配方';

  @override
  String get renameRulesRecipeDateFirst => '日期在前';

  @override
  String get renameRulesRecipeNumbered => '按顺序编号';

  @override
  String get renameRulesRecipeAuthorFirst => '作者在前';

  @override
  String get renameRulesRecipeNone => '无规则';

  @override
  String get renameRulesRecipeSave => '存为配方';

  @override
  String get renameRulesRecipeDelete => '删除配方';

  @override
  String get renameRulesRuleClean => '清理';

  @override
  String get renameRulesRuleDate => '日期';

  @override
  String get renameRulesRuleCase => '大小写';

  @override
  String get renameRulesRuleNumber => '编号';

  @override
  String get renameRulesCleanUnderscores => '下划线改为空格';

  @override
  String get renameRulesCleanSpaces => '多余的空格';

  @override
  String get renameRulesCleanCopies => '副本的“(1)”';

  @override
  String get renameRulesCleanAccents => '重音符号';

  @override
  String get renameRulesDateFormat => '写作';

  @override
  String get renameRulesDateNone => '去掉';

  @override
  String get renameRulesPlace => '位置';

  @override
  String get renameRulesPlaceStart => '开头';

  @override
  String get renameRulesPlaceEnd => '末尾';

  @override
  String get renameRulesPlaceStay => '原处';

  @override
  String get renameRulesCaseSentence => '首字母大写';

  @override
  String get renameRulesCaseTitle => '每个单词首字母大写';

  @override
  String get renameRulesCaseLower => '全部小写';

  @override
  String get renameRulesCaseUpper => '全部大写';

  @override
  String get renameRulesFindBroken => '表达式不完整：规则暂不生效。';

  @override
  String get renameRulesTooSlow => '表达式耗时过长：请修改。';

  @override
  String get renameRulesNumberFrom => '起始编号';

  @override
  String get renameRulesNumberDigits => '位数';

  @override
  String get renameRulesTwins => '如果两个文件会重名';

  @override
  String get renameRulesTwinsNumber => '加上 2、3…';

  @override
  String get renameRulesTwinsLeave => '保留原名';

  @override
  String get renameRulesTwinNumbered => '名称已占用：已编号';

  @override
  String get renameRulesTwinLeft => '名称已占用：保持不变';

  @override
  String renameRulesLinksFollow(int count) => '将随之更新的链接：$count';

  @override
  String get renameRulesNothing => '没有名称会改变';

  @override
  String renameRulesDone(int count) => '已重命名：$count';

  @override
  String get renameRulesUndoAll => '全部撤销';

  @override
  String get renameRulesUndone => '名称已恢复原样。';

  @override
  String get renameRulesRules => '规则';

  @override
  String get renameRulesExample => '从示例';

  @override
  String get renameRulesExampleHint => '写出一个你想要的名称：Niman 会找出得到它的规则。';

  @override
  String get renameRulesExampleAnother => '再来一个示例';

  @override
  String get renameRulesExampleFound => '找到的规则';

  @override
  String get renameRulesExampleNone => '没有规则能得到这个名称：它只用于此文件。';

  @override
  String get renameRulesExampleEdit => '编辑规则';

  @override
  String get renameRulesEmpty => '没有规则：请选择配方，或添加一条。';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman 服务器';
  @override
  String get srvPreview =>
      'Niman 服务器是新功能：可以使用，但仍在试验中。您的文件一如既往地保存在每台设备上；请保留一份备份。';
  @override
  String get srvAddress => '地址或链接';
  @override
  String get srvAddressAbout => '您自己服务器的地址，或别人给您的链接：邀请，或在您另一台设备上创建的链接。';
  @override
  String get srvContinue => '继续';
  @override
  String get srvSetupAbout => '这是一台新服务器。它启动时显示了一个设置码：输入它的人就是服务器的所有者。';
  @override
  String get srvSetupCode => '设置码';
  @override
  String get srvYourName => '您的名字（别人看到的）';
  @override
  String get srvRecoverAbout =>
      '这台服务器已在使用。要用此设备进入，请在您的另一台设备上创建链接（同步、“您的设备”、“添加设备”），或在此输入恢复码。';
  @override
  String srvInvited(String from, String title) => '$from 与您共享“$title”';
  @override
  String get srvJoinMerges => '此文库中的内容与服务器上的内容将合为一体。不会删除任何内容：文件不同时由您选择。';
  @override
  String get srvChooseLibrary => '哪个文库';
  @override
  String get srvNewLibrary => '此文库（在服务器上新建）';
  @override
  String srvCopiedLibrary(String path) => '文库原样的副本：$path';
  @override
  String get srvRecoveryTitle => '恢复码';
  @override
  String get srvRecoveryBody =>
      '您的笔记已加密，服务器无法打开。如果您丢失所有设备，这个码是唯一的找回途径。请写在纸上；持有它的人可以读取一切。';
  @override
  String get srvRecoveryKept => '我已写下';
  @override
  String get srvRecoveryAbout => '丢失所有设备时唯一的找回途径';
  @override
  String get srvRecoveryMissing => '尚未写下：没有它，丢失设备就等于丢失服务器上的内容';
  @override
  String get srvLinkQr => '链接的二维码';
  @override
  String get srvRoleOwner => '所有者';
  @override
  String get srvRoleOwnerAbout => '可读、可写，并决定还有谁参与';
  @override
  String get srvRoleEditor => '可写';
  @override
  String get srvRoleEditorAbout => '可读取和更改所有内容';
  @override
  String get srvRoleReader => '可读';
  @override
  String get srvRoleReaderAbout => '可读取，不能更改任何内容';
  @override
  String get srvPeople => '成员';
  @override
  String srvYou(String name) => '$name（您）';
  @override
  String get srvThroughLibrary => '来自文库';
  @override
  String get srvInvite => '邀请他人';
  @override
  String get srvInviteAbout => '供一人使用的链接，三天内有效';
  @override
  String get srvInviteRole => '允许此人做什么？';
  @override
  String srvInviteTitle(String title) => '“$title”的邀请';
  @override
  String get srvInviteBody =>
      '将此链接发送给一个人：三天内可使用一次。对方将其粘贴到 Niman 的 同步、Niman 服务器 中。';
  @override
  String get srvChangeRole => '更改此人的权限';
  @override
  String srvRemovePersonTitle(String name) => '移除 $name？';
  @override
  String get srvRemovePersonBody => '此人从现在起不再收到新内容。其设备上已有的内容会保留。';
  @override
  String get srvLeave => '退出此文库';
  @override
  String get srvLeaveAbout => '它将停止与此设备同步。您在这里的文件会保留。';
  @override
  String get srvDevices => '您的设备';
  @override
  String get srvDevicesAbout => '添加设备，或移除丢失的设备';
  @override
  String get srvThisDevice => '此设备';
  @override
  String get srvUnnamedDevice => '未命名的设备';
  @override
  String srvSeen(String when) => '上次在线：$when';
  @override
  String get srvAddDevice => '添加设备';
  @override
  String get srvAddDeviceAbout => '供您另一台设备使用的链接，半小时内有效';
  @override
  String get srvAddDeviceBody =>
      '在另一台设备上打开 Niman 的 同步、Niman 服务器，粘贴此链接或用相机扫描。它可访问您在服务器上的所有内容：不要发送给任何人。';
  @override
  String get srvRemoveDevice => '移除此设备';
  @override
  String get srvRemoveDeviceBody => '它将无法再同步，您的密钥也会更换。您会得到新的恢复码：旧的不再有效。';
  @override
  String get srvConnected => '已连接';
  @override
  String get srvNotConnected => '未连接';
  @override
  String get srvSharedFolder => '共享文件夹';
  @override
  String get srvSharedNote => '共享笔记';
  @override
  String get srvShareAction => '共享…';
  @override
  String get srvShare => '共享';
  @override
  String srvShareTitle(String name) => '共享“$name”？';
  @override
  String get srvShareFolderBody => '它连同其中的所有内容留在您文库中的原位置。然后您可以邀请他人，并分别设为可读或可写。';
  @override
  String get srvShareNoteBody =>
      '它留在您文库中的原位置，其中显示的图片也会一并共享。然后您可以邀请他人，并分别设为可读或可写。';
  @override
  String get srvUnshare => '停止共享';
  @override
  String get srvUnshareAbout => '其他所有人都将失去访问权限；他们设备上已有的内容会保留。您的文库没有任何变化。';
  @override
  String get srvPage => '服务器页面';
  @override
  String get srvPageAbout => '在浏览器中查看服务器的状态、统计和设置';
  @override
  String get srvLiveTitle => '实时共同书写';
  @override
  String get srvLiveAbout => '笔记在两处同时打开时，双方都能看到对方的文字和光标';
  @override
  String srvLiveWith(String names) => '当前在这里：$names';
  @override
  String get srvReadOnly => '您可以阅读此笔记，但不能更改';
  @override
  String get srvPlainTitle => '服务器上的可读副本';
  @override
  String get srvPlainAbout => '服务器还会将文件写入一个文件夹，以便打开和备份。管理服务器的人可以读取它们。';
  @override
  String get srvPlainOff => '该文件夹将从服务器删除，文库会获得新的密钥。';
  @override
  String get srvVersions => '服务器上';
  @override
  String get srvVersionsAbout => '来自所有设备的版本';
  @override
  String get srvDeleted => '服务器上已删除';
  @override
  String get srvDeletedAbout => '从任一设备删除、可以取回的文件';
  @override
  String srvRestored(String path) => '已恢复：$path';
  @override
  String get srvEraseBody => '该文件及其所有版本将从服务器删除，任何人都无法取回。';
  @override
  String get srvNothing => '这里什么都没有';
  @override
  String get srvErrorOffline => '服务器没有响应。';
  @override
  String get srvErrorNoAccount => '服务器不认识此设备，或已不再认识。';
  @override
  String get srvErrorLinkGone => '此链接已被使用，或已过期。请索取新的链接。';
  @override
  String get srvErrorWrongCode => '此码无效，或已失效。';
  @override
  String get srvErrorWrongRecovery => '这不是此服务器的恢复码。';
  @override
  String get srvErrorAlreadySetUp => '此服务器已有所有者。';
  @override
  String get srvErrorAlreadyIn => '您已经加入。';
  @override
  String get srvErrorLastOwner => '必须至少有一位所有者。请先将其他人设为所有者。';
  @override
  String get srvErrorCreating => '在此服务器上只有所有者可以添加文库。请索取邀请。';
  @override
  String get srvErrorFull => '文库在服务器上已没有空间。';
  @override
  String get srvErrorSharedAlready => '其中有内容已被共享。请先停止共享该内容。';
  @override
  String get srvErrorRights => '您不能在此执行此操作。';
  @override
  String get srvErrorVersion => '应用与服务器的版本相差太大。请更新较旧的一方。';
  @override
  String get srvErrorNotAServer => '此地址没有 Niman 服务器。';
  @override
  String srvErrorOther(String why) => '未能成功：$why';
  @override
  String get sealTitle => '此设备上的加密';
  @override
  String get sealAbout => '此文库的文件在此设备上已加密，只有 Niman 能用密码打开。';
  @override
  String get sealAboutOthers => '其他程序在这里无法再打开它们，但文件和文件夹的名称仍可读取。您的其他设备和服务器不受影响。';
  @override
  String get sealAboutForget => '没有密码，任何人都无法再打开这些文件。请写下来。';
  @override
  String get sealAboutLess => '小组件不显示此文库的任何内容，提醒也不会说明其内容。';
  @override
  String get sealAgain => '再次输入密码';
  @override
  String get sealDiffer => '两次输入的密码不一致。';
  @override
  String get sealShort => '请至少使用 8 个字符。';
  @override
  String get sealWrong => '密码不正确。';
  @override
  String get sealKeep => '在此设备上直接打开，无需询问';
  @override
  String get sealKeepAbout => '密钥由系统保管。能使用此设备的人都可以打开文库。';
  @override
  String get sealStart => '加密文库';
  @override
  String get sealWorking => '正在加密文件';
  @override
  String get sealOpening => '正在移除加密';
  @override
  String get sealWait => '请保持 Niman 打开。即使中断也不会丢失任何内容：下次打开文库时会继续。';
  @override
  String sealProgress(String done, String all) => '$done / $all 个文件';
  @override
  String get sealDone => '文库已加密。';
  @override
  String get sealUndone => '文库已不再加密。';
  @override
  String sealLeft(String files) => '以下文件无法更改，保持原样：$files';
  @override
  String sealAsk(String name) => '“$name”已加密';
  @override
  String get sealOthers => '其他文库';
  @override
  String get sealLock => '立即锁定';
  @override
  String get sealLockAbout => '关闭文库，下次打开时询问密码';
  @override
  String get sealChange => '更改密码';
  @override
  String get sealNew => '新密码';
  @override
  String get sealChanged => '密码已更改。';
  @override
  String get sealStop => '移除加密';
  @override
  String get sealStopAbout => '能使用此设备的人又可以读取这些文件。';
  @override
  String get sealReminder => '提醒';
  @override
  String get sealReminderAbout => '打开 Niman 查看。';
  @override
  String get sealCopied => '这是可读副本：在其中所做的更改不会回到文库。';
  @override
  String srvOutside(String files) => '其中的笔记显示了不在此文件夹内的文件：$files。与你共享的人将看不到它们。';
  @override
  String get srvBringIn => '移入其中并共享';
  @override
  String get srvShareWithout => '不带它们共享';
  @override
  String srvMoveIn(String folder) => '“$folder”是共享的：其中的所有人都会看到你移入的内容。';
  @override
  String srvMoveOut(String folder) => '“$folder”是共享的：你移出的内容会从共享对象那里消失。';
  // End of the sync server.
}
