import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CalcButton extends StatefulWidget {
  final String label;
  final String? shiftLabel;
  final String? alphaLabel;
  final Color bgColor;
  final Color textColor;
  final double fontSize;
  final FontWeight fontWeight;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress; // ← new: long-press action

  const CalcButton({
    super.key,
    required this.label,
    this.shiftLabel,
    this.alphaLabel,
    required this.bgColor,
    required this.textColor,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w600,
    required this.onPressed,
    this.onLongPress,
  });

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final showLabels =
            constraints.maxHeight >= 36 &&
            (widget.shiftLabel != null || widget.alphaLabel != null);

        return GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            widget.onPressed();
          },
          onTapCancel: () => setState(() => _pressed = false),
          onLongPress: widget.onLongPress,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 55),
            margin: const EdgeInsets.all(2.0),
            decoration: BoxDecoration(
              color: _pressed
                  ? Color.lerp(widget.bgColor, Colors.white, 0.18)
                  : widget.bgColor,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: Colors.white.withValues(alpha: _pressed ? 0.25 : 0.08),
                width: 0.8,
              ),
              boxShadow: _pressed
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 4,
                        offset: const Offset(0, 3),
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.04),
                        blurRadius: 1,
                        offset: const Offset(0, -1),
                      ),
                    ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  // Shift label — top-left, orange
                  if (showLabels && widget.shiftLabel != null)
                    Positioned(
                      top: 2,
                      left: 4,
                      child: Text(
                        widget.shiftLabel!,
                        style: AppTextStyles.btnShiftLabel,
                        overflow: TextOverflow.clip,
                        maxLines: 1,
                      ),
                    ),

                  // Alpha label — top-right, cyan
                  if (showLabels && widget.alphaLabel != null)
                    Positioned(
                      top: 2,
                      right: 4,
                      child: Text(
                        widget.alphaLabel!,
                        style: AppTextStyles.btnAlphaLabel,
                        overflow: TextOverflow.clip,
                        maxLines: 1,
                      ),
                    ),

                  // Main label — centred
                  Center(
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        color: widget.textColor,
                        fontSize: widget.fontSize,
                        fontWeight: widget.fontWeight,
                        letterSpacing: 0.15,
                        height: 1.0,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
