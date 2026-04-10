import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../views/auth/sign_in_screen.dart';
import '../../views/privacy_policy_screen.dart';
import '../../views/terms_screen.dart';
import '../../core/utils/role_router.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _selectedRole = 'cashier';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false; // ✅ Terms & Privacy checkbox state

  // ── Animation controllers ─────────────────────────────────────────────────
  late AnimationController _bgZoomController;
  late AnimationController _particleController;
  late AnimationController _cardFadeController;

  Animation<double>? _bgZoomAnim;
  Animation<double>? _cardFadeAnim;
  Animation<Offset>? _cardSlideAnim;

  final List<_Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    _bgZoomController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    _bgZoomAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _bgZoomController, curve: Curves.easeInOut),
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _cardFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _cardFadeAnim = CurvedAnimation(
      parent: _cardFadeController,
      curve: Curves.easeOut,
    );

    _cardSlideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardFadeController,
      curve: Curves.easeOut,
    ));

    for (int i = 0; i < 55; i++) {
      _particles.add(_Particle(random: _random));
    }
  }

  @override
  void dispose() {
    _bgZoomController.dispose();
    _particleController.dispose();
    _cardFadeController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ─── SIGN UP ──────────────────────────────────────────────────────────────
  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    // ✅ Check terms agreement before proceeding
    if (!_agreedToTerms) {
      _showError(
          'You must agree to the Privacy Policy and Terms of Service to continue.');
      return;
    }

    final authVM = Provider.of<AuthViewModel>(context, listen: false);

    final success = await authVM.signUp(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text.trim(),
      _selectedRole,
    );

    if (!mounted) return;

    if (success) {
      // ✅ Navigate based on role
      RoleRouter.navigateByRole(context, authVM.currentUser?.role);
    } else {
      _showError(authVM.errorMessage ?? 'Sign up failed. Please try again.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF7b2fbe),
        behavior: SnackBarBehavior.floating,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Background with slow zoom ────────────────────────────────────
          if (_bgZoomAnim != null)
            AnimatedBuilder(
              animation: _bgZoomAnim!,
              builder: (_, __) => Transform.scale(
                scale: _bgZoomAnim!.value,
                child: Image.asset(
                  'assets/images/splash_background.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),

          // ── Gradient overlay ─────────────────────────────────────────────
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

          // ── Floating particles ───────────────────────────────────────────
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, _) => CustomPaint(
              painter: _ParticlePainter(
                particles: _particles,
                progress: _particleController.value,
              ),
              size: Size.infinite,
            ),
          ),

          // ── Main Card ────────────────────────────────────────────────────
          if (_cardFadeAnim != null && _cardSlideAnim != null)
            FadeTransition(
              opacity: _cardFadeAnim!,
              child: SlideTransition(
                position: _cardSlideAnim!,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ── Logo ─────────────────────────────────────────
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
                                spreadRadius: 2,
                              ),
                              BoxShadow(
                                color: const Color(0xFF9b30d9)
                                    .withOpacity(0.55),
                                blurRadius: 36,
                                spreadRadius: 6,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Image.asset(
                                'assets/logo1.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'Bint-e-Yaseen',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            color: Color(0xFFF5C033),
                            shadows: [
                              Shadow(
                                color: Color(0xAAF5C033),
                                blurRadius: 20,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'GROCERY STORE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white60,
                            letterSpacing: 5,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // ── Glass Card ────────────────────────────────────
                        ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: BackdropFilter(
                            filter:
                            ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                            child: Container(
                              width: 520,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 36,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.22),
                                  width: 1.5,
                                ),
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // ── Header ──────────────────────────
                                    const Text(
                                      'Create Account',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Fill in the details below to get started',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color:
                                        Colors.white.withOpacity(0.6),
                                      ),
                                    ),
                                    const SizedBox(height: 28),

                                    // ── Name + Role row ──────────────────
                                    Row(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _GlassTextField(
                                            controller: _nameController,
                                            label: 'Full Name',
                                            icon: Icons.person_outline,
                                            validator: (v) =>
                                            (v?.trim().isEmpty ?? true)
                                                ? 'Name is required'
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _GlassRoleDropdown(
                                            value: _selectedRole,
                                            onChanged: (v) => setState(
                                                  () => _selectedRole = v!,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 16),

                                    // ── Email ────────────────────────────
                                    _GlassTextField(
                                      controller: _emailController,
                                      label: 'Email Address',
                                      icon: Icons.email_outlined,
                                      keyboardType:
                                      TextInputType.emailAddress,
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty) {
                                          return 'Email is required';
                                        }
                                        if (!v.contains('@') ||
                                            !v.contains('.')) {
                                          return 'Enter a valid email address';
                                        }
                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: 16),

                                    // ── Password ─────────────────────────
                                    _GlassTextField(
                                      controller: _passwordController,
                                      label: 'Password',
                                      icon: Icons.lock_outline,
                                      obscureText: _obscurePassword,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons
                                              .visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: Colors.white60,
                                          size: 20,
                                        ),
                                        onPressed: () => setState(() =>
                                        _obscurePassword =
                                        !_obscurePassword),
                                      ),
                                      validator: (v) =>
                                      (v?.length ?? 0) < 6
                                          ? 'Minimum 6 characters'
                                          : null,
                                    ),

                                    const SizedBox(height: 16),

                                    // ── Confirm Password ─────────────────
                                    _GlassTextField(
                                      controller:
                                      _confirmPasswordController,
                                      label: 'Confirm Password',
                                      icon: Icons.lock_outline,
                                      obscureText: _obscureConfirmPassword,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscureConfirmPassword
                                              ? Icons
                                              .visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: Colors.white60,
                                          size: 20,
                                        ),
                                        onPressed: () => setState(() =>
                                        _obscureConfirmPassword =
                                        !_obscureConfirmPassword),
                                      ),
                                      validator: (v) =>
                                      v != _passwordController.text
                                          ? 'Passwords do not match'
                                          : null,
                                    ),

                                    const SizedBox(height: 20),

                                    // ── Privacy Policy & Terms Checkbox ──
                                    Row(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: Checkbox(
                                            value: _agreedToTerms,
                                            onChanged: (v) => setState(
                                                    () => _agreedToTerms = v!),
                                            side: const BorderSide(
                                                color: Colors.white38),
                                            checkColor:
                                            const Color(0xFF1a0530),
                                            fillColor:
                                            WidgetStateProperty.resolveWith(
                                                  (states) => states.contains(
                                                  WidgetState.selected)
                                                  ? Colors.white
                                                  : Colors.transparent,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                              BorderRadius.circular(4),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Wrap(
                                            crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                            children: [
                                              Text(
                                                'I agree to the ',
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withOpacity(0.6),
                                                  fontSize: 13,
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () => Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                    const PrivacyPolicyScreen(),
                                                  ),
                                                ),
                                                child: const Text(
                                                  'Privacy Policy',
                                                  style: TextStyle(
                                                    color:
                                                    Color(0xFFF5C033),
                                                    fontSize: 13,
                                                    fontWeight:
                                                    FontWeight.w600,
                                                    decoration: TextDecoration
                                                        .underline,
                                                    decorationColor:
                                                    Color(0xFFF5C033),
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                ' and ',
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withOpacity(0.6),
                                                  fontSize: 13,
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () => Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                    const TermsScreen(),
                                                  ),
                                                ),
                                                child: const Text(
                                                  'Terms of Service',
                                                  style: TextStyle(
                                                    color:
                                                    Color(0xFFF5C033),
                                                    fontSize: 13,
                                                    fontWeight:
                                                    FontWeight.w600,
                                                    decoration: TextDecoration
                                                        .underline,
                                                    decorationColor:
                                                    Color(0xFFF5C033),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 28),

                                    // ── Create Account Button ────────────
                                    SizedBox(
                                      width: double.infinity,
                                      height: 52,
                                      child: ElevatedButton(
                                        onPressed:
                                        authVM.isLoading ? null : _signUp,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                          const Color(0xFF7b2fbe),
                                          foregroundColor: Colors.white,
                                          disabledBackgroundColor:
                                          const Color(0xFF7b2fbe)
                                              .withOpacity(0.5),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(14),
                                          ),
                                          elevation: 10,
                                        ),
                                        child: authVM.isLoading
                                            ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child:
                                          CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2.5,
                                          ),
                                        )
                                            : const Text(
                                          'Create Account',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight:
                                            FontWeight.w700,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 20),

                                    // ── Sign In link ─────────────────────
                                    Center(
                                      child: Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Already have an account? ',
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withOpacity(0.6),
                                              fontSize: 13,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () =>
                                                Navigator.pushReplacement(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                    const SignInScreen(),
                                                  ),
                                                ),
                                            child: const Text(
                                              'Sign In',
                                              style: TextStyle(
                                                color: Color(0xFFF5C033),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        ],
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
              ),
            ),
        ],
      ),
    );
  }
}

// ─── PARTICLE SYSTEM ──────────────────────────────────────────────────────────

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
    phase = random.nextDouble() * 2 * pi;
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
      final swayX = sin(progress * 2 * pi + p.phase) * 0.006;

      if (p.y < -0.05) {
        p.x = _random.nextDouble();
        p.y = 1.05;
        p.size = _random.nextDouble() * 3.5 + 1.2;
        p.speed = _random.nextDouble() * 0.18 + 0.06;
        p.opacity = _random.nextDouble() * 0.6 + 0.2;
      }

      final px = (p.x + swayX) * size.width;
      final py = p.y * size.height;
      final twinkle =
      (sin(progress * 2 * pi * 2 + p.phase) * 0.3 + 0.7)
          .clamp(0.0, 1.0);

      final paint = Paint()
        ..color = Color.lerp(
          const Color(0xFFFFD700),
          const Color(0xFFFFFFFF),
          sin(p.phase) * 0.5 + 0.5,
        )!.withOpacity(p.opacity * twinkle)
        ..maskFilter =
        MaskFilter.blur(BlurStyle.normal, p.size * 0.8);

      canvas.drawCircle(Offset(px, py), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}

// ─── GLASS TEXT FIELD ─────────────────────────────────────────────────────────

class _GlassTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _GlassTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
        TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
        prefixIcon: Icon(icon, color: Colors.white54, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white.withOpacity(0.07),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
          BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
          const BorderSide(color: Color(0xFFF5C033), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        errorStyle: const TextStyle(color: Colors.orangeAccent),
      ),
    );
  }
}

// ─── GLASS ROLE DROPDOWN ──────────────────────────────────────────────────────

class _GlassRoleDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;

  const _GlassRoleDropdown({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      dropdownColor: const Color(0xFF2a0845),
      style: const TextStyle(color: Colors.white, fontSize: 14),
      icon: const Icon(Icons.keyboard_arrow_down_rounded,
          color: Colors.white60, size: 20),
      decoration: InputDecoration(
        labelText: 'Role',
        labelStyle:
        TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
        prefixIcon: const Icon(Icons.badge_outlined,
            color: Colors.white54, size: 20),
        filled: true,
        fillColor: Colors.white.withOpacity(0.07),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
          BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
          const BorderSide(color: Color(0xFFF5C033), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
      items: const [
        DropdownMenuItem(
          value: 'cashier',
          child: Text('Cashier', style: TextStyle(color: Colors.white)),
        ),
        DropdownMenuItem(
          value: 'staff',
          child: Text('Staff', style: TextStyle(color: Colors.white)),
        ),
        DropdownMenuItem(
          value: 'manager',
          child: Text('Manager', style: TextStyle(color: Colors.white)),
        ),
        DropdownMenuItem(
          value: 'admin',
          child: Text('Admin', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}