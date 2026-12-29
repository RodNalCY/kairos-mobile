import 'package:material_ui/material_ui.dart';

import 'package:kairos_app/core/theme/kairos_theme.dart';

class KairosSurfaceCard extends StatelessWidget {
  const KairosSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.borderRadius = 24,
    this.gradient,
    this.borderColor,
    this.highlightTopEdge = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Gradient? gradient;
  final Color? borderColor;
  final bool highlightTopEdge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient ??
            const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xE8161C33),
                Color(0xF2101426),
              ],
            ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ??
              (highlightTopEdge
                  ? KairosTheme.glassBorderBright
                  : KairosTheme.glassBorder),
          width: 1.1,
        ),
        boxShadow: KairosTheme.deepCardShadows,
      ),
      child: child,
    );
  }
}
