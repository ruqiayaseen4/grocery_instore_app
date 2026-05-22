import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
// ✅ FIXED: Added missing import
import '../../core/theme/app_theme.dart';
import '../../widgets/common/custom_textfield.dart';

// ... rest of your SignUpScreen code unchanged

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  late AnimationController _bgZoomController;
  late AnimationController _particleController;
  late Animation<double> _bgZoomAnim;

  final List<_Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _bgZoomController = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat(reverse: true);
    _bgZoomAnim = Tween<double>(begin: 1.0, end: 1.08).animate(CurvedAnimation(parent: _bgZoomController, curve: Curves.easeInOut));

    _particleController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

    for (int i = 0; i < 55; i++) {
      _particles.add(_Particle(random: _random));
    }
  }

  @override
  void dispose() {
    _bgZoomController.dispose();
    _particleController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Passwords do not match")));
      return;
    }

    setState(() => _isLoading = true);

    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    final success = await authVM.signUp(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (mounted) {
      if (success) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(authVM.errorMessage ?? 'Sign up failed')));
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardWidth = ResponsiveHelper.cardWidth(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _bgZoomAnim,
            builder: (_, __) => Transform.scale(
              scale: _bgZoomAnim.value,
              child: Image.asset('assets/images/splash_background.jpg', fit: BoxFit.cover),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xDD1a0530), Color(0xBB2a0845), Color(0x991a0530)],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _particleController,
            builder: (_, __) => CustomPaint(
              painter: _ParticlePainter(particles: _particles, progress: _particleController.value),
              size: Size.infinite,
            ),
          ),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 24, spreadRadius: 2),
                        BoxShadow(color: const Color(0xFF9b30d9).withOpacity(0.55), blurRadius: 36, spreadRadius: 6),
                      ],
                    ),
                    child: ClipOval(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.asset('assets/logo1.png', fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Bint-e-Yaseen', style: AppTextStyles.heading1.copyWith(color: AppColors.accent)),
                  const Text('GROCERY STORE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white60, letterSpacing: 5)),
                  const SizedBox(height: 32),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                      child: Container(
                        width: cardWidth,
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 36),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: Colors.white.withOpacity(0.22), width: 1.5),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Create Account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                              const SizedBox(height: 6),
                              Text('Join us and start shopping fresh!', style: AppTextStyles.body2),

                              const SizedBox(height: 28),

                              CustomTextField(controller: _nameController, label: 'Full Name', icon: Icons.person_outline),
                              const SizedBox(height: 16),

                              CustomTextField(controller: _emailController, label: 'Email Address', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                              const SizedBox(height: 16),

                              CustomTextField(controller: _passwordController, label: 'Password', icon: Icons.lock_outline, obscureText: _obscurePassword, suffixIcon: IconButton(icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white60), onPressed: () => setState(() => _obscurePassword = !_obscurePassword))),
                              const SizedBox(height: 16),

                              CustomTextField(controller: _confirmPasswordController, label: 'Confirm Password', icon: Icons.lock_outline, obscureText: _obscureConfirmPassword, suffixIcon: IconButton(icon: Icon(_obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white60), onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword))),

                              const SizedBox(height: 24),

                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _signUp,
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                                  child: _isLoading ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5) : const Text('Sign Up', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                ),
                              ),

                              const SizedBox(height: 20),

                              Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text("Already have an account? ", style: TextStyle(color: Colors.white60, fontSize: 13)),
                                    GestureDetector(
                                      onTap: () => Navigator.pushReplacementNamed(context, '/sign-in'),
                                      child: const Text('Sign In', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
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
        ],
      ),
    );
  }
}

// ==================== Particle System (Same as Sign In) ====================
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
      final twinkle = (sin(progress * 4 * 3.1416 + p.phase) * 0.3 + 0.7).clamp(0.0, 1.0);

      final paint = Paint()
        ..color = Colors.white.withOpacity(p.opacity * twinkle)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.size * 0.8);

      canvas.drawCircle(Offset(px, py), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}