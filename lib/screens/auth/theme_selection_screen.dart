import 'package:erx/app/app_theme.dart';
import 'package:erx/data/cubits/system/app_theme_cubit.dart';
import 'package:erx/utils/snackbar.dart';
import 'package:erx/widgets/background_bubbles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeSelectionScreen extends StatefulWidget {
  const ThemeSelectionScreen({Key? key, required this.onComplete})
    : super(key: key);

  final VoidCallback onComplete;

  @override
  State<ThemeSelectionScreen> createState() => _ThemeSelectionScreenState();
}

class _ThemeSelectionScreenState extends State<ThemeSelectionScreen> {
  bool _isSaving = false;

  Future<void> _saveAndContinue() async {
    setState(() => _isSaving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('theme_chosen', true);
      widget.onComplete();
    } catch (e) {
      showAppSnack(context, "Error: $e", type: SnackType.warning);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🔑 Watch the cubit so the whole screen rebuilds when the theme flips.
    final cubit = context.watch<AppThemeCubit>();
    final isDark = cubit.isDarkMode();

    // 🔑 Read the live theme colors.
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: colors.backgroundColor, // or colors.background
      body: Stack(
        children: [
          Opacity(
            opacity: isDark ? 1.0 : 0.35,
            child: const BackgroundBubbles(),
          ),
          Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 75),
                const Expanded(child: SizedBox()),
                Center(
                  child: Text(
                    "Choose your theme",
                    style: GoogleFonts.notoKufiArabic(
                      fontSize: 28,
                      color: colors.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _AnimatedThemeTile(
                      icon: Icons.light_mode,
                      label: "Light",
                      isSelected: !isDark,
                      onTap: () {
                        if (isDark) cubit.toggleTheme();
                      },
                      colors: colors,
                      // Preview swatch: light theme looks light regardless
                      // of the current app theme.
                      previewBackground: Colors.white,
                      previewForeground: Colors.black87,
                    ),
                    _AnimatedThemeTile(
                      icon: Icons.dark_mode,
                      label: "Dark",
                      isSelected: isDark,
                      onTap: () {
                        if (!isDark) cubit.toggleTheme();
                      },
                      colors: colors,
                      previewBackground: Colors.black,
                      previewForeground: Colors.white,
                    ),
                  ],
                ),
                const Expanded(child: SizedBox()),
                Center(
                  child: MaterialButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    color: colors.territoryColor,
                    onPressed: _isSaving ? null : _saveAndContinue,
                    child: _isSaving
                        ? SizedBox(
                            height: 25,
                            width: 25,
                            child: CircularProgressIndicator(
                              color: colors.textDefaultColor,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            "Next",
                            style: GoogleFonts.nunito(
                              fontSize: 25,
                              color: colors.whiteColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 75),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedThemeTile extends StatefulWidget {
  const _AnimatedThemeTile({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.colors,
    required this.previewBackground,
    required this.previewForeground,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final ColorScheme colors;

  /// Fixed swatch colors so the Light tile always looks light and the Dark
  /// tile always looks dark, independent of the current app theme.
  final Color previewBackground;
  final Color previewForeground;

  @override
  State<_AnimatedThemeTile> createState() => _AnimatedThemeTileState();
}

class _AnimatedThemeTileState extends State<_AnimatedThemeTile> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.isSelected;
    final accent = widget.colors.territoryColor;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : (selected ? 1.04 : 1.0),
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          width: 130,
          height: 130,
          decoration: BoxDecoration(
            color: widget.previewBackground,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? accent : accent.withOpacity(0.25),
              width: selected ? 3 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.colors.onPrimary.withOpacity(0.18),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
              if (selected)
                BoxShadow(
                  color: accent.withOpacity(0.55),
                  blurRadius: 22,
                  spreadRadius: 2,
                ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 48, color: widget.previewForeground),
              const SizedBox(height: 10),
              Text(
                widget.label,
                style: GoogleFonts.notoKufiArabic(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: widget.previewForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
