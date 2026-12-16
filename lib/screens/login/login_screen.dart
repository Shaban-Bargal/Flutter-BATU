import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../data/api_session.dart';
import '../../widgets/app_feedback.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _obscurePassword = true;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  static const String _loginUrl =
      "https://e-commerce-website-backend-topaz.vercel.app/api/user/login";

  late final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
    ),
  );

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await _dio.post(
        _loginUrl,
        data: {
          "email": _emailController.text.trim(),
          "password": _passwordController.text,
        },
      );

      debugPrint("✅ Login Success: ${response.statusCode}");
      debugPrint("✅ User Data: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Keep the session: the store's orders endpoint is guarded by the
        // cookie this response sets.
        ApiSession.instance.capture(response);
        if (mounted) {
          _showSnackBar(
            "Welcome back! Redirecting to store...",
            isError: false,
          );
          await Future.delayed(const Duration(milliseconds: 350));
          if (!mounted) return;
          Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        }
      }
    } on DioException catch (e) {
      debugPrint("❌ Dio Login Error Status: ${e.response?.statusCode}");
      debugPrint("❌ Dio Login Error Data: ${e.response?.data}");

      String errorMessage = "Something went wrong. Please try again.";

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
    if (value == null || value.isEmpty) return "Please enter your password";
    if (value.length < 6) return "Password must be at least 6 characters";
    return null;
  }

  @override
  void dispose() {
    _animController.dispose();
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
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xl,
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _buildBrandRow(),
                            const SizedBox(height: AppSpacing.xxl),
                            Text(
                              "FRESH GROCERIES, DAILY",
                              style: context.type.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                                letterSpacing: 1.8,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            const Text(
                              "Good food,\ndelivered with care.",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                height: 1.14,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.0,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              "Sign in to pick up your basket where you left it.",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.96),
                                fontSize: 13.5,
                                height: 1.45,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            _buildFormCard(context),
                            const SizedBox(height: AppSpacing.lg),
                            _buildFooter(context),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandRow() {
    return Row(
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadius.brSm,
            boxShadow: AppShadows.lifted,
          ),
          child: const Icon(
            Icons.shopping_bag_rounded,
            color: AppColors.accent,
            size: 22,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        const Text(
          "FreshCart",
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ],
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
            Text("Welcome back", style: context.type.headlineLarge),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              "Use your store account to continue.",
              style: context.type.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),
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
              onFieldSubmitted: (_) => _isLoading ? null : _login(),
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/forgot-password');
                },
                child: const Text(
                  "Forgot password?",
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _isLoading ? null : _login,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brSm,
                  ),
                  elevation: 0,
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
                    : const Text("Sign in"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          "New to FreshCart?",
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.96),
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.pushNamed(context, '/register');
          },
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          ),
          child: const Text(
            "Create account",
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
    );
  }
}

/// Concentric ripples in the top-right corner: the "ocean" motif, drawn once
/// and ignored by hit testing.
class _RipplePainter extends CustomPainter {
  const _RipplePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.92, size.height * 0.06);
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
          AppColors.accentBright.withValues(alpha: 0.28),
          AppColors.accentBright.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 220));
    canvas.drawCircle(center, 220, glow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
