import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/primary_button.dart';
import 'auth_controller.dart';

/// Layar 1 — Masuk (mahasiswa & admin, diarahkan otomatis sesuai role).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  AppException? _serverError;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await ref.read(authControllerProvider.notifier).login(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
    } catch (e) {
      if (!mounted) return;
      if (e is AppException && e.fieldErrors != null) {
        setState(() => _serverError = e);
      }
      showAppSnackBar(context, errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          Positioned(
            top: -90,
            right: -70,
            child: _Circle(size: 260, color: AppColors.headerCircle),
          ),
          Positioned(
            top: 210,
            left: -50,
            child: _Circle(size: 130, color: AppColors.headerCircle),
          ),
          Positioned(
            top: 70,
            left: 36,
            child: _Circle(size: 36, color: AppColors.accent),
          ),
          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          const SizedBox(height: AppSpacing.x6),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.x5,
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 84,
                                  height: 84,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius: BorderRadius.circular(26),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: AppColors.shadowDark,
                                        blurRadius: 24,
                                        offset: Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.apartment_rounded,
                                    size: 44,
                                    color: AppColors.onAccent,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xl),
                                Text(
                                  'NgeCek',
                                  style: AppTextStyles.display.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Cek Ruangan, Pantau Fasilitas!',
                                  style: AppTextStyles.body.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(AppRadius.sheet),
                                ),
                              ),
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.x6,
                                AppSpacing.x8,
                                AppSpacing.x6,
                                AppSpacing.x7,
                              ),
                              child: ResponsiveCenter(
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const Text(
                                        'Masuk',
                                        style: AppTextStyles.h1,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      const Text(
                                        'Cek ruangan kosong dan laporkan fasilitas rusak dari satu aplikasi.',
                                        style: AppTextStyles.bodyMuted,
                                      ),
                                      const SizedBox(height: AppSpacing.x4),
                                      AppTextField(
                                        label: 'Email',
                                        controller: _emailCtrl,
                                        hint: 'nama@email.com',
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        autofillHints: const [
                                          AutofillHints.email,
                                        ],
                                        fillColor: AppColors.background,
                                        validator: Validators.email,
                                        errorText: _serverError?.fieldError(
                                          'email',
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.x4),
                                      AppTextField(
                                        label: 'Kata sandi',
                                        controller: _passwordCtrl,
                                        hint: 'Masukkan kata sandi',
                                        isPassword: true,
                                        textInputAction: TextInputAction.done,
                                        onFieldSubmitted: (_) => _submit(),
                                        autofillHints: const [
                                          AutofillHints.password,
                                        ],
                                        fillColor: AppColors.background,
                                        validator: (v) => Validators.required(
                                          v,
                                          field: 'Kata sandi',
                                        ),
                                        errorText: _serverError?.fieldError(
                                          'password',
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.x5),
                                      PrimaryButton(
                                        label: 'Masuk',
                                        loading: _loading,
                                        onPressed: _submit,
                                      ),
                                      const SizedBox(height: AppSpacing.xl),
                                      Wrap(
                                        alignment: WrapAlignment.center,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          const Text(
                                            'Belum punya akun?',
                                            style: AppTextStyles.bodyMuted,
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                context.push(AppRoutes.register),
                                            child: Text(
                                              'Daftar',
                                              style: AppTextStyles.body
                                                  .copyWith(
                                                    color: AppColors.primary,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
