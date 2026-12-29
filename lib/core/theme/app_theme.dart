import 'package:flutter/material.dart';

import 'paper_icons.dart';

abstract final class AppTheme {
  static const paper = Color(0xfffff7e7);
  static const ink = Color(0xff271e22);
  static const raspberry = Color(0xffb71e4b);
  static const yellow = Color(0xffffcb46);
  static const teal = Color(0xff08665e);
  static const mint = Color(0xffe2f2eb);
  static const plum = Color(0xff76516b);
  static const cream = Color(0xfffffdf7);

  static ThemeData light() => _paper(false);
  static ThemeData dark() => _paper(true);

  static ThemeData _paper(bool dark) {
    final background = dark ? ink : paper;
    final surface = dark ? const Color(0xff382c32) : cream;
    final text = dark ? paper : ink;
    final accent = dark ? const Color(0xffff97af) : raspberry;
    final muted = dark ? const Color(0xffdfbfd1) : plum;
    final green = dark ? const Color(0xff82e2d2) : teal;
    final panel = dark ? const Color(0xff193f3c) : mint;
    final scheme = ColorScheme.fromSeed(
      seedColor: teal,
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: green,
      onPrimary: dark ? ink : Colors.white,
      primaryContainer: panel,
      onPrimaryContainer: text,
      secondary: accent,
      onSecondary: dark ? ink : Colors.white,
      secondaryContainer: dark ? const Color(0xff613046) : const Color(0xffffe4e9),
      onSecondaryContainer: text,
      tertiary: dark ? yellow : plum,
      onTertiary: dark ? ink : Colors.white,
      tertiaryContainer: yellow,
      onTertiaryContainer: ink,
      error: accent,
      onError: dark ? ink : Colors.white,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
      surfaceContainerLowest: background,
      surfaceContainerLow: surface,
      surfaceContainer: surface,
      surfaceContainerHigh: panel,
      surfaceContainerHighest: panel,
      surfaceTint: Colors.transparent,
      outline: text,
      outlineVariant: muted,
      inverseSurface: text,
      onInverseSurface: background,
      inversePrimary: dark ? teal : mint,
    );
    final border = BorderSide(color: text, width: 2);
    final card = _PaperShape(side: border);
    final button = _PaperShape(side: border, borderRadius: BorderRadius.circular(11));
    final base = ThemeData(
      colorScheme: scheme,
      fontFamily: 'OpenSans',
      fontFamilyFallback: const ['OpenSansExtended'],
      scaffoldBackgroundColor: background,
    );
    TextStyle heading(double size) => TextStyle(
      fontFamily: 'Fraunces',
      fontFamilyFallback: const ['FrauncesExtended'],
      fontSize: size,
      height: 1.12,
      letterSpacing: -size * .04,
      fontWeight: FontWeight.w900,
      color: text,
    );
    final type = base.textTheme;
    final typography = type.copyWith(
      displayLarge: heading(48),
      displayMedium: heading(42),
      displaySmall: heading(36),
      headlineLarge: heading(32),
      headlineMedium: heading(28),
      headlineSmall: heading(26),
      titleLarge: type.titleLarge!.copyWith(fontSize: 19, fontWeight: FontWeight.w700),
      titleMedium: type.titleMedium!.copyWith(fontWeight: FontWeight.w700),
      bodyLarge: type.bodyLarge!.copyWith(fontSize: 17, height: 1.45),
      bodyMedium: type.bodyMedium!.copyWith(fontSize: 15, height: 1.45),
      labelLarge: type.labelLarge!.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
    );
    final input = OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: border);
    final action = FilledButton.styleFrom(
      shape: button,
      side: border,
      backgroundColor: yellow,
      foregroundColor: ink,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      textStyle: typography.labelLarge,
    );
    return base.copyWith(
      textTheme: typography,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        titleTextStyle: heading(24),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(bottom: border),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(PaperIcons.arrowLeft, size: 20),
        closeButtonIconBuilder: (_) => const Icon(PaperIcons.xmark, size: 20),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: const EdgeInsets.only(right: 4, bottom: 4),
        shape: card,
      ),
      dialogTheme: DialogThemeData(
        shape: card,
        elevation: 0,
        backgroundColor: surface,
        titleTextStyle: heading(25),
      ),
      popupMenuTheme: PopupMenuThemeData(color: surface, shape: card, elevation: 0),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: dark ? background : Colors.white,
        border: input,
        enabledBorder: input,
        focusedBorder: input.copyWith(borderSide: BorderSide(color: green, width: 3)),
        errorBorder: input.copyWith(borderSide: BorderSide(color: accent, width: 2)),
        focusedErrorBorder: input.copyWith(borderSide: BorderSide(color: accent, width: 3)),
        labelStyle: typography.bodyMedium!.copyWith(color: text, fontWeight: FontWeight.bold),
        prefixIconColor: green,
        suffixIconColor: green,
      ),
      filledButtonTheme: FilledButtonThemeData(style: action),
      elevatedButtonTheme: ElevatedButtonThemeData(style: action),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: action.copyWith(
          backgroundColor: WidgetStatePropertyAll(surface),
          foregroundColor: WidgetStatePropertyAll(green),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: button,
        backgroundColor: yellow,
        foregroundColor: ink,
        elevation: 0,
        highlightElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        elevation: 0,
        indicatorColor: panel,
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => typography.labelSmall!.copyWith(
            fontSize: 11,
            letterSpacing: 0,
            fontWeight: FontWeight.bold,
            color: states.contains(WidgetState.selected) ? accent : text,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: accent,
        unselectedLabelColor: text,
        indicatorColor: accent,
        labelStyle: typography.labelLarge,
      ),
      listTileTheme: ListTileThemeData(iconColor: green, titleTextStyle: typography.titleMedium),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: surface,
        headerBackgroundColor: panel,
        headerForegroundColor: text,
        shape: card,
      ),
    );
  }
}

/// Paint the hard offset shadow outside the shape, keeping Material ink effects.
class _PaperShape extends RoundedRectangleBorder {
  const _PaperShape({
    required super.side,
    super.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  @override
  _PaperShape copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      _PaperShape(side: side ?? this.side, borderRadius: borderRadius ?? this.borderRadius);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final path = getOuterPath(rect, textDirection: textDirection);
    final shadow = Path.combine(PathOperation.difference, path.shift(const Offset(3, 3)), path);
    canvas.drawPath(
      shadow,
      Paint()..color = side.color == AppTheme.ink ? AppTheme.ink : Colors.black,
    );
    super.paint(canvas, rect, textDirection: textDirection);
  }
}
