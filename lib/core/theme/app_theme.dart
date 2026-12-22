import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../widgets/app_dropdown.dart';
import 'app_tokens.dart';

/// ThemeData claro y oscuro. Si el usuario no eligió acento, el oscuro usa
/// amarillo y el claro usa azul.
abstract final class AppTheme {
  static ThemeData oscuro(Color? acento) =>
      _construir(AppTokens.oscuro(acento ?? AppColors.amarillo), Brightness.dark);

  static ThemeData claro(Color? acento) =>
      _construir(AppTokens.claro(acento ?? AppColors.azul), Brightness.light);

  static ThemeData _construir(AppTokens t, Brightness brillo) {
    final radio = BorderRadius.circular(AppSizes.radio);

    return ThemeData(
      useMaterial3: true,
      brightness: brillo,
      fontFamily: AppTokens.fuente,
      colorScheme: ColorScheme(
        brightness: brillo,
        primary: t.acento,
        onPrimary: t.sobreAcento,
        secondary: t.acento,
        onSecondary: t.sobreAcento,
        error: const Color(0xFFD64545),
        onError: AppColors.blanco,
        surface: t.fondo,
        onSurface: t.principal,
      ),
      scaffoldBackgroundColor: t.fondo,
      canvasColor: t.fondo,
      dividerColor: t.divisor,
      dividerTheme: DividerThemeData(color: t.divisor, thickness: 0.5),
      popupMenuTheme: PopupMenuThemeData(
        color: colorPanelDesplegable(brillo),
        surfaceTintColor: Colors.transparent,
        shadowColor: const Color(0x8C000000),
        elevation: 12,
        shape: RoundedRectangleBorder(borderRadius: radio),
        menuPadding: const EdgeInsets.all(8),
        position: PopupMenuPosition.under,
        textStyle: t.campo.copyWith(fontSize: 16),
      ),
      textTheme: TextTheme(
        headlineSmall: t.titulo,
        titleLarge: t.subtitulo,
        titleMedium: t.cardTitulo,
        titleSmall: t.campo.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
        bodyLarge: t.campo,
        bodyMedium: t.descripcion.copyWith(fontSize: 14),
        bodySmall: t.cardDetalle,
        labelLarge: t.accionPrincipal,
        labelMedium: t.cardDetalle,
        labelSmall: t.lugar,
      ),
      appBarTheme: AppBarTheme(
        toolbarHeight: kToolbarHeight + 2 * AppSizes.margenSuperiorBarra,
        actionsPadding: const EdgeInsets.only(right: 4),
        backgroundColor: t.fondo,
        foregroundColor: t.principal,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: t.titulo,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.campoFondo,
        hintStyle: t.placeholder,
        errorStyle: const TextStyle(fontFamily: AppTokens.fuente, fontSize: 12),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
        border: OutlineInputBorder(borderRadius: radio, borderSide: BorderSide.none),
        enabledBorder:
            OutlineInputBorder(borderRadius: radio, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: radio,
          borderSide: BorderSide(color: t.acento),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: t.acento,
        selectionHandleColor: t.acento,
      ),
      extensions: [t],
    );
  }
}
