import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kairos_app/core/theme/kairos_theme.dart';
import 'package:kairos_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:kairos_app/shared/widgets/kairos_ambient_scaffold.dart';
import 'package:kairos_app/shared/widgets/kairos_primary_button.dart';
import 'package:kairos_app/shared/widgets/kairos_surface_card.dart';
import 'package:kairos_app/shared/widgets/kairos_vector_illustrations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    await ref.read(authViewModelProvider.notifier).login(
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);
    final theme = Theme.of(context);

    return KairosAmbientScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Escena vectorial Hero del MVP (Radar + Conexiones 1:1)
                  const KairosConnectionHeroArt(height: 205),
                  const SizedBox(height: 22),

                  // Marca y titular con acento degradado estilo Instagram
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        KairosTheme.instagramGradient.createShader(bounds),
                    child: const Text(
                      'CONEXIONES EN EL MOMENTO OPORTUNO',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Bienvenido a Kairos',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Conoce personas reales en tu mismo evento, café o campus sin exponer tu ubicación exacta.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: KairosTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tarjeta oscura con profundidad para credenciales
                  KairosSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (authState.errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3A1023),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFFF5A79).withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: Color(0xFFFF8FA3),
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    authState.errorMessage!,
                                    style: const TextStyle(
                                      color: Color(0xFFFFD0D8),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                        TextFormField(
                          key: const Key('login_email_field'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          style: const TextStyle(
                            color: KairosTheme.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Correo electrónico',
                            hintText: 'tu@correo.com',
                            prefixIcon: const Icon(
                              Icons.alternate_email_rounded,
                            ),
                            errorText: authState.firstErrorFor('email'),
                          ),
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) {
                              return 'Ingresa tu correo electrónico.';
                            }
                            if (!text.contains('@') || !text.contains('.')) {
                              return 'Ingresa un correo electrónico válido.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          key: const Key('login_password_field'),
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onFieldSubmitted: (_) => _submit(),
                          style: const TextStyle(
                            color: KairosTheme.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Contraseña',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            errorText: authState.firstErrorFor('password'),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Ingresa tu contraseña.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 22),
                        KairosPrimaryButton(
                          key: const Key('login_submit_button'),
                          label: 'Iniciar sesión',
                          icon: Icons.bolt_rounded,
                          isLoading: authState.isSubmitting,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Garantías del MVP con estética neón oscura
                  const Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _TrustPill(
                        icon: Icons.verified_user_outlined,
                        label: 'Selfie 1:1',
                        accent: KairosTheme.verifiedNeonMint,
                      ),
                      _TrustPill(
                        icon: Icons.radar_rounded,
                        label: 'Zona difusa',
                        accent: KairosTheme.pulseCyan,
                      ),
                      _TrustPill(
                        icon: Icons.lock_outline_rounded,
                        label: 'Redes privadas',
                        accent: KairosTheme.igAmber,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '¿Aún no tienes cuenta?',
                        style: theme.textTheme.bodyMedium,
                      ),
                      TextButton(
                        key: const Key('go_to_register_button'),
                        onPressed: authState.isSubmitting
                            ? null
                            : () {
                                ref
                                    .read(authViewModelProvider.notifier)
                                    .clearError();
                                context.go('/register');
                              },
                        child: const Text(
                          'Crear cuenta',
                          style: TextStyle(
                            color: KairosTheme.igAmber,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrustPill extends StatelessWidget {
  const _TrustPill({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: KairosTheme.midnightSurface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accent),
          const SizedBox(width: 5),
          Text(
            label,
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
