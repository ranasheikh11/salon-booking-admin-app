import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../data/auth_repository.dart';

class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const ChangePasswordSheet(),
    );
  }

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('পাসওয়ার্ড পরিবর্তন', style: TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              AppTextField(controller: _oldCtrl, label: 'বর্তমান পাসওয়ার্ড', obscureText: true, validator: (v) => AppValidators.requiredText(v, 'বর্তমান পাসওয়ার্ড')),
              const SizedBox(height: 12),
              AppTextField(controller: _newCtrl, label: 'নতুন পাসওয়ার্ড', obscureText: true, validator: (v) => AppValidators.requiredText(v, 'নতুন পাসওয়ার্ড', minLength: 6)),
              const SizedBox(height: 16),
              AppButton(
                label: 'পাসওয়ার্ড আপডেট করুন',
                fullWidth: true,
                loading: _loading,
                onPressed: () async {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  setState(() => _loading = true);
                  final res = await context.read<AuthRepository>().changePassword(
                        currentPassword: _oldCtrl.text,
                        newPassword: _newCtrl.text,
                      );
                  if (!context.mounted) return;
                  setState(() => _loading = false);
                  if (res.success) {
                    Navigator.of(context).pop();
                    AppSnackbar.show(context, message: 'পাসওয়ার্ড আপডেট হয়েছে', type: AppSnackType.success);
                  } else {
                    AppSnackbar.show(context, message: res.message, type: AppSnackType.error);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
