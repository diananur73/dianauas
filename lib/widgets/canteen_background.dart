import 'package:flutter/material.dart';
import 'dart:math' as math;

class CanteenBackground extends StatefulWidget {
  const CanteenBackground({super.key});

  @override
  State<CanteenBackground> createState() => _CanteenBackgroundState();
}

class _CanteenBackgroundState extends State<CanteenBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _BackgroundPainter(_controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  final double animValue;

  _BackgroundPainter(this.animValue);

  @override
  void paint(Canvas canvas, Size size) {
    // Warm abstract gradient background
    final bgPaint = Paint();
    final bgGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: const [
        Color(0xFFFFF7E6), // Light warm cream
        Color(0xFFFFEDD5), // Soft peach
        Color(0xFFFFDDBA), // Warm amber tint
      ],
    );
    bgPaint.shader = bgGradient.createShader(
      Rect.fromLTWH(0, 0, size.width, size.height),
    );
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Floating Abstract Shapes (representing food/plates/ingredients)
    final random = math.Random(42);
    for (int i = 0; i < 8; i++) {
      final x = random.nextDouble() * size.width;
      final yOffset = size.height * 0.1 * math.sin(animValue * 2 * math.pi + i);
      final y = random.nextDouble() * size.height + yOffset;
      
      final radius = 30.0 + random.nextDouble() * 80;
      
      final paint = Paint()
        ..color = [
          const Color(0xFFFF9F1C).withOpacity(0.15), // Deep orange
          const Color(0xFFFFBF69).withOpacity(0.15), // Light orange
          const Color(0xFFE76F51).withOpacity(0.1), // Terracotta
          const Color(0xFFF4A261).withOpacity(0.15), // Warm sandy orange
        ][i % 4]
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

      canvas.drawCircle(Offset(x, y), radius, paint);
    }

    // A large warm glow at the bottom to ground the layout
    final glowPaint = Paint()
      ..color = const Color(0xFFF25C05).withOpacity(0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 100);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height),
        width: size.width * 1.5,
        height: size.height * 0.8,
      ),
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) => old.animValue != animValue;
}
