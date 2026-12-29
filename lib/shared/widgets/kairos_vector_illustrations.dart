import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:kairos_app/core/theme/kairos_theme.dart';

/// Escena vectorial principal del MVP de Kairos para Login y Onboarding:
/// Representa el radar de zona difusa (Geohash), arcos luminosos de conexión
/// en el momento oportuno y nodos de personas reales verificadas 1:1.
class KairosConnectionHeroArt extends StatelessWidget {
  const KairosConnectionHeroArt({
    super.key,
    this.height = 215,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.88, end: 1.0),
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1C1036),
              Color(0xFF2D1242),
              Color(0xFF141B36),
            ],
          ),
          border: Border.all(
            color: KairosTheme.igMagenta.withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: KairosTheme.igMagenta.withValues(alpha: 0.24),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Ilustración vectorial de ondas de radar, arcos Bezier y destellos
            const CustomPaint(
              painter: _KairosConstellationPainter(),
            ),

            // Nodo central Kairos (Momento Oportuno)
            Center(
              child: Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: KairosTheme.instagramGradient,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 2.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: KairosTheme.igMagenta.withValues(alpha: 0.6),
                      blurRadius: 24,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 31,
                ),
              ),
            ),

            // Avatar vectorial superior izquierdo (Persona cercana verificada)
            const Positioned(
              top: 22,
              left: 22,
              child: _VectorPersonNode(
                initials: 'VR',
                tag: '☕ Café · Cerca',
                accentColor: KairosTheme.igAmber,
                verified: true,
              ),
            ),

            // Avatar vectorial superior derecho (Mismo evento)
            const Positioned(
              top: 20,
              right: 20,
              child: _VectorPersonNode(
                initials: 'MC',
                tag: '🎵 Concierto',
                accentColor: KairosTheme.igMagenta,
                verified: true,
              ),
            ),

            // Píldora inferior izquierda: Selfie 1:1 Verificada
            Positioned(
              bottom: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: KairosTheme.obsidianBg.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: KairosTheme.verifiedNeonMint.withValues(alpha: 0.55),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 14,
                      color: KairosTheme.verifiedNeonMint,
                    ),
                    SizedBox(width: 5),
                    Text(
                      '100% Reales · 1:1',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Píldora inferior derecha: Modo Activo Difuso
            Positioned(
              bottom: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: KairosTheme.obsidianBg.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: KairosTheme.pulseCyan.withValues(alpha: 0.5),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.radar_rounded,
                      size: 14,
                      color: KairosTheme.pulseCyan,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Modo Activo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VectorPersonNode extends StatelessWidget {
  const _VectorPersonNode({
    required this.initials,
    required this.tag,
    required this.accentColor,
    required this.verified,
  });

  final String initials;
  final String tag;
  final Color accentColor;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: KairosTheme.instagramGradient,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: KairosTheme.midnightSurface,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 7),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: KairosTheme.obsidianBg.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: accentColor.withValues(alpha: 0.45)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tag,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (verified) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.check_circle_rounded,
                  size: 12,
                  color: KairosTheme.verifiedNeonMint,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _KairosConstellationPainter extends CustomPainter {
  const _KairosConstellationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 1. Halo radial cálido tipo Instagram detrás del núcleo
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          KairosTheme.igMagenta.withValues(alpha: 0.40),
          KairosTheme.igOrange.withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.height * 0.6));
    canvas.drawCircle(center, size.height * 0.6, glowPaint);

    // 2. Anillos concéntricos de proximidad difusa (Geohash rings)
    for (final factor in [0.28, 0.46, 0.66]) {
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.11);
      canvas.drawCircle(center, size.height * factor, ringPaint);
    }

    // 3. Barrido de radar sutil en degradado cian/magenta
    final sweepRect = Rect.fromCircle(center: center, radius: size.height * 0.62);
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 3,
        endAngle: math.pi / 2,
        colors: [
          Colors.transparent,
          KairosTheme.igAmber.withValues(alpha: 0.14),
          KairosTheme.igMagenta.withValues(alpha: 0.22),
          Colors.transparent,
        ],
      ).createShader(sweepRect);
    canvas.drawArc(sweepRect, -math.pi / 3, math.pi * 0.75, true, sweepPaint);

    // 4. Arcos vectoriales curvos conectando nodos cercanos al centro
    final arcShader = const LinearGradient(
      colors: [
        KairosTheme.igAmber,
        KairosTheme.igMagenta,
        KairosTheme.pulseCyan,
      ],
    ).createShader(Offset.zero & size);

    final connectionPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..shader = arcShader;

    final leftNode = Offset(42, 42);
    final leftPath = Path()
      ..moveTo(leftNode.dx, leftNode.dy)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.58,
        center.dx,
        center.dy,
      );
    canvas.drawPath(leftPath, connectionPaint);

    final rightNode = Offset(size.width - 52, 40);
    final rightPath = Path()
      ..moveTo(rightNode.dx, rightNode.dy)
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height * 0.56,
        center.dx,
        center.dy,
      );
    canvas.drawPath(rightPath, connectionPaint);

    // 5. Partículas/estrellas luminosas decorativas
    final starPaint = Paint()..style = PaintingStyle.fill;
    final sparks = < (Offset, double, Color) >[
      (Offset(size.width * 0.22, size.height * 0.68), 3.0, KairosTheme.igAmber),
      (Offset(size.width * 0.78, size.height * 0.66), 3.4, KairosTheme.pulseCyan),
      (Offset(size.width * 0.63, size.height * 0.24), 2.5, KairosTheme.verifiedNeonMint),
      (Offset(size.width * 0.36, size.height * 0.25), 2.5, KairosTheme.igOrange),
    ];

    for (final (pos, radius, color) in sparks) {
      starPaint.color = color.withValues(alpha: 0.9);
      canvas.drawCircle(pos, radius, starPaint);
      starPaint.color = color.withValues(alpha: 0.25);
      canvas.drawCircle(pos, radius * 2.6, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Gráfico vectorial compacto de radar para la tarjeta de Modo Activo en Home.
class KairosRadarBadgeVector extends StatelessWidget {
  const KairosRadarBadgeVector({
    super.key,
    required this.isActiveOrReady,
  });

  final bool isActiveOrReady;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 54,
      height: 54,
      child: CustomPaint(
        painter: _MiniRadarPainter(isActiveOrReady: isActiveOrReady),
        child: Center(
          child: Icon(
            Icons.radar_rounded,
            size: 24,
            color: isActiveOrReady
                ? KairosTheme.verifiedNeonMint
                : KairosTheme.igAmber,
          ),
        ),
      ),
    );
  }
}

class _MiniRadarPainter extends CustomPainter {
  const _MiniRadarPainter({required this.isActiveOrReady});

  final bool isActiveOrReady;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseColor = isActiveOrReady
        ? KairosTheme.verifiedNeonMint
        : KairosTheme.igMagenta;

    final fillPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          baseColor.withValues(alpha: 0.30),
          baseColor.withValues(alpha: 0.06),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.width / 2));
    canvas.drawCircle(center, size.width / 2, fillPaint);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = baseColor.withValues(alpha: 0.45);
    canvas.drawCircle(center, size.width * 0.48, ringPaint);
    canvas.drawCircle(center, size.width * 0.32, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _MiniRadarPainter oldDelegate) =>
      oldDelegate.isActiveOrReady != isActiveOrReady;
}
