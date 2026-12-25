/// The first-run welcome deck (#266): what Niman can do, one theme at a
/// time, and the Markdown question that decides how the first library
/// opens.
///
/// The deck is read-only from Settings → Help and info (`readOnly: true`): the
/// question is not asked twice and never rewrites an existing library.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/welcome.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/welcome/welcome_pages.dart';

/// The welcome deck.
final class WelcomeScreen extends StatefulWidget {
  /// Creates the interactive deck.
  const new({
    this.onAnswer,
    this.onFinish,
    this.readOnly = false,
    this.onClose,
    this.initialAnswer,
    this.initialTourOffer = false,
    super.key,
  });

  /// Whether this is the read-only deck (no question, no tour offer, a
  /// Close button).
  final bool readOnly;

  /// Called when an answer is tapped, at once: a deck left halfway keeps
  /// what it was told.
  final ValueChanged<MarkdownExperience>? onAnswer;

  /// Called when the deck is left: what was answered (null when skipped),
  /// and whether the tour was asked for.
  final void Function({
    required MarkdownExperience? experience,
    required bool tourOffer,
  })?
  onFinish;

  /// Called by the read-only deck's Close button (null shows none).
  final VoidCallback? onClose;

  /// The answer already stored, when the deck is opened again read-only.
  final MarkdownExperience? initialAnswer;

  /// Whether the tour was already asked for.
  final bool initialTourOffer;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

final class _WelcomeScreenState extends State<WelcomeScreen> {
  /// The pages, rebuilt from the copy: a widget pumped again with other
  /// words gets them.
  List<WelcomePage> get _pages => welcomePages();

  int _page = 0;
  MarkdownExperience? _answer;
  late bool _tourOffer = widget.initialTourOffer;

  @override
  void initState() {
    super.initState();
    _answer = widget.initialAnswer;
  }

  /// The question is a page of its own, after the others.
  int get _questionPage => _pages.length;
  int get _lastPage => widget.readOnly ? _pages.length - 1 : _questionPage;
  bool get _onQuestion => !widget.readOnly && _page == _questionPage;

  void _next() {
    if (_page < _lastPage) setState(() => _page++);
  }

  void _back() {
    if (_page > 0) setState(() => _page--);
  }

  void _choose(MarkdownExperience answer) {
    setState(() => _answer = answer);
    widget.onAnswer?.call(answer);
  }

  void _finish() =>
      widget.onFinish?.call(experience: _answer, tourOffer: _tourOffer);

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.pageDown:
        _next();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.pageUp:
        _back();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        // Esc leaves: the deck finishes as a skip; the read-only deck
        // closes where it has somewhere to go back to.
        if (!widget.readOnly) {
          _finish();
          return KeyEventResult.handled;
        }
        final onClose = widget.onClose;
        if (onClose == null) return KeyEventResult.ignored;
        onClose();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Android's back goes a page back, and leaves the app from the first
    // page (with the deck unfinished, so it returns next launch).
    return PopScope(
      canPop: _page == 0 || widget.readOnly,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: Scaffold(
          body: LayoutBuilder(
            builder: (context, constraints) {
              // A window wider than it is tall sets the drawing beside the
              // words; a phone or a narrow window puts it above them.
              final beside =
                  constraints.maxWidth >= 640 &&
                  constraints.maxWidth > constraints.maxHeight;
              return beside
                  ? _beside(theme)
                  : _stacked(theme, constraints.maxHeight);
            },
          ),
        ),
      ),
    );
  }

  /// The words on the left, the drawing on the right at full height.
  Widget _beside(ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 47,
          child: SafeArea(
            right: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 16, 32, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: _words(theme, theme.textTheme.headlineLarge),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _footer(theme),
                ],
              ),
            ),
          ),
        ),
        Expanded(flex: 53, child: _panel(theme)),
      ],
    );
  }

  /// The drawing over the words. The question has no drawing here: its
  /// three answers need the room.
  Widget _stacked(ThemeData theme, double height) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_onQuestion) SizedBox(height: height * 0.5, child: _panel(theme)),
        Expanded(
          child: SafeArea(
            top: _onQuestion,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: _words(theme, theme.textTheme.headlineMedium),
                    ),
                  ),
                  _footer(theme),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _words(ThemeData theme, TextStyle? title) {
    final heading = title?.copyWith(fontWeight: FontWeight.w700);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      child: _onQuestion
          ? _question(theme, heading)
          : _prose(theme, heading, _pages[_page]),
    );
  }

  /// The drawing on the logo's ground, whatever theme the app wears, with
  /// the way out (Skip, or Close read-only) over it.
  Widget _panel(ThemeData theme) {
    final dark = theme.brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        // In the dark the ground steps down, or it would be the page's own.
        color: dark ? const Color(0xFF1B1D21) : const Color(0xFF23262B),
        child: SafeArea(
          left: false,
          bottom: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: _onQuestion ? 260 : 640,
                    maxHeight: _onQuestion ? 260 : 640,
                  ),
                  child: Image.asset(
                    _onQuestion
                        ? 'assets/branding/app_icon.png'
                        : _pages[_page].drawing,
                    key: const Key('welcome-drawing'),
                    excludeFromSemantics: true,
                    gaplessPlayback: true,
                  ),
                ),
              ),
              if (!_onQuestion)
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: TextButton(
                      key: Key(
                        widget.readOnly ? 'welcome-close' : 'welcome-skip',
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFF2EDE5),
                      ),
                      onPressed: widget.readOnly ? widget.onClose : _finish,
                      child: Text(
                        widget.readOnly
                            ? AppStrings.welcomeClose
                            : AppStrings.welcomeSkip,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// One prose page: its heading, its body and what it names.
  Widget _prose(ThemeData theme, TextStyle? heading, WelcomePage page) {
    return Column(
      key: ValueKey<int>(_page),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(page.title, key: const Key('welcome-title'), style: heading),
        const SizedBox(height: 16),
        Text(
          page.body,
          key: const Key('welcome-body'),
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 20,
          runSpacing: 10,
          children: [
            for (final point in page.points)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(point.icon, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(point.label, style: theme.textTheme.labelLarge),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  /// The last page: the Markdown question, the tour offer, and Start.
  Widget _question(ThemeData theme, TextStyle? heading) {
    return Column(
      key: const ValueKey<int>(-1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.welcomeQuestionTitle,
          key: const Key('welcome-question'),
          style: heading,
        ),
        const SizedBox(height: 16),
        RadioGroup<MarkdownExperience>(
          groupValue: _answer,
          onChanged: (value) => value == null ? null : _choose(value),
          child: Column(
            children: [
              _answerTile(
                MarkdownExperience.none,
                AppStrings.welcomeAnswerNone,
                AppStrings.welcomeAnswerNoneHint,
              ),
              _answerTile(
                MarkdownExperience.some,
                AppStrings.welcomeAnswerSome,
                AppStrings.welcomeAnswerSomeHint,
              ),
              _answerTile(
                MarkdownExperience.fluent,
                AppStrings.welcomeAnswerFluent,
                AppStrings.welcomeAnswerFluentHint,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.welcomeQuestionNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        CheckboxListTile(
          key: const Key('welcome-tour-offer'),
          value: _tourOffer,
          onChanged: (value) => setState(() => _tourOffer = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(AppStrings.welcomeTourOffer),
          subtitle: Text(AppStrings.welcomeTourOfferNote),
        ),
      ],
    );
  }

  Widget _answerTile(MarkdownExperience answer, String label, String hint) {
    return RadioListTile<MarkdownExperience>(
      key: Key('welcome-answer-${answer.id}'),
      value: answer,
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(hint),
    );
  }

  /// The dots, Back, and Next (or Start; Close on the read-only deck's
  /// last page — a Next there would be a control that does nothing).
  Widget _footer(ThemeData theme) {
    final last = _onQuestion || (widget.readOnly && _page == _lastPage);
    final dots = Semantics(
      label: AppStrings.welcomePageOf(_page + 1, _lastPage + 1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i <= _lastPage; i++)
            Container(
              width: i == _page ? 22 : 8,
              height: 8,
              margin: const EdgeInsetsDirectional.only(end: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: i == _page
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
              ),
            ),
        ],
      ),
    );
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_page > 0)
          TextButton(
            key: const Key('welcome-back'),
            onPressed: _back,
            child: Text(AppStrings.welcomeBack),
          ),
        const SizedBox(width: 8),
        Flexible(
          child: FilledButton(
            key: Key(
              last
                  ? (widget.readOnly
                        ? 'welcome-close-primary'
                        : 'welcome-start')
                  : 'welcome-next',
            ),
            onPressed: last
                ? (widget.readOnly ? widget.onClose : _finish)
                : _next,
            child: Text(
              last
                  ? (widget.readOnly
                        ? AppStrings.welcomeClose
                        : AppStrings.welcomeStart)
                  : AppStrings.welcomeNext,
            ),
          ),
        ),
      ],
    );
    // A long language or a large text puts the buttons on a line of their
    // own rather than past the edge.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 8,
      children: [dots, buttons],
    );
  }
}
