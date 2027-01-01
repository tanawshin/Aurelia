import 'dart:io';
import 'package:flutter/material.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';

/// Subtle botanical sprig divider inspired by pressed flowers and old herbariums.
class BotanicalDivider extends StatelessWidget {
  const BotanicalDivider({super.key, required this.theme, this.padding});

  final MarginaliaThemeData theme;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: theme.borderColor)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: CustomPaint(
              size: const Size(28, 14),
              painter: _BotanicalSprigPainter(
                stemColor: theme.secondaryAccent,
                petalColor: theme.mutedPink,
              ),
            ),
          ),
          Expanded(child: Divider(color: theme.borderColor)),
        ],
      ),
    );
  }
}

class _BotanicalSprigPainter extends CustomPainter {
  _BotanicalSprigPainter({required this.stemColor, required this.petalColor});

  final Color stemColor;
  final Color petalColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stemPaint = Paint()
      ..color = stemColor
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final leafPaint = Paint()
      ..color = stemColor.withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    final petalPaint = Paint()
      ..color = petalColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final midY = size.height / 2;
    // Gentle curved stem
    final stemPath = Path()
      ..moveTo(2, midY)
      ..quadraticBezierTo(size.width / 2, midY - 3, size.width - 2, midY);
    canvas.drawPath(stemPath, stemPaint);

    // Two tiny pressed leaves
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.3, midY - 2.5), width: 6, height: 3),
      leafPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.7, midY + 2.5), width: 6, height: 3),
      leafPaint,
    );

    // Tiny central blossom dot
    canvas.drawCircle(Offset(size.width / 2, midY - 1), 2.3, petalPaint);
  }

  @override
  bool shouldRepaint(covariant _BotanicalSprigPainter oldDelegate) =>
      oldDelegate.stemColor != stemColor || oldDelegate.petalColor != petalColor;
}

/// Paper-textured card with warm natural shadow and delicate border.
class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.theme,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.onLongPress,
    this.borderRadius = 16,
    this.backgroundColor,
  });

  final MarginaliaThemeData theme;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double borderRadius;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? theme.cardBg;
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: theme.borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: theme.warmBrown.withValues(alpha: theme.isDark ? 0.16 : 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Wraps a screen body with the user's optional custom background image,
/// adjustable opacity, and automatic text contrast protection overlay.
class ThemedBackgroundSurface extends StatelessWidget {
  const ThemedBackgroundSurface({
    super.key,
    required this.theme,
    required this.child,
  });

  final MarginaliaThemeData theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final imgPath = theme.backgroundImagePath;
    final hasImage = imgPath != null && imgPath.isNotEmpty && File(imgPath).existsSync();

    if (!hasImage) {
      return ColoredBox(color: theme.primaryBg, child: child);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: theme.primaryBg),
        Opacity(
          opacity: theme.backgroundOpacity.clamp(0.05, 0.85),
          child: Image.file(
            File(imgPath),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
        // Text contrast protection veil
        ColoredBox(
          color: theme.primaryBg.withValues(alpha: 0.45),
        ),
        child,
      ],
    );
  }
}
