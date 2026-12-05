import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_admin/core/theme/app_colors.dart';
import 'package:salon_admin/core/utils/validators.dart';
import 'package:salon_admin/core/widgets/app_button.dart';
import 'package:salon_admin/core/widgets/app_card.dart';
import 'package:salon_admin/core/widgets/app_snackbar.dart';
import 'package:salon_admin/core/widgets/app_text_field.dart';
import 'package:salon_admin/features/auth/bloc/auth_bloc.dart';
import 'package:salon_admin/features/auth/bloc/auth_event.dart';
import 'package:salon_admin/features/auth/bloc/auth_state.dart';
import '../widgets/login_header.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
          AuthLoginRequested(email: _emailCtrl.text, password: _passCtrl.text),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.failure && state.errorMessage.isNotEmpty) {
              AppSnackbar.show(context, message: state.errorMessage, type: AppSnackType.error);
            }
          },
          builder: (context, state) {
            final isLoading = state.status == AuthStatus.loading;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const LoginHeader(),
                      const SizedBox(height: 24),
                      AppCard(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              AppTextField(
                                controller: _emailCtrl,
                                label: 'অ্যাডমিন ইমেইল',
                                hint: 'admin@salon.com',
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: AppValidators.email,
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                controller: _passCtrl,
                                label: 'পাসওয়ার্ড',
                                hint: '••••••',
                                prefixIcon: Icons.lock_outline,
                                obscureText: _obscure,
                                validator: (v) => AppValidators.requiredText(v, 'পাসওয়ার্ড', minLength: 6),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                  icon: Icon(
                                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                    color: AppColors.muted,
                                    size: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              AppButton(label: 'লগইন করুন', fullWidth: true, loading: isLoading, onPressed: _submit),
                            ],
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
    );
  }
}
