import 'package:material_ui/material_ui.dart';

import '../../core/constants/api_constants.dart';
import '../../core/constants/app_colors.dart';
import 'platform_file_image_io.dart'
    if (dart.library.js_interop) 'platform_file_image_web.dart';

/// Menampilkan foto laporan baik di Android/Desktop maupun Web (Chrome)
/// tanpa bergantung langsung pada `dart:io` di layer presentasi.
class ReportPhotoImage extends StatelessWidget {
  const ReportPhotoImage({
    super.key,
    required this.path,
    this.iconSize = 28,
  });

  final String path;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Icon(
        Icons.image_outlined,
        color: AppColors.primary,
        size: iconSize,
      ),
    );

    if (path.startsWith('mock://')) {
      return fallback;
    }

    if (path.startsWith('blob:') ||
        path.startsWith('http://') ||
        path.startsWith('https://')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    // Jika path relatif dari backend (mis. "laporan/abc.jpg"), ubah ke URL storage;
    // jika path file lokal perangkat (mis. "/data/..." atau "C:\..."), baca sebagai file.
    final looksLikeLocalFile =
        path.startsWith('/') || RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(path);
    if (!looksLikeLocalFile) {
      return Image.network(
        ApiConstants.resolveStorageUrl(path),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    return buildPlatformFileImage(path, fallback: fallback);
  }
}
