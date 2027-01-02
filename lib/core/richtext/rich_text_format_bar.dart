import 'package:flutter/material.dart';
import 'package:marginalia/core/richtext/rich_text_document.dart';

/// Compact, state-aware Bold/Italic formatting button used in both Aurelia's
/// Note Editor toolbar and Wallpaper Studio's Rich Text Editor.
///
/// Visually distinguishes:
/// - `FormatToggleState.on`: solid sage-green highlight
/// - `FormatToggleState.mixed`: tinted outline with subtle indicator dot
/// - `FormatToggleState.off`: subtle default icon
class RichFormatToggleButton extends StatelessWidget {
  const RichFormatToggleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.state,
    required this.onTap,
    this.activeColor = const Color(0xFF5F7255),
    this.activeIconColor = const Color(0xFFFFFDF6),
    this.inactiveIconColor,
  });

  final IconData icon;
  final String tooltip;
  final FormatToggleState state;
  final VoidCallback onTap;
  final Color activeColor;
  final Color activeIconColor;
  final Color? inactiveIconColor;

  @override
  Widget build(BuildContext context) {
    final isOn = state == FormatToggleState.on;
    final isMixed = state == FormatToggleState.mixed;
    final defaultIconColor =
        inactiveIconColor ?? Theme.of(context).colorScheme.onSurface;

    return Focus(
      canRequestFocus: false,
      descendantsAreFocusable: false,
      child: Tooltip(
        message: isMixed ? '$tooltip (Mixed)' : tooltip,
        child: InkWell(
          canRequestFocus: false,
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
          width: 36,
          height: 32,
          margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          decoration: BoxDecoration(
            color: isOn
                ? activeColor
                : isMixed
                    ? activeColor.withValues(alpha: 0.16)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: isMixed
                ? Border.all(color: activeColor, width: 1.3)
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: isOn
                    ? activeIconColor
                    : isMixed
                        ? activeColor
                        : defaultIconColor,
              ),
              if (isMixed)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: activeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}
