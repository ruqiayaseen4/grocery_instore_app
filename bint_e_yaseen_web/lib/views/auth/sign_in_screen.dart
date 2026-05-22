import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../views/auth/sign_up_screen.dart';
import '../../views/auth/forgot_password_screen.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../widgets/common/custom_textfield.dart';

class SignInScreen extends StatefulWidget {
  /// If set, the user will be redirected here after a successful sign-in.
  /// Used when a guest tries to access a protected page (cart, checkout, etc.)
  final String? redirectRoute;

  const SignInScreen({super.key, this.redirectRoute});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  late AnimationController _bgZoomController;
  late AnimationController _particleController;
  late Animation<double> _bgZoomAnim;

  final List<_Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _bgZoomController = AnimationController(
        vsync: this, duration: const Duration(seconds: 12))
      ..repeat(reverse: true);
    _bgZoomAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _bgZoomController, curve: Curves.easeInOut),
    );

    _particleController = AnimationController(
        vsync: this, duration: const Duration(seconds: 4))
      ..repeat();

    for (int i = 0; i < 55; i++) {
      _particles.add(_Particle(random: _random));
    }
  }

  @override
  void dispose() {
    _bgZoomController.dispose();
    _particleController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Sign In ─────────────────────────────────────────────────────────────
  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    final success = await authVM.signIn(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (mounted) {
      if (success) {
        // Go to the page they originally wanted, or home by default
        Navigator.pushReplacementNamed(
          context,
          widget.redirectRoute ?? '/home',
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authVM.errorMessage ?? 'Sign in failed')),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  // ── Google Sign In ───────────────────────────────────────────────────────
  Future<void> _googleSignIn() async {
    setState(() => _isLoading = true);
    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    final success = await authVM.signInWithGoogle();
    if (mounted) {
      if (success) {
        Navigator.pushReplacementNamed(
          context,
          widget.redirectRoute ?? '/home',
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(authVM.errorMessage ?? 'Google sign in failed')),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  // ── Continue as Guest ────────────────────────────────────────────────────
  void _continueAsGuest() {
    // Always go to home — guests cannot access protected pages
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final cardWidth = ResponsiveHelper.cardWidth(context);
    final bool isRedirected = widget.redirectRoute != null;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Animated background ──────────────────────────────────────
          AnimatedBuilder(
            animation: _bgZoomAnim,
            builder: (_, __) => Transform.scale(
              scale: _bgZoomAnim.value,
              child: Image.asset(
                'assets/images/splash_background.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),

          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xDD1a0530),
                  Color(0xBB2a0845),
                  Color(0x991a0530),
                ],
              ),
            ),
          ),

          AnimatedBuilder(
            animation: _particleController,
            builder: (_, __) => CustomPaint(
              painter: _ParticlePainter(
                  particles: _particles,
                  progress: _particleController.value),
              size: Size.infinite,
            ),
          ),

          // ── Main content ─────────────────────────────────────────────
          Center(
            child: SingleChildScrollView(
              padding:
              const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo
                  Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.35),
                            blurRadius: 24,
                            spreadRadius: 2),
                        BoxShadow(
                            color:
                            const Color(0xFF9b30d9).withOpacity(0.55),
                            blurRadius: 36,
                            spreadRadius: 6),
                      ],
                    ),
                    child: ClipOval(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.asset('assets/logo1.png',
                            fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Bint-e-Yaseen',
                      style: AppTextStyles.heading1
                          .copyWith(color: AppColors.accent)),
                  const Text('GROCERY STORE',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white60,
                          letterSpacing: 5)),

                  // ── "Sign in to continue" banner (shown when redirected) ──
                  if (isRedirected) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.accent.withOpacity(0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.lock_outline,
                              color: AppColors.accent, size: 16),
                          SizedBox(width: 8),
                          Text(
                            'Please sign in to continue',
                            style: TextStyle(
                                color: AppColors.accent, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // ── Glass card ───────────────────────────────────────
                  ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                      child: Container(
                        width: cardWidth,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 36, vertical: 36),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.22),
                              width: 1.5),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Sign In',
                                  style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                              const SizedBox(height: 6),
                              Text(
                                  'Welcome back! Please enter your details',
                                  style: AppTextStyles.body2),

                              const SizedBox(height: 28),

                              CustomTextField(
                                controller: _emailController,
                                label: 'Email Address',
                                icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 16),

                              CustomTextField(
                                controller: _passwordController,
                                label: 'Password',
                                icon: Icons.lock_outline,
                                obscureText: _obscurePassword,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: Colors.white60,
                                  ),
                                  onPressed: () => setState(() =>
                                  _obscurePassword = !_obscurePassword),
                                ),
                              ),

                              const SizedBox(height: 14),

                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Checkbox(
                                        value: _rememberMe,
                                        onChanged: (v) => setState(
                                                () => _rememberMe = v!),
                                      ),
                                      const Text('Remember me',
                                          style: TextStyle(
                                              color: Colors.white60,
                                              fontSize: 13)),
                                    ],
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pushNamed(
                                        context, '/forgot-password'),
                                    child: const Text('Forgot Password?',
                                        style: TextStyle(
                                            color: AppColors.accent)),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 24),

                              // ── Sign In button ─────────────────────
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _signIn,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(14)),
                                  ),
                                  child: _isLoading
                                      ? const CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5)
                                      : const Text('Sign In',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700)),
                                ),
                              ),

                              const SizedBox(height: 16),

                              // ── Google Sign In button ──────────────
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: OutlinedButton.icon(
                                  onPressed:
                                  _isLoading ? null : _googleSignIn,
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                        color: Colors.white.withOpacity(0.3)),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(14)),
                                  ),
                                  icon: const Icon(Icons.g_mobiledata,
                                      color: Colors.white, size: 24),
                                  label: const Text('Continue with Google',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14)),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // ── Sign Up link ───────────────────────
                              Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text("Don't have an account? ",
                                        style: TextStyle(
                                            color: Colors.white60,
                                            fontSize: 13)),
                                    GestureDetector(
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/sign-up'),
                                      child: const Text('Sign Up',
                                          style: TextStyle(
                                              color: AppColors.accent,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 12),

                              // ── Divider ────────────────────────────
                              Row(
                                children: [
                                  Expanded(
                                      child: Divider(
                                          color:
                                          Colors.white.withOpacity(0.15))),
                                  const Padding(
                                    padding:
                                    EdgeInsets.symmetric(horizontal: 12),
                                    child: Text('or',
                                        style: TextStyle(
                                            color: Colors.white38,
                                            fontSize: 12)),
                                  ),
                                  Expanded(
                                      child: Divider(
                                          color:
                                          Colors.white.withOpacity(0.15))),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // ── Continue as Guest ──────────────────
                              Center(
                                child: TextButton.icon(
                                  onPressed: _continueAsGuest,
                                  icon: const Icon(
                                    Icons.person_outline,
                                    color: Colors.white38,
                                    size: 16,
                                  ),
                                  label: const Text(
                                    'Continue as Guest',
                                    style: TextStyle(
                                      color: Colors.white38,
                                      fontSize: 13,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Colors.white30,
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
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== Particle System ====================
class _Particle {
  late double x, y, size, speed, opacity, phase;

  _Particle({required Random random}) {
    _reset(random);
    y = random.nextDouble();
  }

  void _reset(Random random) {
    x = random.nextDouble();
    y = 1.0 + random.nextDouble() * 0.2;
    size = random.nextDouble() * 3.5 + 1.2;
    speed = random.nextDouble() * 0.18 + 0.06;
    opacity = random.nextDouble() * 0.6 + 0.2;
    phase = random.nextDouble() * 2 * 3.1416;
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final Random _random = Random(42);

  _ParticlePainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      p.y -= p.speed * 0.004;
      final swayX = sin(progress * 2 * 3.1416 + p.phase) * 0.006;
      if (p.y < -0.05) p._reset(_random);

      final px = (p.x + swayX) * size.width;
      final py = p.y * size.height;
      final twinkle =
      (sin(progress * 4 * 3.1416 + p.phase) * 0.3 + 0.7).clamp(0.0, 1.0);

      final paint = Paint()
        ..color = Colors.white.withOpacity(p.opacity * twinkle)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.size * 0.8);

      canvas.drawCircle(Offset(px, py), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}