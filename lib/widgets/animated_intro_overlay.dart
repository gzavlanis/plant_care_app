// lib/widgets/animated_intro_overlay.dart
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class AnimatedIntroOverlay extends StatefulWidget {
  final Widget child;

  const AnimatedIntroOverlay({super.key, required this.child});

  @override
  State<AnimatedIntroOverlay> createState() => _AnimatedIntroOverlayState();
}

class _AnimatedIntroOverlayState extends State<AnimatedIntroOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _ringProgress;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _exitOpacity;
  late final Animation<double> _exitScale;

  bool _isFinished = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2900),
    );

    // 1. Ομόκεντρα βοτανικά τόξα που σχεδιάζονται περιμετρικά (0% -> 45%)
    _ringProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
    );

    // 2. Είσοδος Logo με απαλό elastic bounce (8% -> 42%)
    _logoScale = Tween<double>(begin: 0.68, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.08, 0.42, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.04, 0.28, curve: Curves.easeOut),
    );

    // 3. Ανάδυση τίτλου & υποτίτλου (24% -> 52%)
    _textOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.24, 0.50, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.24, 0.52, curve: Curves.easeOutCubic),
          ),
        );

    // 4. Ομαλή εξαφάνιση overlay και αποκάλυψη της εφαρμογής (80% -> 100%)
    _exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.80, 1.0, curve: Curves.easeInOut),
      ),
    );
    _exitScale = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.80, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Ξεκινάμε το animation αφού ζωγραφιστεί το 1ο καρέ στην οθόνη
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 120), () {
        if (!mounted) return;
        _controller.forward().whenComplete(() {
          if (mounted) {
            setState(() => _isFinished = true);
          }
        });
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isFinished) return widget.child;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final bgColor = isDark ? const Color(0xFF121614) : const Color(0xFFF6F8F5);

    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Opacity(
                  opacity: _exitOpacity.value,
                  child: Transform.scale(
                    scale: _exitScale.value,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0, -0.15),
                            radius: 1.1,
                            colors: isDark
                                ? [const Color(0xFF1B2B22), bgColor]
                                : [const Color(0xFFE8F5E9), bgColor],
                          ),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 170,
                                height: 170,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    CustomPaint(
                                      size: const Size(170, 170),
                                      painter: _BotanicalRingsPainter(
                                        progress: _ringProgress.value,
                                        primaryColor: primary,
                                        isDark: isDark,
                                      ),
                                    ),
                                    FadeTransition(
                                      opacity: _logoOpacity,
                                      child: ScaleTransition(
                                        scale: _logoScale,
                                        child: Container(
                                          width: 92,
                                          height: 92,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: primary.withValues(
                                                  alpha: isDark ? 0.35 : 0.22,
                                                ),
                                                blurRadius: 24,
                                                spreadRadius: 2,
                                                offset: const Offset(0, 8),
                                              ),
                                            ],
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                            child: Image.asset(
                                              'assets/images/app_logo.png',
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  Container(
                                                    color: const Color(
                                                      0xFF2E7D32,
                                                    ),
                                                    child: const Icon(
                                                      Icons.eco_rounded,
                                                      size: 48,
                                                      color: Colors.white,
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
                              const SizedBox(height: 18),
                              FadeTransition(
                                opacity: _textOpacity,
                                child: SlideTransition(
                                  position: _textSlide,
                                  child: Column(
                                    children: [
                                      Text(
                                        'Plant Tracker',
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.5,
                                          decoration: TextDecoration.none,
                                          color: isDark
                                              ? Colors.white
                                              : const Color(0xFF1B3A24),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Smart Botanical Care',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.6,
                                          decoration: TextDecoration.none,
                                          color: isDark
                                              ? Colors.green.shade300
                                              : const Color(0xFF388E3C),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _BotanicalRingsPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final bool isDark;

  _BotanicalRingsPainter({
    required this.progress,
    required this.primaryColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);

    final outerPaint = Paint()
      ..color = primaryColor.withValues(alpha: isDark ? 0.35 : 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 74),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      outerPaint,
    );

    final innerPaint = Paint()
      ..color = primaryColor.withValues(alpha: isDark ? 0.55 : 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 60),
      math.pi / 2,
      -1.5 * math.pi * progress,
      false,
      innerPaint,
    );

    final dotPaint = Paint()
      ..color = isDark ? Colors.lightGreenAccent.shade200 : primaryColor
      ..style = PaintingStyle.fill;

    final angle1 = -math.pi / 2 + (2 * math.pi * progress);
    final dot1 = Offset(
      center.dx + 74 * math.cos(angle1),
      center.dy + 74 * math.sin(angle1),
    );
    canvas.drawCircle(dot1, 3.5 * progress, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _BotanicalRingsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
