import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kairos_app/core/theme/kairos_theme.dart';
import 'package:kairos_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:kairos_app/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:kairos_app/shared/models/kairos_user.dart';
import 'package:kairos_app/shared/widgets/kairos_ambient_scaffold.dart';
import 'package:kairos_app/shared/widgets/kairos_avatar.dart';
import 'package:kairos_app/shared/widgets/kairos_primary_button.dart';
import 'package:kairos_app/shared/widgets/kairos_surface_card.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({
    super.key,
    this.isEditing = false,
  });

  final bool isEditing;

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  static const List<String> _suggestedInterests = [
    'Café',
    'Conciertos',
    'Tecnología',
    'Gimnasio',
    'Cine y Series',
    'Libros',
    'Arte y Diseño',
    'Videojuegos',
    'Fotografía',
    'Idiomas',
    'Viajes',
    'Emprendimiento',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _customInterestController = TextEditingController();
  final _instagramController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _imagePicker = ImagePicker();

  KairosIntent? _selectedIntent;
  final List<String> _selectedInterests = [];
  Uint8List? _localAvatarPreview;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = ref.read(authViewModelProvider).user;
      if (user != null) {
        _nameController.text = user.name;
        _bioController.text = user.bio ?? '';
        _selectedIntent = user.intent ?? KairosIntent.amistad;
        _selectedInterests
          ..clear()
          ..addAll(user.interests);
        _instagramController.text = user.socialLinks.instagram ?? '';
        _whatsappController.text = user.socialLinks.whatsapp ?? '';
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _customInterestController.dispose();
    _instagramController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar(ImageSource source) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 85,
    );
    if (picked == null) {
      return;
    }
    final bytes = await picked.readAsBytes();
    setState(() {
      _localAvatarPreview = bytes;
    });
    await ref.read(profileViewModelProvider.notifier).uploadAvatar(
          bytes: bytes,
          filename: picked.name.isNotEmpty ? picked.name : 'avatar.jpg',
        );
  }

  void _showAvatarSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: KairosTheme.midnightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        side: BorderSide(color: KairosTheme.glassBorderBright),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: KairosTheme.glassBorderBright,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Actualizar foto principal',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: KairosTheme.igPurple.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.photo_library_outlined,
                      color: KairosTheme.igAmber,
                    ),
                  ),
                  title: const Text(
                    'Elegir de la galería',
                    style: TextStyle(
                      color: KairosTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickAvatar(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: KairosTheme.igMagenta.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.photo_camera_outlined,
                      color: KairosTheme.igOrange,
                    ),
                  ),
                  title: const Text(
                    'Tomar una foto ahora',
                    style: TextStyle(
                      color: KairosTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickAvatar(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _toggleInterest(String interest) {
    final existingIndex = _selectedInterests.indexWhere(
      (item) => item.toLowerCase() == interest.toLowerCase(),
    );
    setState(() {
      if (existingIndex >= 0) {
        _selectedInterests.removeAt(existingIndex);
      } else if (_selectedInterests.length < 10) {
        _selectedInterests.add(interest);
      }
    });
  }

  void _addCustomInterest() {
    final value = _customInterestController.text.trim();
    if (value.length < 2 || _selectedInterests.length >= 10) {
      return;
    }
    final alreadyAdded = _selectedInterests.any(
      (item) => item.toLowerCase() == value.toLowerCase(),
    );
    if (!alreadyAdded) {
      setState(() {
        _selectedInterests.add(value);
      });
    }
    _customInterestController.clear();
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_selectedIntent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona tu intención principal.')),
      );
      return;
    }
    if (_selectedInterests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Elige al menos 1 interés para facilitar rompehielos.'),
        ),
      );
      return;
    }

    final ok = await ref.read(profileViewModelProvider.notifier).saveProfile(
          name: _nameController.text,
          bio: _bioController.text,
          intent: _selectedIntent!,
          interests: List<String>.unmodifiable(_selectedInterests),
          socialLinks: SocialLinks(
            instagram: _instagramController.text,
            whatsapp: _whatsappController.text,
          ),
        );

    if (ok && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authViewModelProvider).user;
    final formState = ref.watch(profileViewModelProvider);
    final theme = Theme.of(context);

    return KairosAmbientScaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Editar mi perfil' : 'Configura tu perfil',
        ),
        leading: widget.isEditing
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.go('/home'),
              )
            : null,
        actions: [
          if (!widget.isEditing)
            TextButton.icon(
              onPressed: () =>
                  ref.read(authViewModelProvider.notifier).logout(),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Salir'),
            ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!widget.isEditing) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 5,
                            decoration: BoxDecoration(
                              gradient: KairosTheme.instagramGradient,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            height: 5,
                            decoration: BoxDecoration(
                              gradient: KairosTheme.instagramGradient,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              KairosTheme.igPurple.withValues(alpha: 0.35),
                              KairosTheme.igMagenta.withValues(alpha: 0.25),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: KairosTheme.igMagenta.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                        child: const Text(
                          'PASO 2 DE 2 · TU ESENCIA',
                          style: TextStyle(
                            color: KairosTheme.igAmber,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (formState.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3A1023),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFFF5A79).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        formState.errorMessage!,
                        style: const TextStyle(
                          color: Color(0xFFFFD0D8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (formState.successMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0C2D25),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: KairosTheme.verifiedNeonMint.withValues(
                            alpha: 0.45,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: KairosTheme.verifiedNeonMint,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              formState.successMessage!,
                              style: const TextStyle(
                                color: Color(0xFFA7F3D0),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 1. Hero Avatar Card con anillo Instagram
                  KairosSurfaceCard(
                    gradient: KairosTheme.heroDarkGradient,
                    borderColor: KairosTheme.igMagenta.withValues(alpha: 0.35),
                    child: Column(
                      children: [
                        KairosAvatar(
                          name: _nameController.text.isNotEmpty
                              ? _nameController.text
                              : (user?.name ?? 'K'),
                          imageUrl: user?.avatarUrl,
                          memoryBytes: _localAvatarPreview,
                          radius: 50,
                          isVerified: user?.isVerified ?? false,
                          isLoading: formState.isUploadingAvatar,
                          onEditTap: _showAvatarSourceSheet,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Tu foto principal',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Se validará 1:1 con tu selfie en vivo para confirmar que eres una persona real.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: formState.isUploadingAvatar
                                  ? null
                                  : () => _pickAvatar(ImageSource.gallery),
                              icon: const Icon(
                                Icons.photo_library_outlined,
                                size: 18,
                                color: KairosTheme.igAmber,
                              ),
                              label: const Text('Galería'),
                            ),
                            OutlinedButton.icon(
                              onPressed: formState.isUploadingAvatar
                                  ? null
                                  : () => _pickAvatar(ImageSource.camera),
                              icon: const Icon(
                                Icons.photo_camera_outlined,
                                size: 18,
                                color: KairosTheme.igOrange,
                              ),
                              label: const Text('Cámara'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2. Identidad y Bio
                  KairosSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Sobre ti',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const Key('profile_name_field'),
                          controller: _nameController,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(
                            color: KairosTheme.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Nombre visible',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                          validator: (value) {
                            if ((value?.trim().length ?? 0) < 2) {
                              return 'Ingresa al menos 2 caracteres.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const Key('profile_bio_field'),
                          controller: _bioController,
                          maxLines: 2,
                          maxLength: 220,
                          style: const TextStyle(
                            color: KairosTheme.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Contexto o bio breve (opcional)',
                            hintText:
                                'Ej. Fan del café de especialidad y conciertos indie...',
                            prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Intención del momento (Bento cards oscuras con borde degradado)
                  KairosSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '¿Qué tipo de conexión buscas?',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Alinea expectativas antes de romper el hielo.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        ...KairosIntent.values.map((intent) {
                          final isSelected = _selectedIntent == intent;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InkWell(
                              key: Key('intent_card_${intent.apiValue}'),
                              borderRadius: BorderRadius.circular(18),
                              onTap: () {
                                setState(() {
                                  _selectedIntent = intent;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  gradient: isSelected
                                      ? LinearGradient(
                                          colors: [
                                            KairosTheme.igPurple.withValues(
                                              alpha: 0.34,
                                            ),
                                            KairosTheme.igMagenta.withValues(
                                              alpha: 0.24,
                                            ),
                                          ],
                                        )
                                      : null,
                                  color: isSelected
                                      ? null
                                      : KairosTheme.inputSurface,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: isSelected
                                        ? KairosTheme.igMagenta
                                        : KairosTheme.glassBorder,
                                    width: isSelected ? 1.8 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        gradient: isSelected
                                            ? KairosTheme.instagramGradient
                                            : null,
                                        color: isSelected
                                            ? null
                                            : KairosTheme.midnightSurface,
                                        borderRadius: BorderRadius.circular(13),
                                      ),
                                      child: Icon(
                                        intent.icon,
                                        size: 21,
                                        color: isSelected
                                            ? Colors.white
                                            : KairosTheme.textMuted,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            intent.label,
                                            style: theme.textTheme.titleSmall,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            intent.subtitle,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons
                                                .radio_button_unchecked_rounded,
                                      color: isSelected
                                          ? KairosTheme.igAmber
                                          : KairosTheme.glassBorderBright,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. Intereses rompehielos
                  KairosSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                'Intereses rompehielos',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                gradient: KairosTheme.brandGradient,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${_selectedInterests.length}/10',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ayudan a iniciar conversación sin incomodidad.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ...{
                              ..._suggestedInterests,
                              ..._selectedInterests,
                            }.map((interest) {
                              final selected = _selectedInterests.any(
                                (e) =>
                                    e.toLowerCase() == interest.toLowerCase(),
                              );
                              return FilterChip(
                                key: Key('interest_chip_$interest'),
                                label: Text(interest),
                                selected: selected,
                                backgroundColor: KairosTheme.inputSurface,
                                selectedColor: KairosTheme.igMagenta.withValues(
                                  alpha: 0.30,
                                ),
                                checkmarkColor: KairosTheme.igAmber,
                                side: BorderSide(
                                  color: selected
                                      ? KairosTheme.igMagenta
                                      : KairosTheme.glassBorder,
                                  width: selected ? 1.5 : 1.0,
                                ),
                                labelStyle: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : KairosTheme.textSecondary,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                                onSelected: (_) => _toggleInterest(interest),
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _customInterestController,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _addCustomInterest(),
                                style: const TextStyle(
                                  color: KairosTheme.textPrimary,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Agregar otro interés...',
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            FilledButton(
                              onPressed: _addCustomInterest,
                              child: const Text('Añadir'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 5. Redes privadas bajo consentimiento
                  KairosSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: KairosTheme.verifiedNeonMint.withValues(
                                  alpha: 0.16,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.lock_outline_rounded,
                                color: KairosTheme.verifiedNeonMint,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Redes bajo doble consentimiento (opcional)',
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Nadie puede verlas en tu perfil público. Solo se envían cuando tú pulsas compartir dentro de una conexión aceptada.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const Key('profile_instagram_field'),
                          controller: _instagramController,
                          style: const TextStyle(
                            color: KairosTheme.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Instagram',
                            hintText: '@usuario',
                            prefixIcon: Icon(Icons.alternate_email_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('profile_whatsapp_field'),
                          controller: _whatsappController,
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(
                            color: KairosTheme.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'WhatsApp / Teléfono',
                            hintText: '+51 999 888 777',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  KairosPrimaryButton(
                    key: const Key('profile_save_button'),
                    label: widget.isEditing
                        ? 'Guardar cambios'
                        : 'Guardar y entrar a Kairos',
                    isLoading: formState.isSaving,
                    icon: Icons.bolt_rounded,
                    onPressed: _saveProfile,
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
