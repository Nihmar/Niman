import 'package:flutter/material.dart';

/// The row that puts a page's settings back as shipped, first on the page.
///
/// A row, not a button of the bar: its words took the page's title down to a
/// letter on a phone.
final class SettingsRestoreRow extends StatelessWidget {
  /// The row reading [title].
  const new({required this.title, required this.onTap, super.key});

  /// What it does, in words.
  final String title;

  /// Puts the shipped settings back.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: const Icon(Icons.restart_alt),
    onTap: onTap,
  );
}
