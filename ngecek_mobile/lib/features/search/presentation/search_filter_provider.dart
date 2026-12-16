import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/data_source.dart';
import '../../../shared/data/mock_store.dart';
import '../../../shared/data/models.dart';
import '../../room/data/room_repository.dart';

/// Filter pencarian ketersediaan ruangan yang dipakai bersama
/// oleh Beranda, Cari Ruangan, Hasil Pencarian, dan Detail Ruangan.
class SearchFilter {
  const SearchFilter({
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    this.gedung,
    this.kapasitasMin,
  });

  final DateTime tanggal;
  final TimeOfDay jamMulai;
  final TimeOfDay jamSelesai;
  final Gedung? gedung;
  final int? kapasitasMin;

  SearchFilter copyWith({
    DateTime? tanggal,
    TimeOfDay? jamMulai,
    TimeOfDay? jamSelesai,
    Gedung? gedung,
    bool clearGedung = false,
    int? kapasitasMin,
    bool clearKapasitas = false,
  }) {
    return SearchFilter(
      tanggal: tanggal ?? this.tanggal,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      gedung: clearGedung ? null : (gedung ?? this.gedung),
      kapasitasMin: clearKapasitas ? null : (kapasitasMin ?? this.kapasitasMin),
    );
  }
}

class SearchFilterNotifier extends Notifier<SearchFilter> {
  @override
  SearchFilter build() {
    final useMock = ref.watch(useMockDataProvider);
    final defaultDate = useMock ? MockStore.referenceDate : DateTime.now();
    return SearchFilter(
      tanggal: DateTime(defaultDate.year, defaultDate.month, defaultDate.day),
      jamMulai: const TimeOfDay(hour: 10, minute: 0),
      jamSelesai: const TimeOfDay(hour: 12, minute: 0),
    );
  }

  void update(SearchFilter next) => state = next;
}

final searchFilterProvider =
    NotifierProvider<SearchFilterNotifier, SearchFilter>(
      SearchFilterNotifier.new,
    );

final searchResultsProvider = FutureProvider<List<RuanganKetersediaan>>((ref) {
  final filter = ref.watch(searchFilterProvider);
  return ref.watch(roomRepositoryProvider).searchRooms(
    tanggal: filter.tanggal,
    jamMulai: filter.jamMulai,
    jamSelesai: filter.jamSelesai,
    gedungId: filter.gedung?.id,
    kapasitasMin: filter.kapasitasMin,
  );
});
