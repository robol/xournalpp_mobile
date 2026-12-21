import 'package:material_ui/material_ui.dart';

const Color kPrimaryColor = Colors.lightBlue;
const Color kPrimaryColorAccent = Colors.deepPurpleAccent;
const Color kSecondaryColor = Colors.pink;
const Color kSecondaryColorAccent = Colors.pinkAccent;
final Color? kDarkColor = Colors.blueGrey[900];
const Color kLightColor = Colors.white;

const double kFontSizeDivision = 1.6;

const double kHugeFontSize = 72 / kFontSizeDivision;
const double kLargeFontSize = 28 / kFontSizeDivision;
const double kBodyFontSize = 24 / kFontSizeDivision;
const double kEmphasisFontSize = 25.2 / kFontSizeDivision;

const TextStyle kHugeFont = TextStyle(
  fontFamily: 'Open Sans',
  fontWeight: FontWeight.w800,
  color: kLightColor,
  height: 1.4,
  fontSize: kHugeFontSize,
);
final TextStyle kLargeFont = TextStyle(
  fontFamily: 'Open Sans',
  fontSize: kLargeFontSize,
  color: kLightColor,
  height: 1.4,
);
const TextStyle kBodyFont = TextStyle(
  fontFamily: 'Open Sans',
  fontWeight: FontWeight.w300,
  height: 1.4,
  fontSize: kBodyFontSize,
);
const TextStyle kEmphasisFont = TextStyle(
  fontFamily: 'Glacial Indifference',
  fontSize: kEmphasisFontSize,
  height: 1.22,
  letterSpacing: 1.8,
);

final kTextTheme = TextTheme(
  displayLarge: kHugeFont,
  displayMedium: kHugeFont,
  headlineMedium: kLargeFont
      .copyWith(color: kLightColor)
      .copyWith(fontSize: kLargeFontSize * kFontSizeDivision),
  headlineSmall: kLargeFont.copyWith(color: kLightColor),
  titleLarge: kLargeFont.copyWith(color: kLightColor),
  titleMedium: kLargeFont.copyWith(color: kLightColor),
  bodyLarge: kBodyFont,
  bodyMedium: kBodyFont,
  bodySmall: kBodyFont.copyWith(color: const Color(0xffb0bec5)),
  labelLarge: kBodyFont,
);

// Shared workspace palette for every route and Material overlay.
final kColorScheme = ColorScheme.dark(
  primary: kPrimaryColor,
  onPrimary: kDarkColor!,
  primaryContainer: const Color(0xff244e63),
  onPrimaryContainer: kLightColor,
  secondary: kSecondaryColorAccent,
  onSecondary: kDarkColor!,
  secondaryContainer: const Color(0xff563543),
  onSecondaryContainer: kLightColor,
  surface: kDarkColor!,
  surfaceContainerLow: const Color(0xff2b3940),
  surfaceContainer: const Color(0xff304047),
  surfaceContainerHigh: const Color(0xff34454d),
  surfaceContainerHighest: const Color(0xff40535c),
  onSurface: kLightColor,
  onSurfaceVariant: const Color(0xffb0bec5),
  outline: const Color(0xff78909c),
  outlineVariant: const Color(0xff455a64),
  error: const Color(0xffffb4ab),
  onError: const Color(0xff690005),
);

// Light workspace palette; notebook paper and ink colors are independent.
final kLightColorScheme = ColorScheme.light(
  primary: const Color(0xff006b91),
  onPrimary: Colors.white,
  primaryContainer: const Color(0xffd7eef8),
  onPrimaryContainer: const Color(0xff123e50),
  secondary: const Color(0xff9c3f65),
  onSecondary: Colors.white,
  secondaryContainer: const Color(0xfff7dce8),
  onSecondaryContainer: const Color(0xff582039),
  surface: const Color(0xfff6f8fa),
  surfaceContainerLow: const Color(0xffeef3f6),
  surfaceContainer: const Color(0xffe9eff3),
  surfaceContainerHigh: Colors.white,
  surfaceContainerHighest: const Color(0xffdde6ec),
  onSurface: const Color(0xff263238),
  onSurfaceVariant: const Color(0xff4f626b),
  outline: const Color(0xff71828c),
  outlineVariant: const Color(0xffc4d1d9),
  error: const Color(0xffb3261e),
  onError: Colors.white,
);

DialogThemeData _dialogTheme(ColorScheme colors) => DialogThemeData(
  backgroundColor: colors.surfaceContainerHigh,
  surfaceTintColor: Colors.transparent,
  titleTextStyle: kLargeFont.copyWith(color: colors.onSurface),
  contentTextStyle: kBodyFont.copyWith(color: colors.onSurface),
);

TextButtonThemeData _textButtonTheme(ColorScheme colors) => TextButtonThemeData(
  style: TextButton.styleFrom(foregroundColor: colors.primary),
);

SnackBarThemeData _snackBarTheme(ColorScheme colors) => SnackBarThemeData(
  backgroundColor: colors.surfaceContainerHigh,
  actionTextColor: colors.primary,
  contentTextStyle: kBodyFont.copyWith(color: colors.onSurface),
);

// Keep the existing exported dark palette/theme names for callers such as the
// rendering benchmark; both modes share the same component configuration.
final kDialogTheme = _dialogTheme(kColorScheme);
final kTextButtonTheme = _textButtonTheme(kColorScheme);
final kSnackBarTheme = _snackBarTheme(kColorScheme);
final kAppTheme = _workspaceTheme(kColorScheme);
final kLightAppTheme = _workspaceTheme(kLightColorScheme);

ThemeData _workspaceTheme(ColorScheme colors) => ThemeData(
  brightness: colors.brightness,
  fontFamily: 'Open Sans',
  textTheme: kTextTheme.apply(
    bodyColor: colors.onSurface,
    displayColor: colors.onSurface,
  ),
  scaffoldBackgroundColor: colors.surface,
  colorScheme: colors,
  cardColor: colors.surfaceContainerHigh,
  visualDensity: VisualDensity.adaptivePlatformDensity,
  appBarTheme: AppBarTheme(
    backgroundColor: colors.surface,
    foregroundColor: colors.onSurface,
    surfaceTintColor: Colors.transparent,
    centerTitle: false,
    elevation: 0,
  ),
  bottomAppBarTheme: BottomAppBarThemeData(
    color: colors.surfaceContainer,
    surfaceTintColor: Colors.transparent,
  ),
  drawerTheme: DrawerThemeData(
    backgroundColor: colors.surfaceContainer,
    surfaceTintColor: Colors.transparent,
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: colors.surfaceContainerHigh,
    modalBackgroundColor: colors.surfaceContainerHigh,
    surfaceTintColor: Colors.transparent,
  ),
  popupMenuTheme: PopupMenuThemeData(
    color: colors.surfaceContainerHigh,
    surfaceTintColor: Colors.transparent,
  ),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: colors.primaryContainer,
    foregroundColor: colors.onPrimaryContainer,
  ),
  listTileTheme: ListTileThemeData(
    textColor: colors.onSurface,
    iconColor: colors.onSurfaceVariant,
    subtitleTextStyle: kBodyFont.copyWith(color: colors.onSurfaceVariant),
  ),
  dialogTheme: _dialogTheme(colors),
  textButtonTheme: _textButtonTheme(colors),
  snackBarTheme: _snackBarTheme(colors),
);

/// Choose black or white for a color swatch after compositing translucent
/// ink over its UI background. This maximizes the contrast of its icon.
Color swatchForeground(Color swatch, Color background) {
  final visible = Color.alphaBlend(swatch, background);
  return visible.computeLuminance() > 0.179 ? Colors.black : Colors.white;
}
