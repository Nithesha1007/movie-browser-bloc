import 'package:biz_bharath_app/app/app_routes.dart';
import 'package:biz_bharath_app/gen_l10n/app_localizations.dart';
import 'package:biz_bharath_app/providers/language_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  ASSUMPTIONS (please adjust to match your project):
//  1. The BizBharath logo is drawn with a simple icon composition below
//     since no logo asset was provided. Swap `_BizBharathLogo` for
//     `Image.asset('assets/logo.png')` if you have the real asset.
//  2. Navigation on "Continue" / "Skip for now" defaults to reading the
//     `isLoggedIn` flag that SplashScreen passes via `Get.arguments` and
//     routing to dashboard/login accordingly. Pass `onLanguageSelected` /
//     `onSkip` explicitly if you want to override that behavior (e.g. when
//     opening this screen from Settings instead of the splash flow).
//  3. Persisting the chosen language (e.g. via a LocaleProvider /
//     easy_localization / SharedPreferences) is left as a TODO below —
//     wire in whatever your app already uses for locale switching.
//  4. Colors are sampled visually from the screenshot (orange #FF7A1A brand,
//     navy #0D1B2A text, blue #1D6EE8 accent). Replace with your design
//     tokens if you already have a theme file.
// ─────────────────────────────────────────────────────────────────────────────

class LanguageOption {
  final String code;
  final String nativeName;
  final String englishName;
  final IconData icon;
  final String? script; // e.g. 'அ', 'अ' — shown instead of icon if provided
  final Color accent;

  const LanguageOption({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.icon,
    required this.accent,
    this.script,
  });
}

const _kOrange = Color(0xFFFF7A1A);
const _kNavy = Color(0xFF0D1B2A);
const _kBlue = Color(0xFF1D6EE8);
const _kGreen = Color(0xFF2D9B4E);
const _kMuted = Color(0xFF8A93A3);

const List<LanguageOption> kLanguageOptions = [
  LanguageOption(
    code: 'en',
    nativeName: 'English',
    englishName: 'English',
    icon: Icons.public_rounded,
    accent: _kBlue,
  ),
  LanguageOption(
    code: 'ta',
    nativeName: 'தமிழ்',
    englishName: 'Tamil',
    icon: Icons.translate_rounded,
    script: 'அ',
    accent: _kOrange,
  ),
  LanguageOption(
    code: 'hi',
    nativeName: 'हिंदी',
    englishName: 'Hindi',
    icon: Icons.translate_rounded,
    script: 'अ',
    accent: _kGreen,
  ),
];

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({
    super.key,
    this.onLanguageSelected,
    this.onSkip,
  });

  /// Called with the selected [LanguageOption.code] when the user taps
  /// "Continue".
  final ValueChanged<String>? onLanguageSelected;

  /// Called when the user taps either "Skip for now" button.
  final VoidCallback? onSkip;

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen>
    with TickerProviderStateMixin {
  String _selected = 'en';

  // Entrance choreography.
  late final AnimationController _entrance;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final List<Animation<double>> _tileFades;
  late final List<Animation<Offset>> _tileSlides;
  late final Animation<double> _buttonFade;
  late final Animation<Offset> _buttonSlide;

  // Continuous ambient animation for the corner blobs.
  late final AnimationController _ambient;

  // Press feedback for the Continue button.
  bool _pressed = false;

  @override
  void initState() {
    super.initState();

    _selected = context.read<LanguageProvider>().languageCode;

    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _logoFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
      ),
    );

    _headerFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.2, 0.55, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.2, 0.55, curve: Curves.easeOutCubic),
          ),
        );

    // Stagger each language tile.
    _tileFades = List.generate(kLanguageOptions.length, (i) {
      final start = 0.4 + i * 0.12;
      final end = (start + 0.35).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _entrance,
        curve: Interval(start, end, curve: Curves.easeOut),
      );
    });
    _tileSlides = List.generate(kLanguageOptions.length, (i) {
      final start = 0.4 + i * 0.12;
      final end = (start + 0.35).clamp(0.0, 1.0);
      return Tween<Offset>(
        begin: const Offset(0.06, 0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _entrance,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _buttonFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.75, 1.0, curve: Curves.easeOut),
    );
    _buttonSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.75, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _entrance.forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    _ambient.dispose();
    super.dispose();
  }

  /// Reads the `isLoggedIn` flag Splash passed via `Get.arguments`.
  /// Defaults to `false` (→ login) if this screen is opened some other way
  /// (e.g. from a Settings menu) and no arguments are present.
  bool get _isLoggedIn {
    final args = Get.arguments;
    if (args is Map && args['isLoggedIn'] is bool) {
      return args['isLoggedIn'] as bool;
    }
    return false;
  }

  void _handleLanguageSelection(String code) {
    setState(() => _selected = code);
    context.read<LanguageProvider>().setLanguage(code);
  }

  void _navigateOnward() {
    if (_isLoggedIn) {
      Get.offAllNamed(AppRoutes.businessLogin);
    } else {
      Get.offAllNamed(AppRoutes.businessLogin);
    }
  }

  void _handleContinue() {
    context.read<LanguageProvider>().setLanguage(_selected);

    if (widget.onLanguageSelected != null) {
      widget.onLanguageSelected!(_selected);
    } else {
      _navigateOnward();
    }
  }

  void _handleSkip() {
    if (widget.onSkip != null) {
      widget.onSkip!();
    } else {
      _navigateOnward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF9),
      body: Stack(
        children: [
          // ── Ambient decorative corner blobs ─────────────────────────
          AnimatedBuilder(
            animation: _ambient,
            builder: (_, __) {
              final t = _ambient.value;
              return Stack(
                children: [
                  Positioned(
                    top: -80 + (t * 10),
                    left: -90,
                    child: _CornerBlob(size: size.width * 0.75, opacity: 0.9),
                  ),
                  Positioned(
                    bottom: -100 - (t * 10),
                    right: -100,
                    child: Transform.rotate(
                      angle: 3.14159,
                      child: _CornerBlob(size: size.width * 0.8, opacity: 0.85),
                    ),
                  ),
                ],
              );
            },
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  // ── Skip for now (top) ─────────────────────────────
                  FadeTransition(
                    opacity: _logoFade,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _SkipPill(onTap: _handleSkip),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          // ── Logo ──────────────────────────────────
                          FadeTransition(
                            opacity: _logoFade,
                            child: ScaleTransition(
                              scale: _logoScale,
                              child: const _BizBharathLogo(),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ── Header ────────────────────────────────
                          FadeTransition(
                            opacity: _headerFade,
                            child: SlideTransition(
                              position: _headerSlide,
                              child: Column(
                                children: [
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 320,
                                    ),
                                    child: RichText(
                                      textAlign: TextAlign.center,
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: l10n
                                                .languageSelectionTitlePrefix,
                                            style: const TextStyle(
                                              fontSize: 28,
                                              fontWeight: FontWeight.w800,
                                              color: _kNavy,
                                              height: 1.15,
                                            ),
                                          ),
                                          const TextSpan(text: '\n'),
                                          TextSpan(
                                            text: l10n
                                                .languageSelectionTitleSuffix,
                                            style: const TextStyle(
                                              fontSize: 28,
                                              fontWeight: FontWeight.w800,
                                              color: _kOrange,
                                              height: 1.15,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const _DotsDivider(),
                                  const SizedBox(height: 14),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 320,
                                    ),
                                    child: Text(
                                      l10n.languageSelectionSubtitle,
                                      textAlign: TextAlign.center,
                                      softWrap: true,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        color: _kMuted,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),

                          // ── Language tiles ────────────────────────
                          ...List.generate(kLanguageOptions.length, (i) {
                            final option = kLanguageOptions[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: FadeTransition(
                                opacity: _tileFades[i],
                                child: SlideTransition(
                                  position: _tileSlides[i],
                                  child: _LanguageTile(
                                    option: option,
                                    isSelected: _selected == option.code,
                                    onTap: () =>
                                        _handleLanguageSelection(option.code),
                                  ),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),

                  // ── Continue button ───────────────────────────────
                  FadeTransition(
                    opacity: _buttonFade,
                    child: SlideTransition(
                      position: _buttonSlide,
                      child: _ContinueButton(
                        pressed: _pressed,
                        label: l10n.continueButtonLabel,
                        onTapDown: () => setState(() => _pressed = true),
                        onTapCancel: () => setState(() => _pressed = false),
                        onTap: () {
                          setState(() => _pressed = false);
                          _handleContinue();
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  FadeTransition(
                    opacity: _buttonFade,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: _kOrange.withOpacity(0.25),
                                thickness: 1,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                l10n.orDividerLabel,
                                style: TextStyle(color: _kMuted, fontSize: 13),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: _kOrange.withOpacity(0.25),
                                thickness: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: _handleSkip,
                          child: Text(
                            l10n.skipForNowLabel,
                            style: const TextStyle(
                              color: _kOrange,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Logo (composed from icons — swap for Image.asset if you have the real PNG)
// ─────────────────────────────────────────────────────────────────────────────
class _BizBharathLogo extends StatelessWidget {
  const _BizBharathLogo();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Actual logo asset. Falls back to the old icon composition
        // if the asset path is wrong / not yet added to pubspec.yaml, so
        // the screen never crashes over a missing image.
        Image.asset(
          'assets/images/biz_bharath_logo.png',
          width: 140,
          height: 140,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const _BizBharathLogoFallback(),
        ),
        const SizedBox(height: 10),
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
            children: [
              TextSpan(
                text: 'Biz',
                style: TextStyle(color: _kNavy),
              ),
              TextSpan(
                text: 'Bharat',
                style: TextStyle(color: _kOrange),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "INDIA'S VERIFIED BUSINESS NETWORK",
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: _kMuted,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Fallback logo (icon composition) — only used if the real asset fails
//  to load, e.g. before it's been added to pubspec.yaml.
// ─────────────────────────────────────────────────────────────────────────────
class _BizBharathLogoFallback extends StatelessWidget {
  const _BizBharathLogoFallback();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'B',
            style: TextStyle(
              fontSize: 96,
              fontWeight: FontWeight.w900,
              height: 1,
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: [_kBlue, _kGreen],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ).createShader(const Rect.fromLTWH(0, 0, 96, 96)),
            ),
          ),
          Positioned(
            left: 10,
            child: Icon(Icons.groups_rounded, size: 40, color: _kOrange),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Skip pill (top-right)
// ─────────────────────────────────────────────────────────────────────────────
class _SkipPill extends StatefulWidget {
  const _SkipPill({this.onTap});
  final VoidCallback? onTap;

  @override
  State<_SkipPill> createState() => _SkipPillState();
}

class _SkipPillState extends State<_SkipPill> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: _kOrange.withOpacity(0.5)),
            color: Colors.white,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  'Skip for now',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _kOrange,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                color: _kOrange,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Dots divider under the header
// ─────────────────────────────────────────────────────────────────────────────
class _DotsDivider extends StatelessWidget {
  const _DotsDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 34, height: 1.4, color: _kOrange.withOpacity(0.35)),
        const SizedBox(width: 8),
        _dot(_kOrange),
        const SizedBox(width: 6),
        _dot(_kBlue),
        const SizedBox(width: 6),
        _dot(_kOrange),
        const SizedBox(width: 8),
        Container(width: 34, height: 1.4, color: _kOrange.withOpacity(0.35)),
      ],
    );
  }

  Widget _dot(Color c) => Container(
    width: 7,
    height: 7,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Language selection tile
// ─────────────────────────────────────────────────────────────────────────────
class _LanguageTile extends StatefulWidget {
  const _LanguageTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final LanguageOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_LanguageTile> createState() => _LanguageTileState();
}

class _LanguageTileState extends State<_LanguageTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final option = widget.option;
    final selected = widget.isSelected;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 100),
        // ── FIX: Flutter throws "A borderRadius can only be given on
        // borders with uniform colors" if a Border has a differently
        // colored left side (the accent bar) combined with borderRadius —
        // that's exactly what crashed this tile and rendered it blank.
        // Solution: keep the outer border a single uniform color, and draw
        // the colored accent bar as its own layered Container instead of
        // as a Border side.
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? option.accent.withOpacity(0.18)
                    : Colors.black.withOpacity(0.03),
                blurRadius: selected ? 16 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: selected
                      ? option.accent.withOpacity(0.35)
                      : const Color(0xFFEDEFF3),
                ),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Colored accent bar (was previously a Border side).
                    Container(width: 4, color: option.accent),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: option.accent.withOpacity(
                                  selected ? 0.18 : 0.1,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: option.script != null
                                    ? Text(
                                        option.script!,
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          color: option.accent,
                                        ),
                                      )
                                    : Icon(
                                        option.icon,
                                        color: option.accent,
                                        size: 22,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    option.nativeName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w700,
                                      color: _kNavy,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    option.englishName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: _kMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            _AnimatedRadio(
                              selected: selected,
                              color: option.accent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Animated radio indicator
// ─────────────────────────────────────────────────────────────────────────────
class _AnimatedRadio extends StatelessWidget {
  const _AnimatedRadio({required this.selected, required this.color});
  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? color : const Color(0xFFD5D9E0),
          width: 2,
        ),
      ),
      child: Center(
        child: AnimatedScale(
          scale: selected ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Continue button
// ─────────────────────────────────────────────────────────────────────────────
class _ContinueButton extends StatelessWidget {
  const _ContinueButton({
    required this.pressed,
    required this.label,
    required this.onTap,
    required this.onTapDown,
    required this.onTapCancel,
  });

  final bool pressed;
  final String label;
  final VoidCallback onTap;
  final VoidCallback onTapDown;
  final VoidCallback onTapCancel;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => onTapDown(),
      onTapCancel: onTapCancel,
      onTapUp: (_) {},
      onTap: onTap,
      child: AnimatedScale(
        scale: pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              colors: [_kOrange, Color(0xFFFF9B4D)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: _kOrange.withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Decorative corner blob
// ─────────────────────────────────────────────────────────────────────────────
class _CornerBlob extends StatelessWidget {
  const _CornerBlob({required this.size, required this.opacity});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              _kOrange.withOpacity(0.22 * opacity),
              _kOrange.withOpacity(0.0),
            ],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }
}
