import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'package:kairos_app/core/config/api_config.dart';
import 'package:kairos_app/core/theme/kairos_theme.dart';

/// Avatar estilo Instagram Story Ring con anillo multicapa en degradado,
/// encabezados HTTP explícitos, normalización automática de URL y respaldo
/// seguro en degradado oscuro sin errores `headers: null` en `NetworkImage`.
class KairosAvatar extends StatelessWidget {
  const KairosAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.memoryBytes,
    this.radius = 36,
    this.isVerified = false,
    this.isLoading = false,
    this.onEditTap,
  });

  final String name;
  final String? imageUrl;
  final Uint8List? memoryBytes;
  final double radius;
  final bool isVerified;
  final bool isLoading;
  final VoidCallback? onEditTap;

  static const Map<String, String> defaultImageHeaders = {
    'Accept': 'image/*',
  };

  String get _initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return 'K';
    }
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = ApiConfig.resolveMediaUrl(imageUrl);
    final innerDiameter = (radius - 4.0) * 2;
    final outerDiameter = radius * 2;

    final ringGradient = isVerified
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [KairosTheme.verifiedNeonMint, KairosTheme.pulseCyan],
          )
        : KairosTheme.instagramGradient;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: outerDiameter,
          height: outerDiameter,
          padding: const EdgeInsets.all(2.8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: ringGradient,
            boxShadow: [
              BoxShadow(
                color: (isVerified
                        ? KairosTheme.verifiedNeonMint
                        : KairosTheme.igMagenta)
                    .withValues(alpha: 0.36),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.all(2.4),
            decoration: const BoxDecoration(
              color: KairosTheme.obsidianBg,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: SizedBox(
                width: innerDiameter,
                height: innerDiameter,
                child: _buildInnerContent(resolvedUrl),
              ),
            ),
          ),
        ),
        if (isLoading)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: KairosTheme.obsidianBg.withValues(alpha: 0.65),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: KairosTheme.igAmber,
                  ),
                ),
              ),
            ),
          ),
        if (onEditTap != null)
          Positioned(
            right: -2,
            bottom: -2,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isLoading ? null : onEditTap,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: KairosTheme.instagramGradient,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: KairosTheme.obsidianBg,
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: KairosTheme.igMagenta.withValues(alpha: 0.45),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          )
        else if (isVerified)
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: KairosTheme.obsidianBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.verified_rounded,
                size: 21,
                color: KairosTheme.verifiedNeonMint,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInnerContent(String? resolvedUrl) {
    if (memoryBytes != null) {
      return Image.memory(
        memoryBytes!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildInitialsFallback(),
      );
    }

    if (resolvedUrl != null && resolvedUrl.isNotEmpty) {
      return Image.network(
        resolvedUrl,
        headers: defaultImageHeaders,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return Stack(
            fit: StackFit.expand,
            children: [
              _buildInitialsFallback(),
              Container(
                color: KairosTheme.obsidianBg.withValues(alpha: 0.45),
                child: const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: KairosTheme.igAmber,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        errorBuilder: (context, error, stackTrace) => _buildInitialsFallback(),
      );
    }

    return _buildInitialsFallback();
  }

  Widget _buildInitialsFallback() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2A1647),
            Color(0xFF4A1942),
            Color(0xFF1A203E),
          ],
        ),
      ),
      child: Center(
        child: Text(
          _initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: radius * 0.62,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }
}
