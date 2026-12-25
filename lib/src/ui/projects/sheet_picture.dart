import 'package:flutter/material.dart';
import 'package:niman/src/preview/decode_bound.dart';
import 'package:niman/src/preview/picture_file.dart';

/// The picture a sheet's field names (#1591), or the value as written while
/// there is no such file.
final class SheetPicture extends StatefulWidget {
  /// Shows the picture [value] names, found by [find], at most [height] tall.
  const new({
    required this.value,
    required this.find,
    required this.height,
    super.key,
  });

  /// The value of the field.
  final String value;

  /// The file a value names, or null.
  final Future<String?> Function(String value) find;

  /// How tall it may be.
  final double height;

  @override
  State<SheetPicture> createState() => _SheetPictureState();
}

final class _SheetPictureState extends State<SheetPicture> {
  late Future<String?> _file = widget.find(widget.value);

  @override
  void didUpdateWidget(SheetPicture old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _file = widget.find(widget.value);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _file,
    builder: (context, found) {
      final file = found.data;
      if (file == null) {
        // The room of the picture is not kept: there may be none to come.
        return Text(
          widget.value,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.outline),
        );
      }
      final ratio = MediaQuery.devicePixelRatioOf(context);
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: widget.height),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image(
            image: pictureWithin(
              pictureFile(file),
              width: decodeBound(MediaQuery.sizeOf(context).width, ratio),
              height: decodeBound(widget.height, ratio),
            ),
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Text(widget.value),
          ),
        ),
      );
    },
  );
}
