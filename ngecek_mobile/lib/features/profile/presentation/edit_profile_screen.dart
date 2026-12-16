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

/// Layar 10 — Ubah Profil (NIM dikunci, tidak bisa diubah).
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _nimCtrl;
  bool _saving = false;
  AppException? _serverError;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user;
    _namaCtrl = TextEditingController(text: user?.nama ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _nimCtrl = TextEditingController(text: user?.nim ?? '-');
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _nimCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await ref.read(authControllerProvider.notifier).updateProfile(
        nama: _namaCtrl.text,
        email: _emailCtrl.text,
      );
      if (!mounted) return;
      showAppSnackBar(context, 'Profil berhasil diperbarui.');
      context.pop();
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

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(
            title: 'Ubah Profil',
            showBack: true,
            backLabel: 'Kembali ke profil',
            onBack: _back,
            bottom: Center(
              child: Container(
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 4),
                ),
                child: Text(
                  user?.initial ?? 'M',
                  style: AppTextStyles.display.copyWith(fontSize: 32),
                ),
              ),
            ),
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
                        label: 'Nama',
                        controller: _namaCtrl,
                        textInputAction: TextInputAction.next,
                        validator: Validators.combine([
                          (v) => Validators.required(v, field: 'Nama'),
                          (v) => Validators.maxLength(v, 100, field: 'Nama'),
                        ]),
                        errorText: _serverError?.fieldError('nama'),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppTextField(
                        label: 'Email',
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        validator: Validators.email,
                        errorText: _serverError?.fieldError('email'),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppTextField(
                        label: 'NIM',
                        controller: _nimCtrl,
                        enabled: false,
                        readOnly: true,
                        helperText: 'NIM tidak bisa diubah.',
                        suffix: const Icon(
                          Icons.lock_outline_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x5),
                      PrimaryButton(
                        label: 'Simpan Perubahan',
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
