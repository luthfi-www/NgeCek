import 'package:material_ui/material_ui.dart';

Widget buildPlatformFileImage(
  String path, {
  required Widget fallback,
}) {
  return Image.network(
    path,
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: (_, _, _) => fallback,
  );
}
