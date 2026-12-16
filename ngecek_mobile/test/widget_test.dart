import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ngecek_mobile/app.dart';
import 'package:ngecek_mobile/core/config/data_source.dart';
import 'package:ngecek_mobile/core/storage/token_storage.dart';
import 'package:ngecek_mobile/features/admin_report/data/admin_report_repository.dart';
import 'package:ngecek_mobile/features/auth/presentation/auth_controller.dart';
import 'package:ngecek_mobile/features/report/data/report_repository.dart';
import 'package:ngecek_mobile/shared/data/mock_store.dart';
import 'package:ngecek_mobile/shared/data/models.dart';
import 'package:ngecek_mobile/shared/widgets/scrollable_blue_header.dart';

class _InMemoryTokenStorage extends TokenStorage {
  String? _token;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> save(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID');
  });

  testWidgets('Mengalihkan pengguna belum login ke layar Masuk', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          useMockDataProvider.overrideWithValue(true),
          tokenStorageProvider.overrideWithValue(_InMemoryTokenStorage()),
        ],
        child: const NgeCekApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsWidgets);
    expect(find.text('Cek Ruangan, Pantau Fasilitas!'), findsOneWidget);
  });

  testWidgets('Login mahasiswa mengarahkan ke Beranda, login admin ke Dashboard', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        useMockDataProvider.overrideWithValue(true),
        tokenStorageProvider.overrideWithValue(_InMemoryTokenStorage()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const NgeCekApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Login sebagai Mahasiswa (tanpa await langsung agar FakeAsync memajukan timer lewat pumpAndSettle)
    final loginMhsFuture = container
        .read(authControllerProvider.notifier)
        .login(email: 'luthfi@email.com', password: 'password123');
    await tester.pump(const Duration(milliseconds: 400));
    await loginMhsFuture;
    await tester.pumpAndSettle();

    expect(find.text('Halo, Luthfi!'), findsOneWidget);

    // Logout kembali ke Masuk
    final logoutFuture = container.read(authControllerProvider.notifier).logout();
    await tester.pump(const Duration(milliseconds: 400));
    await logoutFuture;
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsWidgets);

    // Login sebagai Admin
    final loginAdminFuture = container
        .read(authControllerProvider.notifier)
        .login(email: 'admin@email.com', password: 'admin123');
    await tester.pump(const Duration(milliseconds: 400));
    await loginAdminFuture;
    await tester.pumpAndSettle();

    expect(find.text('Halo, Admin'), findsOneWidget);
    expect(find.text('Ringkasan data kampus.'), findsOneWidget);
  });

  testWidgets(
    'Header biru Beranda ikut tergulir ke atas dan tidak tertinggal di belakang judul seksi',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer(
        overrides: [
          useMockDataProvider.overrideWithValue(true),
          tokenStorageProvider.overrideWithValue(_InMemoryTokenStorage()),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const NgeCekApp(),
        ),
      );
      await tester.pumpAndSettle();

      final loginFuture = container
          .read(authControllerProvider.notifier)
          .login(email: 'luthfi@email.com', password: 'password123');
      await tester.pump(const Duration(milliseconds: 400));
      await loginFuture;
      await tester.pumpAndSettle();

      final headerFinder = find.byType(ScrollableBlueHeader);
      final sectionTitleFinder = find.text('Ruangan tersedia sekarang');
      expect(headerFinder, findsOneWidget);
      expect(sectionTitleFinder, findsOneWidget);

      final initialHeaderTop = tester.getTopLeft(headerFinder).dy;
      final initialHeaderBottom = tester.getBottomLeft(headerFinder).dy;
      final initialSectionTop = tester.getTopLeft(sectionTitleFinder).dy;

      // Pada posisi awal, header mulai dari y=0 dan berhenti di atas seksi ruangan.
      expect(initialHeaderTop, equals(0));
      expect(initialHeaderBottom, lessThan(initialSectionTop));

      // Gulir konten Beranda ke bawah sejauh 260px.
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -260),
      );
      await tester.pumpAndSettle();

      final scrolledSectionTop = tester.getTopLeft(sectionTitleFinder).dy;
      expect(scrolledSectionTop, lessThan(initialSectionTop));

      // Bila ScrollableBlueHeader masih ada di pohon render, batas bawahnya
      // wajib tetap berada di atas "Ruangan tersedia sekarang" (tidak menumpuk).
      if (headerFinder.evaluate().isNotEmpty) {
        final scrolledHeaderTop = tester.getTopLeft(headerFinder).dy;
        final scrolledHeaderBottom = tester.getBottomLeft(headerFinder).dy;
        expect(scrolledHeaderTop, lessThan(0));
        expect(scrolledHeaderBottom, lessThan(scrolledSectionTop));
      }
    },
  );

  test(
    'Laporan baru dari Mahasiswa langsung muncul di Admin setelah pindah akun',
    () async {
      final container = ProviderContainer(
        overrides: [
          useMockDataProvider.overrideWithValue(true),
          tokenStorageProvider.overrideWithValue(_InMemoryTokenStorage()),
        ],
      );
      addTearDown(container.dispose);

      // 1. Admin login & baca daftar laporan awal (4 laporan).
      await container
          .read(authControllerProvider.notifier)
          .login(email: 'admin@email.com', password: 'admin123');
      final before = await container.read(adminAllReportsProvider.future);
      expect(before.length, 4);

      // 2. Logout lalu login sebagai Mahasiswa & kirim laporan baru.
      await container.read(authControllerProvider.notifier).logout();
      final mhs = await container
          .read(authControllerProvider.notifier)
          .login(email: 'luthfi@email.com', password: 'password123');

      await container.read(reportRepositoryProvider).createReport(
        userId: mhs.id,
        pelaporNama: mhs.nama,
        fasilitasId: 1,
        judul: 'Lampu berkedip',
        deskripsi: 'Lampu depan papan tulis berkedip terus.',
        photos: const [],
      );

      // 3. Logout lalu login kembali sebagai Admin -> cache otomatis di-reset
      // karena userId berubah, sehingga laporan ke-5 langsung terbaca.
      await container.read(authControllerProvider.notifier).logout();
      await container
          .read(authControllerProvider.notifier)
          .login(email: 'admin@email.com', password: 'admin123');

      final after = await container.read(adminAllReportsProvider.future);
      expect(after.length, 5);
      expect(after.any((l) => l.judul == 'Lampu berkedip'), isTrue);
    },
  );

  group('Logika ketersediaan ruangan (MockStore)', () {
    test('Jadwal berdekatan tidak bentrok, jadwal tumpang tindih terfilter', () {
      final store = MockStore();
      final selasa = DateTime(2026, 11, 24); // Selasa

      // A.202 dipakai 08:00-10:00 dan 10:00-12:00 serta 13:00-15:00
      // Pada 10:00-12:00 A.202 tidak boleh muncul di hasil tersedia:
      final pagi = store.searchAvailableRooms(
        tanggal: selasa,
        jamMulai: const TimeOfDay(hour: 10, minute: 0),
        jamSelesai: const TimeOfDay(hour: 12, minute: 0),
      );
      expect(pagi.any((r) => r.ruangan.kodeRuangan == 'A.202'), isFalse);
      expect(pagi.any((r) => r.ruangan.kodeRuangan == 'A.201'), isTrue);

      // Jeda tepat di antara 12:00-13:00 (berdekatan dengan 10:00-12:00 & 13:00-15:00) TIDAK bentrok:
      final siang = store.searchAvailableRooms(
        tanggal: selasa,
        jamMulai: const TimeOfDay(hour: 12, minute: 0),
        jamSelesai: const TimeOfDay(hour: 13, minute: 0),
      );
      expect(siang.any((r) => r.ruangan.kodeRuangan == 'A.202'), isTrue);
    });

    test('Jadwal khusus pembatalan, perubahan ruangan, dan pengganti bekerja akurat', () {
      final store = MockStore();

      // 15 Des 2026 (Selasa): jadwal reguler id=5 (A.201 13:00-15:00) dibatalkan
      final batalDate = DateTime(2026, 12, 15);
      final resBatal = store.searchAvailableRooms(
        tanggal: batalDate,
        jamMulai: const TimeOfDay(hour: 13, minute: 0),
        jamSelesai: const TimeOfDay(hour: 15, minute: 0),
      );
      expect(resBatal.any((r) => r.ruangan.kodeRuangan == 'A.201'), isTrue);

      // 14 Des 2026 (Senin): jadwal reguler id=1 (A.201 08:00-10:30) dipindah ke A.206 10:00-12:30
      final pindahDate = DateTime(2026, 12, 14);
      final pagiSenin = store.searchAvailableRooms(
        tanggal: pindahDate,
        jamMulai: const TimeOfDay(hour: 8, minute: 0),
        jamSelesai: const TimeOfDay(hour: 10, minute: 0),
      );
      expect(pagiSenin.any((r) => r.ruangan.kodeRuangan == 'A.201'), isTrue);

      final siangSenin = store.searchAvailableRooms(
        tanggal: pindahDate,
        jamMulai: const TimeOfDay(hour: 10, minute: 0),
        jamSelesai: const TimeOfDay(hour: 12, minute: 0),
      );
      expect(siangSenin.any((r) => r.ruangan.kodeRuangan == 'A.206'), isFalse);

      // 18 Des 2026 (Jumat): kelas pengganti di B.105 13:00-15:30
      final penggantiDate = DateTime(2026, 12, 18);
      final jumatSiang = store.searchAvailableRooms(
        tanggal: penggantiDate,
        jamMulai: const TimeOfDay(hour: 13, minute: 0),
        jamSelesai: const TimeOfDay(hour: 15, minute: 0),
      );
      expect(jumatSiang.any((r) => r.ruangan.kodeRuangan == 'B.105'), isFalse);

      // Evaluasi status sedang digunakan
      final detailA202 = store.roomDetail(
        2,
        tanggal: DateTime(2026, 11, 24),
        jam: const TimeOfDay(hour: 10, minute: 30),
      );
      expect(
        detailA202.ketersediaan.status,
        StatusKetersediaan.sedangDigunakan,
      );
    });
  });
}
