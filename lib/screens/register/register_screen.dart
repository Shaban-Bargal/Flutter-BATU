import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../data/api_session.dart';
import '../../widgets/app_feedback.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _obscurePassword = true;
  double _passwordStrength = 0.0;

  static const String _registerUrl =
      "https://e-commerce-website-backend-topaz.vercel.app/api/user/register";

  late final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      extra: <String, dynamic>{'withCredentials': true},
    ),
  );

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_updatePasswordStrength);
  }

  void _updatePasswordStrength() {
    final pass = _passwordController.text;
    double score = 0;
    if (pass.isEmpty) {
      score = 0;
    } else {
      if (pass.length >= 6) score += 0.35;
      if (pass.length >= 8) score += 0.25;
      if (RegExp(r'[A-Z]').hasMatch(pass) || RegExp(r'[0-9]').hasMatch(pass)) {
        score += 0.2;
      }
      if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(pass)) {
        score += 0.2;
      }
    }
    if (score != _passwordStrength && mounted) {
      setState(() => _passwordStrength = score.clamp(0.0, 1.0));
    }
  }

  Color get _strengthColor {
    if (_passwordStrength < 0.4) return AppColors.danger;
    if (_passwordStrength < 0.75) return AppColors.warning;
    return AppColors.accent;
  }

  String get _strengthLabel {
    if (_passwordController.text.isEmpty) return "";
    if (_passwordStrength < 0.4) return "Weak password";
    if (_passwordStrength < 0.75) return "Medium password";
    return "Strong password";
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await _dio.post(
        _registerUrl,
        data: {
          "name": _nameController.text.trim(),
          "email": _emailController.text.trim(),
          "password": _passwordController.text,
        },
      );

      debugPrint("✅ Response Success: ${response.statusCode}");
      debugPrint("✅ Response Data: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        ApiSession.instance.capture(response);
        if (mounted) {
          _showSnackBar(
            "Account created successfully! Please login.",
            isError: false,
          );
          await Future.delayed(const Duration(milliseconds: 400));
          if (!mounted) return;
          Navigator.pop(context);
        }
      }
    } on DioException catch (e) {
      debugPrint("❌ Dio Error Status Code: ${e.response?.statusCode}");
      debugPrint("❌ Dio Error Data: ${e.response?.data}");
      debugPrint("❌ Dio Error Message: ${e.message}");

      String errorMessage = "Something went wrong during registration.";

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        errorMessage = "Connection timed out. Check your internet connection.";
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = "No internet connection.";
      } else if (e.response?.data is Map) {
        errorMessage =
            (e.response?.data['message'] ??
                    e.response?.data['error'] ??
                    errorMessage)
                .toString();
      }

      if (mounted) {
        _showSnackBar(errorMessage, isError: true);
      }
    } catch (e) {
      debugPrint("❌ Unexpected Error: $e");
      if (mounted) {
        _showSnackBar("Unexpected error occurred.", isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    showAppSnack(
      context,
      message,
      tone: isError ? AppSnackTone.error : AppSnackTone.success,
      duration: const Duration(milliseconds: 2200),
    );
  }

  String? _validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return "Please enter your full name";
    if (trimmed.length < 2) return "Name must be at least 2 characters";
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return "Please enter your email";
    final emailRegex = RegExp(r'^[\w\-\.+]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!emailRegex.hasMatch(trimmed)) {
      return "Please enter a valid email address";
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return "Please enter a password";
    if (value.length < 6) return "Password must be at least 6 characters";
    return null;
  }

  @override
  void dispose() {
    _passwordController.removeListener(_updatePasswordStrength);
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _dio.close();
    super.dispose();
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(prefixIcon, color: AppColors.accent, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 18,
      ),
      border: const OutlineInputBorder(
        borderRadius: AppRadius.brSm,
        borderSide: BorderSide(color: AppColors.outlineSoft),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: AppRadius.brSm,
        borderSide: BorderSide(color: AppColors.outlineSoft),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: AppRadius.brSm,
        borderSide: BorderSide(color: AppColors.accent, width: 1.8),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: AppRadius.brSm,
        borderSide: BorderSide(color: AppColors.danger, width: 1.4),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: AppRadius.brSm,
        borderSide: BorderSide(color: AppColors.danger, width: 1.8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.accentDeeper,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: Stack(
          children: <Widget>[
            const Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _RipplePainter())),
            ),
            SafeArea(
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.16,
                            ),
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        const Text(
                          "Create account",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.lg,
                        ),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                          builder:
                              (
                                BuildContext context,
                                double value,
                                Widget? child,
                              ) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 18 * (1 - value)),
                                    child: child,
                                  ),
                                );
                              },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  "JOIN FRESHCART",
                                  style: context.type.labelSmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.62),
                                    letterSpacing: 1.8,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                const Text(
                                  "One account.\nEverything fresh.",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    height: 1.14,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.9,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                _buildFormCard(context),
                                const SizedBox(height: AppSpacing.lg),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Text(
                                      "Already have an account?",
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.78,
                                        ),
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.xs,
                                        ),
                                      ),
                                      child: const Text(
                                        "Sign in",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13.5,
                                          decoration: TextDecoration.underline,
                                          decorationColor: Colors.white,
                                          decorationThickness: 2,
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brXl,
        boxShadow: AppShadows.lifted,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextFormField(
              controller: _nameController,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              decoration: _buildInputDecoration(
                label: "Full name",
                hint: "Your name",
                prefixIcon: Icons.person_outline_rounded,
              ),
              validator: _validateName,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              decoration: _buildInputDecoration(
                label: "Email address",
                hint: "name@example.com",
                prefixIcon: Icons.alternate_email_rounded,
              ),
              validator: _validateEmail,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _isLoading ? null : _register(),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              decoration: _buildInputDecoration(
                label: "Password",
                hint: "At least 6 characters",
                prefixIcon: Icons.lock_outline_rounded,
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
              validator: _validatePassword,
            ),
            if (_passwordController.text.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  Expanded(
                    child: ClipRRect(
                      borderRadius: AppRadius.brPill,
                      child: LinearProgressIndicator(
                        value: _passwordStrength,
                        minHeight: 5,
                        backgroundColor: AppColors.surfaceMuted,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _strengthColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    _strengthLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: _strengthColor,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _isLoading ? null : _register,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brSm,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.4,
                        ),
                      )
                    : const Text("Create account"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  const _RipplePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.94, size.height * 0.04);
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Colors.white.withValues(alpha: 0.10);
    for (int i = 1; i <= 6; i++) {
      canvas.drawCircle(center, 60.0 * i, stroke);
    }
    final Paint glow = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          AppColors.accentBright.withValues(alpha: 0.26),
          AppColors.accentBright.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 220));
    canvas.drawCircle(center, 220, glow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
