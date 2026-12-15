import 'package:material_ui/material_ui.dart';

@immutable
class GameColors extends ThemeExtension<GameColors> {
  const GameColors({
    required this.bgTop,
    required this.bgBottom,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.star,
    required this.card,
    required this.cardEdge,
    required this.blush,
    required this.butter,
    required this.sky,
    required this.danger,
    required this.wood,
  });

  final Color bgTop;
  final Color bgBottom;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color star;
  final Color card;
  final Color cardEdge;
  final Color blush;
  final Color butter;
  final Color sky;
  final Color danger;
  final Color wood;

  static const light = GameColors(
    bgTop: Color(0xFFFBF3EA),
    bgBottom: Color(0xFFF3D9CC),
    ink: Color(0xFF3C2F2A),
    muted: Color(0xFF8A7368),
    accent: Color(0xFF6E9A78),
    onAccent: Color(0xFFFFFBF7),
    star: Color(0xFFE7B23C),
    card: Color(0xFFFFFBF7),
    cardEdge: Color(0xFFE7D5C8),
    blush: Color(0xFFF0B7A4),
    butter: Color(0xFFF3D48A),
    sky: Color(0xFFB7D3E6),
    danger: Color(0xFFC45C52),
    wood: Color(0xFFC9895A),
  );

  static const dark = GameColors(
    bgTop: Color(0xFF241C1A),
    bgBottom: Color(0xFF1A2422),
    ink: Color(0xFFF6EDE6),
    muted: Color(0xFFC2AEA4),
    accent: Color(0xFFA9C7A4),
    onAccent: Color(0xFF1C2820),
    star: Color(0xFFF0C56A),
    card: Color(0xFF322824),
    cardEdge: Color(0xFF4A3B36),
    blush: Color(0xFFD9A090),
    butter: Color(0xFFE3C27A),
    sky: Color(0xFF8FB4C9),
    danger: Color(0xFFF0A8A0),
    wood: Color(0xFFB88862),
  );

  static GameColors of(BuildContext context) => Theme.of(context).extension<GameColors>() ?? light;

  @override
  GameColors copyWith() => this;

  @override
  GameColors lerp(ThemeExtension<GameColors>? other, double t) => other is GameColors && t >= 0.5 ? other : this;
}

class TidyTheme {
  TidyTheme._();

  static ThemeData light(String language) => _build(Brightness.light, GameColors.light, const Color(0xFF6E9A78), language);
  static ThemeData dark(String language) => _build(Brightness.dark, GameColors.dark, const Color(0xFFA9C7A4), language);

  static ThemeData _build(Brightness brightness, GameColors game, Color seed, String language) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      surface: game.bgTop,
    ).copyWith(primary: game.accent, onPrimary: game.onAccent, surface: game.bgTop, onSurface: game.ink);
    final family = language == 'ar' ? 'Cairo' : 'Nunito';
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      brightness: brightness,
      fontFamily: family,
      fontFamilyFallback: const ['Cairo', 'Nunito', 'Roboto'],
    );
    final text = base.textTheme.apply(bodyColor: game.ink, displayColor: game.ink, fontFamily: family, fontFamilyFallback: const ['Cairo', 'Nunito', 'Roboto']);
    return base.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      extensions: [game],
      textTheme: text.copyWith(
        displaySmall: text.displaySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.6, color: game.ink),
        headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.4, color: game.ink),
        headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: game.ink),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: game.ink),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: game.ink),
        bodyLarge: text.bodyLarge?.copyWith(height: 1.35, color: game.ink),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.4, color: game.ink),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          backgroundColor: game.accent,
          foregroundColor: game.onAccent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: TextStyle(fontFamily: family, fontWeight: FontWeight.w700, fontSize: 17),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          foregroundColor: game.ink,
          side: BorderSide(color: game.cardEdge),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: TextStyle(fontFamily: family, fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: game.accent)),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: game.ink,
        contentTextStyle: TextStyle(color: game.bgTop, fontFamily: family),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: game.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? game.onAccent : game.muted),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? game.accent : game.cardEdge),
      ),
    );
  }
}

class GameBackdrop extends StatelessWidget {
  const GameBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [colors.bgTop, colors.bgBottom]),
      ),
      child: child,
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.radius = 24, this.tapKey});

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double radius;
  final Key? tapKey;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    final card = Material(
      color: colors.card,
      elevation: 0,
      shadowColor: colors.ink.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: colors.cardEdge),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return card;
    return InkWell(key: tapKey, onTap: onTap, borderRadius: BorderRadius.circular(radius), child: card);
  }
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.count, this.size = 16, this.dimEmpty = true});

  final int count;
  final double size;
  final bool dimEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(Icons.star_rounded, size: size, color: i < count ? colors.star : colors.cardEdge.withValues(alpha: dimEmpty ? 1 : 0.4)),
      ],
    );
  }
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({super.key, required this.icon, required this.label, required this.onTap, this.filled = false});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: filled ? colors.accent : colors.card,
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(icon, color: filled ? colors.onAccent : colors.ink),
          ),
        ),
      ),
    );
  }
}
