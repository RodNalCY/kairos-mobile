import 'package:material_ui/material_ui.dart';

import 'package:kairos_app/core/theme/kairos_theme.dart';
import 'package:kairos_app/shared/widgets/kairos_ambient_scaffold.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return KairosAmbientScaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                gradient: KairosTheme.instagramGradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: KairosTheme.igMagenta.withValues(alpha: 0.48),
                    blurRadius: 32,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 42,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Kairos',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            ShaderMask(
              shaderCallback: (bounds) =>
                  KairosTheme.instagramGradient.createShader(bounds),
              child: const Text(
                'EL MOMENTO OPORTUNO',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 30),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: KairosTheme.igAmber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
