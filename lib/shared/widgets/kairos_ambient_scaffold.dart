import 'package:material_ui/material_ui.dart';

import 'package:kairos_app/core/theme/kairos_theme.dart';

class KairosAmbientScaffold extends StatelessWidget {
  const KairosAmbientScaffold({
    super.key,
    required this.body,
    this.appBar,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KairosTheme.obsidianBg,
      extendBodyBehindAppBar: appBar != null,
      appBar: appBar,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Base oscura profunda con ligero degradado vertical
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0C0E1D),
                  Color(0xFF070913),
                  Color(0xFF05060D),
                ],
              ),
            ),
          ),
          // Aurora superior derecha: Púrpura + Magenta Instagram
          Positioned(
            top: -130,
            right: -100,
            child: IgnorePointer(
              child: Container(
                width: 360,
                height: 360,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      KairosTheme.igMagenta.withValues(alpha: 0.28),
                      KairosTheme.igPurple.withValues(alpha: 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Aurora media izquierda: Naranja + Ámbar cálido
          Positioned(
            top: 90,
            left: -140,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      KairosTheme.igOrange.withValues(alpha: 0.20),
                      KairosTheme.igAmber.withValues(alpha: 0.07),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Aurora inferior sutil: Cyan/Púrpura de profundidad (estilo Platzi/TikTok)
          Positioned(
            bottom: -140,
            right: -80,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      KairosTheme.igPurple.withValues(alpha: 0.22),
                      KairosTheme.pulseCyan.withValues(alpha: 0.06),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Malla vectorial sutil de puntos para dar textura y profundidad premium
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SubtleDotGridPainter(),
              ),
            ),
          ),
          SafeArea(child: body),
        ],
      ),
    );
  }
}

class _SubtleDotGridPainter extends CustomPainter {
  const _SubtleDotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..style = PaintingStyle.fill;

    const spacing = 28.0;
    for (double x = 14; x < size.width; x += spacing) {
      for (double y = 14; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
