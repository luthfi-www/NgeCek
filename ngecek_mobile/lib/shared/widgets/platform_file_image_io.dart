import 'dart:io';

import 'package:material_ui/material_ui.dart';

Widget buildPlatformFileImage(
  String path, {
  required Widget fallback,
}) {
  return Image.file(
    File(path),
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: (_, _, _) => fallback,
  );
}
