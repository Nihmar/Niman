/// Chooses a note of the library to add to a whiteboard (#1610).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Opens the note picker over [findNotes], answering a library-relative path
/// or null when closed; null [findNotes] offers no picker.
Future<String?> showWhiteboardNotePicker(
  BuildContext context, {
  required Future<List<String>> Function(String query)? findNotes,
  Set<String> present = const {},
}) {
  if (findNotes == null) return Future.value();
  return showDialog<String>(
    context: context,
    builder: (context) => _NotePicker(findNotes: findNotes, present: present),
  );
}

final class _NotePicker extends StatefulWidget {
  const new({required this.findNotes, required this.present});

  final Future<List<String>> Function(String query) findNotes;
  final Set<String> present;

  @override
  State<_NotePicker> createState() => _NotePickerState();
}

final class _NotePickerState extends State<_NotePicker> {
  final TextEditingController _controller = TextEditingController();
  List<String> _paths = const [];
  Timer? _debounce;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_search(''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), () => _search(text));
  }

  Future<void> _search(String query) async {
    final run = ++_run;
    try {
      final found = await widget.findNotes(query);
      if (!mounted || run != _run) return;
      setState(() => _paths = found);
    } on Object {
      if (!mounted || run != _run) return;
      setState(() => _paths = const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      key: const Key('whiteboard-note-picker'),
      title: Text(AppStrings.newNoteTitle),
      content: SizedBox(
        width: 360,
        height: 360,
        child: Column(
          children: [
            TextField(
              key: const Key('whiteboard-note-search'),
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: AppStrings.shelfFindName,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: _onChanged,
              onSubmitted: _search,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _paths.length,
                itemBuilder: (context, index) {
                  final path = _paths[index];
                  final name = p.posix.basenameWithoutExtension(path);
                  return ListTile(
                    key: Key('whiteboard-note-$path'),
                    dense: true,
                    title: Text(name),
                    subtitle: Text(
                      path,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    trailing: widget.present.contains(path)
                        ? const Icon(Icons.check_circle_outline, size: 18)
                        : null,
                    onTap: () => Navigator.pop(context, path),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
      ],
    );
  }
}
