import 'package:material_ui/material_ui.dart';

abstract final class KairosTheme {
  // Lienzo oscuro profundo (inspirado en Platzi / TikTok / YouTube / Instagram Dark)
  static const Color obsidianBg = Color(0xFF070913);
  static const Color midnightSurface = Color(0xFF111629);
  static const Color elevatedSurface = Color(0xFF171E36);
  static const Color inputSurface = Color(0xFF1D2542);

  // Paleta vibrante estilo Instagram Sunset + Acentos Neón MVP
  static const Color igPurple = Color(0xFF833AB4);
  static const Color igViolet = Color(0xFFC13584);
  static const Color igMagenta = Color(0xFFE1306C);
  static const Color igOrange = Color(0xFFF77737);
  static const Color igAmber = Color(0xFFFCAF45);

  // Acentos funcionales (Confianza 1:1 y Radar Activo estilo Platzi/TikTok)
  static const Color verifiedNeonMint = Color(0xFF10E896);
  static const Color pulseCyan = Color(0xFF00E5FF);

  // Tipografía y bordes sobre fondo profundo
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF8E9BB5);
  static const Color glassBorder = Color(0x22FFFFFF);
  static const Color glassBorderBright = Color(0x3DFFFFFF);

  // Compatibilidad semántica con referencias existentes
  static const Color primaryIndigo = igMagenta;
  static const Color accentCoral = igOrange;
  static const Color verifiedMint = verifiedNeonMint;
  static const Color inkDark = textPrimary;
  static const Color slateBody = textSecondary;
  static const Color slateMuted = textMuted;
  static const Color canvasBg = obsidianBg;
  static const Color inputFill = inputSurface;
  static const Color borderSubtle = glassBorder;

  /// Degradado insignia estilo Instagram (Púrpura → Magenta → Naranja → Ámbar)
  static const LinearGradient instagramGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      igPurple,
      igMagenta,
      igOrange,
      igAmber,
    ],
    stops: [0.0, 0.42, 0.78, 1.0],
  );

  /// Degradado principal para CTAs de alto impacto
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      igPurple,
      igMagenta,
      igOrange,
    ],
    stops: [0.0, 0.52, 1.0],
  );

  /// Degradado profundo con brillo púrpura/magenta para cabeceras Hero
  static const LinearGradient heroDarkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1F1137),
      Color(0xFF3B1245),
      Color(0xFF5A1846),
      Color(0xFF28194B),
    ],
  );

  static const LinearGradient opportunityRingGradient = instagramGradient;

  static const List<BoxShadow> deepCardShadows = [
    BoxShadow(
      color: Color(0x66000000),
      blurRadius: 28,
      offset: Offset(0, 14),
    ),
    BoxShadow(
      color: Color(0x1AE1306C),
      blurRadius: 32,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> softCardShadows = deepCardShadows;

  static ThemeData get dark {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: igMagenta,
      brightness: Brightness.dark,
      primary: igMagenta,
      secondary: igAmber,
      tertiary: pulseCyan,
      surface: midnightSurface,
      onSurface: textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: obsidianBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.9,
          height: 1.12,
        ),
        headlineSmall: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleSmall: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(
          color: textSecondary,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          color: textSecondary,
          height: 1.45,
        ),
        bodySmall: TextStyle(
          color: textMuted,
          height: 1.4,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: midnightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: glassBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputSurface,
        labelStyle: const TextStyle(
          color: textMuted,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: const TextStyle(
          color: igAmber,
          fontWeight: FontWeight.w700,
        ),
        hintStyle: TextStyle(
          color: textMuted.withValues(alpha: 0.65),
        ),
        prefixIconColor: textMuted,
        suffixIconColor: textMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: igMagenta, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFFF5A79), width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFFF5A79), width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          backgroundColor: igMagenta,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 46),
          foregroundColor: textPrimary,
          backgroundColor: elevatedSurface.withValues(alpha: 0.7),
          side: const BorderSide(color: glassBorderBright, width: 1.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: igAmber,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: inputSurface,
        selectedColor: igMagenta.withValues(alpha: 0.25),
        side: const BorderSide(color: glassBorder),
        labelStyle: const TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: elevatedSurface,
        contentTextStyle: const TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: glassBorderBright),
        ),
      ),
    );
  }

  /// Alias para que toda la app use por defecto la estética oscura inmersiva
  static ThemeData get light => dark;
}
