import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/quote_provider.dart';
import '../utils/constants.dart';
import '../widgets/quote_card.dart';
import 'manage_quotes_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuoteProvider>(context);
    final isDark = provider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: isDark
                    ? [Colors.purpleAccent, Colors.deepPurpleAccent]
                    : [AppColors.primaryLight, Colors.purpleAccent],
              ).createShader(bounds),
              child: Text(
                'SparkQuote',
                style: GoogleFonts.outfit(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.bolt_rounded,
              color: isDark ? Colors.purpleAccent : AppColors.primaryLight,
              size: 26,
            ),
          ],
        ),
        actions: [
          // Theme switch button
          IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: AnimatedSwitcher(
              duration: AppAnimations.scaleDuration,
              transitionBuilder: (child, animation) {
                return RotationTransition(
                  turns: animation,
                  child: ScaleTransition(scale: animation, child: child),
                );
              },
              child: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                key: ValueKey<bool>(isDark),
                color: isDark ? Colors.amberAccent : AppColors.primaryLight,
              ),
            ),
            onPressed: () => provider.toggleTheme(),
          ),
          // Navigate to management screen
          IconButton(
            tooltip: 'Manage Quotes',
            icon: Icon(
              Icons.edit_note_rounded,
              color: isDark ? AppColors.onBackgroundDark : AppColors.primaryLight,
              size: 28,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ManageQuotesScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: AppPaddings.sm),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppPaddings.lg),
          child: provider.isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(),
                    QuoteCard(quote: provider.currentQuote),
                    const Spacer(),
                    // Stylish button with micro-animation
                    Center(
                      child: AnimatedPressScaleButton(
                        onPressed: () => provider.getRandomQuote(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppPaddings.xl,
                            vertical: AppPaddings.md,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            gradient: LinearGradient(
                              colors: isDark
                                  ? [Colors.deepPurpleAccent, AppColors.primaryDark]
                                  : [AppColors.primaryLight, Colors.purpleAccent],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (isDark ? Colors.purpleAccent : AppColors.primaryLight)
                                    .withValues(alpha: 0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.refresh_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              const SizedBox(width: AppPaddings.sm),
                              Text(
                                'New Quote',
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Custom button wrapper for tactile scale feedback on pressed state.
class AnimatedPressScaleButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget child;

  const AnimatedPressScaleButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  @override
  State<AnimatedPressScaleButton> createState() => _AnimatedPressScaleButtonState();
}

class _AnimatedPressScaleButtonState extends State<AnimatedPressScaleButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.94),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
