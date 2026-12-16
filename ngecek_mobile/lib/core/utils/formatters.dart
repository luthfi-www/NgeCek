import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Format tanggal & jam gaya Indonesia, mengikuti desain ("Sel, 24 Nov", "10.00").
abstract final class Fmt {
  static const _locale = 'id_ID';

  /// "Sel, 24 Nov"
  static String dayShort(DateTime d) =>
      DateFormat('EEE, d MMM', _locale).format(d);

  /// "Selasa, 24 November 2026"
  static String dayLong(DateTime d) =>
      DateFormat('EEEE, d MMMM y', _locale).format(d);

  /// "24 Nov"
  static String dateShort(DateTime d) => DateFormat('d MMM', _locale).format(d);

  /// "24 Nov 2026"
  static String date(DateTime d) => DateFormat('d MMM y', _locale).format(d);

  /// "24 Nov, 08.05"
  static String dateTime(DateTime d) =>
      '${dateShort(d)}, ${time(TimeOfDay.fromDateTime(d))}';

  /// "10.00"
  static String time(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

  /// "10.00 – 12.00"
  static String timeRange(TimeOfDay start, TimeOfDay end) =>
      '${time(start)} – ${time(end)}';

  /// "2 jam lalu", "Baru saja", "3 hari lalu", lalu tanggal.
  static String relative(DateTime d, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(d);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays == 1) return 'Kemarin';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return dateShort(d);
  }

  /// Nama hari dari angka ISO (1 = Senin ... 7 = Minggu).
  static String hari(int isoDay) => const [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ][(isoDay - 1).clamp(0, 6)];

  /// Format tanggal untuk API: "2026-11-24".
  static String apiDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  /// Format jam untuk API: "10:00".
  static String apiTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// Helper TimeOfDay.
extension TimeOfDayX on TimeOfDay {
  int get minutes => hour * 60 + minute;

  bool isBefore(TimeOfDay other) => minutes < other.minutes;
  bool isAfter(TimeOfDay other) => minutes > other.minutes;

  /// Parse "10:00" / "10:00:00" / "10.00".
  static TimeOfDay parse(String value) {
    final parts = value.split(RegExp('[:.]'));
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 0,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
  }
}

/// Hanya bagian tanggal (tanpa jam).
extension DateOnlyX on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}
