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
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../auth/presentation/auth_controller.dart';

/// Layar 11 — Ubah Kata Sandi (minimal 8 karakter + tombol tampil/sembunyikan).
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _saving = false;
  AppException? _serverError;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  Future<void> _save() async {
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await ref.read(authControllerProvider.notifier).changePassword(
        currentPassword: _currentCtrl.text,
        newPassword: _newCtrl.text,
        newPasswordConfirmation: _confirmCtrl.text,
      );
      if (!mounted) return;
      showAppSnackBar(context, 'Kata sandi berhasil diperbarui.');
      _back();
    } catch (e) {
      if (!mounted) return;
      if (e is AppException && e.fieldErrors != null) {
        setState(() => _serverError = e);
      }
      showAppSnackBar(context, errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(
            title: 'Ubah Kata Sandi',
            showBack: true,
            backLabel: 'Kembali ke profil',
            onBack: _back,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: ResponsiveCenter(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        label: 'Kata sandi saat ini',
                        controller: _currentCtrl,
                        hint: 'Masukkan kata sandi saat ini',
                        isPassword: true,
                        textInputAction: TextInputAction.next,
                        validator: (v) => Validators.required(
                          v,
                          field: 'Kata sandi saat ini',
                        ),
                        errorText: _serverError?.fieldError('current_password'),
                      ),
                      const SizedBox(height: AppSpacing.x3),
                      AppTextField(
                        label: 'Kata sandi baru',
                        controller: _newCtrl,
                        hint: 'Masukkan kata sandi baru',
                        isPassword: true,
                        textInputAction: TextInputAction.next,
                        helperText: 'Gunakan minimal 8 karakter.',
                        validator: (v) =>
                            Validators.password(v, field: 'Kata sandi baru'),
                        errorText: _serverError?.fieldError('password'),
                      ),
                      const SizedBox(height: AppSpacing.x3),
                      AppTextField(
                        label: 'Ulangi kata sandi baru',
                        controller: _confirmCtrl,
                        hint: 'Ketik ulang kata sandi baru',
                        isPassword: true,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _save(),
                        validator: (v) {
                          final req = Validators.required(
                            v,
                            field: 'Konfirmasi kata sandi baru',
                          );
                          if (req != null) return req;
                          if (v != _newCtrl.text) {
                            return 'Ulangi kata sandi baru tidak cocok.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.x5),
                      PrimaryButton(
                        label: 'Simpan Kata Sandi',
                        loading: _saving,
                        onPressed: _save,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        height: 48,
                        child: TextButton(
                          onPressed: _back,
                          child: Text(
                            'Batal',
                            style: AppTextStyles.input.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
