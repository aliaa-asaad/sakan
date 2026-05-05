import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../cubit/auth_cubit.dart';
import '../data/auth_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/shared/widgets/default_button.dart';
import '../../../core/shared/widgets/default_field.dart';
import '../../../core/shared/widgets/app_card.dart';

class LoginScreen extends StatefulWidget {
  final bool isAdmin;
  const LoginScreen({super.key, this.isAdmin = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(AuthRepository()),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (ctx, state) {
          if (state is AuthSuccess) {
            if (state.isAdmin) {
              ctx.go('/admin');
            } else {
              ctx.go('/track');
            }
          }
          if (state is AuthError) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text(state.message, style: GoogleFonts.cairo()),
                backgroundColor: AppColors.rejected,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        },
        builder: (ctx, state) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        // Logo area
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(Icons.favorite, color: Colors.white, size: 40),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.isAdmin ? 'لوحة إدارة سكن' : 'أهلاً بك في سكن',
                          style: GoogleFonts.cairo(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'تسجيل الدخول للمتابعة',
                          style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 32),
                        AppCard(
                          child: Column(
                            children: [
                              DefaultField(
                                label: 'البريد الإلكتروني',
                                hint: 'example@email.com',
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                prefixIcon: Icons.email_outlined,
                              ),
                              const SizedBox(height: 16),
                              DefaultField(
                                label: 'كلمة المرور',
                                hint: '••••••••',
                                controller: _passCtrl,
                                obscureText: _obscure,
                                prefixIcon: Icons.lock_outline,
                                suffix: GestureDetector(
                                  onTap: () => setState(() => _obscure = !_obscure),
                                  child: Icon(
                                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                    color: AppColors.textHint,
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              DefaultButton(
                                label: 'تسجيل الدخول',
                                isLoading: state is AuthLoading,
                                onPressed: () => ctx.read<AuthCubit>().signIn(
                                  _emailCtrl.text.trim(),
                                  _passCtrl.text.trim(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!widget.isAdmin) ...[
                          const SizedBox(height: 20),
                          TextButton(
                            onPressed: () => context.go('/'),
                            child: Text(
                              'العودة للرئيسية',
                              style: GoogleFonts.cairo(color: AppColors.primary, fontSize: 14),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
