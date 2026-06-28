import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/quote.dart';
import '../providers/quote_provider.dart';
import '../utils/constants.dart';

class QuoteCard extends StatelessWidget {
  final Quote? quote;

  const QuoteCard({super.key, this.quote});

  void _copyToClipboard(BuildContext context, String text, String author) {
    Clipboard.setData(ClipboardData(text: '"$text"\n— $author'));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.check_circle_rounded, color: Colors.greenAccent),
            SizedBox(width: 8),
            Text('Copied to clipboard!', style: TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _shareQuote(String text, String author) {
    Share.share(
      '"$text"\n— $author\n\nShared via SparkQuote ⚡',
      subject: 'SparkQuote Inspiration',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<QuoteProvider>(context).isDarkMode;

    return AnimatedSwitcher(
      duration: AppAnimations.fadeDuration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
      child: quote == null
          ? Container(
              key: const ValueKey('no-quote-state'),
              height: 320,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'No quotes found. Add some to get started!',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            )
          : Container(
              key: ValueKey<int>(quote!.id ?? -1),
              height: 340,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: isDark
                    ? AppGradients.quoteCardGradientDark
                    : AppGradients.quoteCardGradientLight,
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? Colors.black : AppColors.primaryLight)
                        .withValues(alpha: 0.3),
                    blurRadius: 25,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Decorative quotation mark (opening)
                  Positioned(
                    top: -10,
                    left: 10,
                    child: Text(
                      '“',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 120,
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withValues(alpha: 0.12),
                        height: 1,
                      ),
                    ),
                  ),
                  // Decorative quotation mark (closing)
                  Positioned(
                    bottom: 25,
                    right: 15,
                    child: Text(
                      '”',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 120,
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withValues(alpha: 0.12),
                        height: 1,
                      ),
                    ),
                  ),
                  // Content details
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppPaddings.lg,
                      AppPaddings.xl,
                      AppPaddings.lg,
                      AppPaddings.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppPaddings.sm,
                                ),
                                child: Text(
                                  quote!.quote,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.quoteText(context,
                                      isDark: isDark),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppPaddings.md),
                        Text(
                          '— ${quote!.author}',
                          textAlign: TextAlign.right,
                          style: AppTextStyles.authorText(context,
                              isDark: isDark),
                        ),
                        const SizedBox(height: AppPaddings.lg),
                        const Divider(color: Colors.white24, height: 1),
                        const SizedBox(height: AppPaddings.sm),
                        // Actions toolbar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              tooltip: 'Copy Quote',
                              icon: const Icon(
                                Icons.copy_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              onPressed: () => _copyToClipboard(
                                context,
                                quote!.quote,
                                quote!.author,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Share Quote',
                              icon: const Icon(
                                Icons.share_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              onPressed: () => _shareQuote(
                                quote!.quote,
                                quote!.author,
                              ),
                            ),
                            Consumer<QuoteProvider>(
                              builder: (context, qProv, _) {
                                final isFav = quote!.isFavorite;
                                return IconButton(
                                  tooltip: isFav
                                      ? 'Remove from Favorites'
                                      : 'Add to Favorites',
                                  icon: AnimatedSwitcher(
                                    duration: AppAnimations.scaleDuration,
                                    transitionBuilder: (child, animation) {
                                      return ScaleTransition(
                                        scale: animation,
                                        child: child,
                                      );
                                    },
                                    child: Icon(
                                      isFav
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      key: ValueKey<bool>(isFav),
                                      color: isFav
                                          ? Colors.redAccent
                                          : Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  onPressed: () => qProv.toggleFavorite(quote!),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
