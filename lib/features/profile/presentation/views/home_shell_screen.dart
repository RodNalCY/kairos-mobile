import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kairos_app/core/theme/kairos_theme.dart';
import 'package:kairos_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:kairos_app/shared/widgets/kairos_ambient_scaffold.dart';
import 'package:kairos_app/shared/widgets/kairos_avatar.dart';
import 'package:kairos_app/shared/widgets/kairos_surface_card.dart';
import 'package:kairos_app/shared/widgets/kairos_vector_illustrations.dart';

class HomeShellScreen extends ConsumerWidget {
  const HomeShellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authViewModelProvider);
    final user = authState.user;
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return KairosAmbientScaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: KairosTheme.instagramGradient,
                borderRadius: BorderRadius.circular(11),
                boxShadow: [
                  BoxShadow(
                    color: KairosTheme.igMagenta.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Kairos'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Editar perfil',
            onPressed: () => context.go('/profile/edit'),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            key: const Key('home_logout_button'),
            tooltip: 'Cerrar sesión',
            onPressed: () =>
                ref.read(authViewModelProvider.notifier).logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Hero Profile Card con profundidad oscura y banner Instagram Sunset
                Container(
                  decoration: BoxDecoration(
                    color: KairosTheme.midnightSurface,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: KairosTheme.glassBorderBright),
                    boxShadow: KairosTheme.deepCardShadows,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                        decoration: const BoxDecoration(
                          gradient: KairosTheme.heroDarkGradient,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            KairosAvatar(
                              name: user.name,
                              imageUrl: user.avatarUrl,
                              radius: 38,
                              isVerified: user.isVerified,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        user.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: user.isVerified
                                              ? KairosTheme.verifiedNeonMint
                                                    .withValues(alpha: 0.2)
                                              : KairosTheme.igAmber.withValues(
                                                  alpha: 0.18,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: user.isVerified
                                                ? KairosTheme.verifiedNeonMint
                                                : KairosTheme.igAmber
                                                      .withValues(alpha: 0.6),
                                          ),
                                        ),
                                        child: Text(
                                          user.isVerified
                                              ? 'Verificado 1:1'
                                              : 'Sin verificar',
                                          style: TextStyle(
                                            color: user.isVerified
                                                ? KairosTheme.verifiedNeonMint
                                                : KairosTheme.igAmber,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user.email,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.72,
                                      ),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (user.bio != null && user.bio!.isNotEmpty) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: KairosTheme.elevatedSurface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: KairosTheme.glassBorder,
                                  ),
                                ),
                                child: Text(
                                  '"${user.bio!}"',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: KairosTheme.textPrimary,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (user.intent != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          KairosTheme.igPurple.withValues(
                                            alpha: 0.35,
                                          ),
                                          KairosTheme.igMagenta.withValues(
                                            alpha: 0.28,
                                          ),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: KairosTheme.igMagenta.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          user.intent!.icon,
                                          size: 16,
                                          color: KairosTheme.igAmber,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          user.intent!.label,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: KairosTheme.verifiedNeonMint
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: KairosTheme.verifiedNeonMint
                                          .withValues(alpha: 0.38),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.lock_outline_rounded,
                                        size: 15,
                                        color: KairosTheme.verifiedNeonMint,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        user.socialLinks.hasAny
                                            ? 'Redes protegidas'
                                            : 'Sin redes vinculadas',
                                        style: const TextStyle(
                                          color: KairosTheme.verifiedNeonMint,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (user.interests.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: user.interests
                                    .map(
                                      (item) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: KairosTheme.inputSurface,
                                          borderRadius: BorderRadius.circular(
                                            11,
                                          ),
                                          border: Border.all(
                                            color: KairosTheme.glassBorder,
                                          ),
                                        ),
                                        child: RichText(
                                          text: TextSpan(
                                            children: [
                                              const TextSpan(
                                                text: '# ',
                                                style: TextStyle(
                                                  color: KairosTheme.igAmber,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 12.5,
                                                ),
                                              ),
                                              TextSpan(
                                                text: item,
                                                style: const TextStyle(
                                                  color:
                                                      KairosTheme.textPrimary,
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Control de Modo Activo con radar vectorial
                KairosSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          KairosRadarBadgeVector(
                            isActiveOrReady: user.isVerified,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Modo Activo (Zona difusa)',
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  user.isVerified
                                      ? 'Listo para activar disponibilidad temporal.'
                                      : 'Requiere validación facial 1:1 para encenderse.',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            key: const Key('active_mode_switch'),
                            value: false,
                            onChanged: user.isVerified ? (_) {} : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _FeatureMiniBadge(
                            icon: Icons.location_off_outlined,
                            text: 'Sin pin exacto',
                            accent: KairosTheme.pulseCyan,
                          ),
                          _FeatureMiniBadge(
                            icon: Icons.timer_outlined,
                            text: 'Auto-apagado 1–2 h',
                            accent: KairosTheme.igAmber,
                          ),
                          _FeatureMiniBadge(
                            icon: Icons.visibility_off_outlined,
                            text: 'Invisible en 1 toque',
                            accent: KairosTheme.igMagenta,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Puerta de Confianza (Progreso estilo Platzi)
                KairosSurfaceCard(
                  borderColor: user.isVerified
                      ? KairosTheme.verifiedNeonMint.withValues(alpha: 0.45)
                      : KairosTheme.igMagenta.withValues(alpha: 0.45),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: user.isVerified
                                  ? null
                                  : KairosTheme.brandGradient,
                              color: user.isVerified
                                  ? KairosTheme.verifiedNeonMint.withValues(
                                      alpha: 0.18,
                                    )
                                  : null,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              user.isVerified
                                  ? Icons.verified_user_rounded
                                  : Icons.face_retouching_natural_rounded,
                              color: user.isVerified
                                  ? KairosTheme.verifiedNeonMint
                                  : Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              user.isVerified
                                  ? 'Identidad verificada'
                                  : 'Puerta de Confianza pendiente',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        user.isVerified
                            ? 'Tu selfie en vivo coincidió 1:1 con tu foto principal. Ningún dato biométrico quedó almacenado.'
                            : 'El 91.7 % de usuarios exige perfiles reales verificados. Completa la prueba de vida con selfie 1:1 (Fase 2) para habilitar el Modo Activo.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: KairosTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const _StepRow(
                        title: 'Cuenta y sesión segura (Sanctum)',
                        isDone: true,
                      ),
                      const SizedBox(height: 9),
                      const _StepRow(
                        title: 'Esencia, intención e intereses listos',
                        isDone: true,
                      ),
                      const SizedBox(height: 9),
                      _StepRow(
                        title: 'Prueba de vida y comparación facial 1:1',
                        isDone: user.isVerified,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureMiniBadge extends StatelessWidget {
  const _FeatureMiniBadge({
    required this.icon,
    required this.text,
    required this.accent,
  });

  final IconData icon;
  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: KairosTheme.inputSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accent),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: KairosTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.title,
    required this.isDone,
  });

  final String title;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          isDone ? Icons.check_circle_rounded : Icons.timelapse_rounded,
          size: 18,
          color: isDone ? KairosTheme.verifiedNeonMint : KairosTheme.igAmber,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDone ? KairosTheme.textPrimary : KairosTheme.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}
