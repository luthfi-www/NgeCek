import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/primary_button.dart';
import 'auth_controller.dart';

/// Layar Registrasi Akun Mahasiswa (diakses dari tautan "Daftar" di layar Masuk).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  AppException? _serverError;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nimCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await ref.read(authControllerProvider.notifier).register(
        nama: _namaCtrl.text,
        email: _emailCtrl.text,
        nim: _nimCtrl.text,
        password: _passwordCtrl.text,
        passwordConfirmation: _confirmCtrl.text,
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
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(
            title: 'Daftar Akun Mahasiswa',
            subtitle: 'Gunakan email dan NIM aktif kampus.',
            showBack: true,
            backLabel: 'Kembali ke halaman masuk',
            onBack: () => context.pop(),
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
                        label: 'Nama lengkap',
                        controller: _namaCtrl,
                        hint: 'Contoh: Luthfi Pratama',
                        textInputAction: TextInputAction.next,
                        validator: Validators.combine([
                          (v) => Validators.required(v, field: 'Nama'),
                          (v) => Validators.maxLength(v, 100, field: 'Nama'),
                        ]),
                        errorText: _serverError?.fieldError('nama'),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppTextField(
                        label: 'NIM',
                        controller: _nimCtrl,
                        hint: 'Contoh: 22051214001',
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        validator: Validators.combine([
                          (v) => Validators.required(v, field: 'NIM'),
                          (v) => Validators.maxLength(v, 30, field: 'NIM'),
                        ]),
                        errorText: _serverError?.fieldError('nim'),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppTextField(
                        label: 'Email',
                        controller: _emailCtrl,
                        hint: 'nama@mhs.unesa.ac.id',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: Validators.email,
                        errorText: _serverError?.fieldError('email'),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppTextField(
                        label: 'Kata sandi',
                        controller: _passwordCtrl,
                        hint: 'Minimal 8 karakter',
                        isPassword: true,
                        textInputAction: TextInputAction.next,
                        helperText: 'Gunakan minimal 8 karakter.',
                        validator: Validators.password,
                        errorText: _serverError?.fieldError('password'),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppTextField(
                        label: 'Ulangi kata sandi',
                        controller: _confirmCtrl,
                        hint: 'Ketik ulang kata sandi',
                        isPassword: true,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        validator: (v) {
                          final req = Validators.required(
                            v,
                            field: 'Konfirmasi kata sandi',
                          );
                          if (req != null) return req;
                          if (v != _passwordCtrl.text) {
                            return 'Konfirmasi kata sandi tidak cocok.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.x6),
                      PrimaryButton(
                        label: 'Daftar Sekarang',
                        loading: _loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Center(
                        child: TextButton(
                          onPressed: () => context.pop(),
                          child: Text(
                            'Sudah punya akun? Masuk',
                            style: AppTextStyles.link,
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
