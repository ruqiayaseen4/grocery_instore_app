import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../widgets/common/custom_textfield.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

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
    _bgZoomAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _bgZoomController, curve: Curves.easeInOut),
    );

    _particleController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

    for (int i = 0; i < 55; i++) {
      _particles.add(_Particle(random: _random));
    }
  }

  @override
  void dispose() {
    _bgZoomController.dispose();
    _particleController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authVM = Provider.of<AuthViewModel>(context, listen: false);

    try {
      // Call the forgot password method from AuthViewModel
      final success = await authVM.forgotPassword(_emailController.text.trim());

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password reset link sent to your email'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context); // Return to sign in screen
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(authVM.errorMessage ?? 'Failed to send reset link'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardWidth = ResponsiveHelper.cardWidth(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Animated Background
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

          // Gradient Overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xDD1a0530), Color(0xBB2a0845), Color(0x991a0530)],
              ),
            ),
          ),

          // Particle Effect
          AnimatedBuilder(
            animation: _particleController,
            builder: (_, __) => CustomPaint(
              painter: _ParticlePainter(
                particles: _particles,
                progress: _particleController.value,
              ),
              size: Size.infinite,
            ),
          ),

          // Main Content
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo Container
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
                          color: const Color(0xFF9b30d9).withOpacity(0.55),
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

                  // Brand Text
                  Text(
                    'Bint-e-Yaseen',
                    style: AppTextStyles.heading1.copyWith(color: AppColors.accent),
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

                  // Glass Card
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
                          border: Border.all(
                            color: Colors.white.withOpacity(0.22),
                            width: 1.5,
                          ),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Forgot Password',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Enter your email and we will send you a reset link',
                                style: AppTextStyles.body2,
                              ),
                              const SizedBox(height: 28),

                              // Email Field
                              CustomTextField(
                                controller: _emailController,
                                label: 'Email Address',
                                icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your email';
                                  }
                                  if (!value.contains('@') || !value.contains('.')) {
                                    return 'Enter a valid email address';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 32),

                              // Send Reset Link Button
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _sendResetLink,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 2,
                                  ),
                                  child: _isLoading
                                      ? const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  )
                                      : const Text(
                                    'Send Reset Link',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Back to Sign In
                              Center(
                                child: TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                  ),
                                  child: const Text(
                                    'Back to Sign In',
                                    style: TextStyle(
                                      color: AppColors.accent,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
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

// ==================== Particle System Classes ====================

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

  void update() {
    y -= speed * 0.004;
  }

  double getSway(double progress) {
    return sin(progress * 2 * pi + phase) * 0.006;
  }

  double getTwinkle(double progress) {
    return (sin(progress * 4 * pi + phase) * 0.3 + 0.7).clamp(0.0, 1.0);
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final Random _random = Random(42);

  _ParticlePainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      particle.update();

      // Reset particle if it goes off screen
      if (particle.y < -0.05) {
        particle._reset(_random);
      }

      // Calculate position with sway effect
      final sway = particle.getSway(progress);
      final px = (particle.x + sway) * size.width;
      final py = particle.y * size.height;

      // Calculate twinkle effect
      final twinkle = particle.getTwinkle(progress);

      // Create paint with blur effect
      final paint = Paint()
        ..color = Colors.white.withOpacity(particle.opacity * twinkle)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, particle.size * 0.8);

      // Draw particle
      canvas.drawCircle(Offset(px, py), particle.size, paint);

      // Add extra glow for larger particles
      if (particle.size > 2.5) {
        final glowPaint = Paint()
          ..color = const Color(0xFF9b30d9).withOpacity(particle.opacity * twinkle * 0.4)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, particle.size * 1.2);
        canvas.drawCircle(Offset(px, py), particle.size * 0.8, glowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.particles != particles;
  }
}

// AppTextStyles (if not defined in your constants)
class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static const TextStyle body2 = TextStyle(
    fontSize: 14,
    color: Colors.white70,
  );
}