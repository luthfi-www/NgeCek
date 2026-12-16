import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin_dashboard/presentation/admin_dashboard_screen.dart';
import '../../features/admin_data/presentation/fasilitas_crud_screens.dart';
import '../../features/admin_data/presentation/gedung_crud_screens.dart';
import '../../features/admin_data/presentation/kelola_data_screen.dart';
import '../../features/admin_data/presentation/mata_kuliah_crud_screens.dart';
import '../../features/admin_data/presentation/ruangan_crud_screens.dart';
import '../../features/admin_report/presentation/admin_report_detail_screen.dart';
import '../../features/admin_report/presentation/admin_report_list_screen.dart';
import '../../features/admin_schedule/presentation/jadwal_khusus_form_screen.dart';
import '../../features/admin_schedule/presentation/jadwal_list_screens.dart';
import '../../features/admin_schedule/presentation/jadwal_reguler_form_screen.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/notification/presentation/notification_screen.dart';
import '../../features/profile/presentation/change_password_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/report/presentation/create_report_screen.dart';
import '../../features/report/presentation/report_history_screen.dart';
import '../../features/room/presentation/room_detail_screen.dart';
import '../../features/search/presentation/search_results_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../shared/widgets/app_shells.dart';
import 'app_routes.dart';

/// Konfigurasi GoRouter dengan guard status login & pemisahan role
/// (`mahasiswa` vs `admin`).
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ref.watch(routerRefreshProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final path = state.matchedLocation;

      // 1. Saat sesi awal masih diperiksa, tahan di splash.
      if (auth.initializing) {
        return path == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final isAuthRoute =
          path == AppRoutes.login || path == AppRoutes.register;

      // 2. Belum login -> hanya boleh di /masuk atau /daftar.
      if (!auth.isLoggedIn) {
        return isAuthRoute ? null : AppRoutes.login;
      }

      // 3. Sudah login sebagai Admin -> hanya boleh di area /admin/*.
      if (auth.isAdmin) {
        if (isAuthRoute ||
            path == AppRoutes.splash ||
            !path.startsWith('/admin')) {
          return AppRoutes.adminDashboard;
        }
        return null;
      }

      // 4. Sudah login sebagai Mahasiswa -> dilarang masuk /admin/* atau auth.
      if (isAuthRoute ||
          path == AppRoutes.splash ||
          path.startsWith('/admin')) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),

      // Shell Mahasiswa (4 tab)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            StudentShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (context, state) => const SearchScreen(),
                routes: [
                  GoRoute(
                    path: 'hasil',
                    builder: (context, state) => const SearchResultsScreen(),
                  ),
                  GoRoute(
                    path: 'ruangan/:id',
                    builder: (context, state) {
                      final id =
                          int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
                      return RoomDetailScreen(roomId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reports,
                builder: (context, state) => const ReportHistoryScreen(),
                routes: [
                  GoRoute(
                    path: 'baru',
                    builder: (context, state) {
                      final q = state.uri.queryParameters;
                      return CreateReportScreen(
                        initialFasilitasId: int.tryParse(
                          q['fasilitasId'] ?? '',
                        ),
                        initialRuanganId: int.tryParse(q['ruanganId'] ?? ''),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'ubah',
                    builder: (context, state) => const EditProfileScreen(),
                  ),
                  GoRoute(
                    path: 'sandi',
                    builder: (context, state) => const ChangePasswordScreen(),
                  ),
                  GoRoute(
                    path: 'notifikasi',
                    builder: (context, state) => const NotificationScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // Shell Admin (4 tab)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AdminShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.adminDashboard,
                builder: (context, state) => const AdminDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.adminData,
                builder: (context, state) => const KelolaDataScreen(),
                routes: [
                  GoRoute(
                    path: 'gedung',
                    builder: (context, state) => const AdminGedungListScreen(),
                    routes: [
                      GoRoute(
                        path: 'tambah',
                        builder: (context, state) =>
                            const AdminGedungFormScreen(),
                      ),
                      GoRoute(
                        path: ':id/ubah',
                        builder: (context, state) => AdminGedungFormScreen(
                          editId: int.tryParse(state.pathParameters['id'] ?? ''),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'ruangan',
                    builder: (context, state) => const AdminRuanganListScreen(),
                    routes: [
                      GoRoute(
                        path: 'tambah',
                        builder: (context, state) =>
                            const AdminRuanganFormScreen(),
                      ),
                      GoRoute(
                        path: ':id/ubah',
                        builder: (context, state) => AdminRuanganFormScreen(
                          editId: int.tryParse(state.pathParameters['id'] ?? ''),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'fasilitas',
                    builder: (context, state) =>
                        const AdminFasilitasListScreen(),
                    routes: [
                      GoRoute(
                        path: 'tambah',
                        builder: (context, state) =>
                            const AdminFasilitasFormScreen(),
                      ),
                      GoRoute(
                        path: ':id/ubah',
                        builder: (context, state) => AdminFasilitasFormScreen(
                          editId: int.tryParse(state.pathParameters['id'] ?? ''),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'mata-kuliah',
                    builder: (context, state) =>
                        const AdminMataKuliahListScreen(),
                    routes: [
                      GoRoute(
                        path: 'tambah',
                        builder: (context, state) =>
                            const AdminMataKuliahFormScreen(),
                      ),
                      GoRoute(
                        path: ':id/ubah',
                        builder: (context, state) => AdminMataKuliahFormScreen(
                          editId: int.tryParse(state.pathParameters['id'] ?? ''),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.adminJadwalReguler,
                builder: (context, state) =>
                    const AdminJadwalRegulerListScreen(),
                routes: [
                  GoRoute(
                    path: 'reguler/tambah',
                    builder: (context, state) =>
                        const AdminJadwalRegulerFormScreen(),
                  ),
                  GoRoute(
                    path: 'reguler/:id/ubah',
                    builder: (context, state) => AdminJadwalRegulerFormScreen(
                      editId: int.tryParse(state.pathParameters['id'] ?? ''),
                    ),
                  ),
                  GoRoute(
                    path: 'khusus',
                    builder: (context, state) =>
                        const AdminJadwalKhususListScreen(),
                    routes: [
                      GoRoute(
                        path: 'tambah',
                        builder: (context, state) =>
                            const AdminJadwalKhususFormScreen(),
                      ),
                      GoRoute(
                        path: ':id/ubah',
                        builder: (context, state) =>
                            AdminJadwalKhususFormScreen(
                              editId: int.tryParse(
                                state.pathParameters['id'] ?? '',
                              ),
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.adminLaporan,
                builder: (context, state) => const AdminReportListScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => AdminReportDetailScreen(
                      reportId:
                          int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
