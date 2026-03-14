import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../models/calc_token.dart';
import '../theme/app_theme.dart';

class ExpressionRenderer extends StatefulWidget {
  final List<CalcToken> tokens;
  final CursorPath cursor;
  final bool showCursor;
  final bool isActive;
  final double baseFontSize;

  const ExpressionRenderer({
    super.key,
    required this.tokens,
    required this.cursor,
    this.showCursor = true,
    this.isActive = true,
    this.baseFontSize = 17,
  });

  @override
  State<ExpressionRenderer> createState() => _ExpressionRendererState();
}

class _ExpressionRendererState extends State<ExpressionRenderer>
    with SingleTickerProviderStateMixin {
  late AnimationController _blink;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 530),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ExpressionRenderer old) {
    super.didUpdateWidget(old);
    if (widget.showCursor && !_blink.isAnimating) {
      _blink.repeat(reverse: true);
    } else if (!widget.showCursor && _blink.isAnimating) {
      _blink.stop();
    }
    // Reset blink to visible immediately on any cursor move
    if (widget.cursor.toString() != old.cursor.toString()) {
      _blink.forward(from: 0.0);
    }
  }

  // ─── Helpers ─────────────────────────────────────────────

  Color get _textColor =>
      widget.isActive ? AppColors.lcdExprText : AppColors.lcdDimText;

  bool get _cursorOn => widget.showCursor && _blink.value > 0.45;

  Widget _cursorBar({double? height}) => Container(
    width: 2,
    height: height ?? widget.baseFontSize + 4,
    margin: const EdgeInsets.symmetric(horizontal: 1),
    decoration: BoxDecoration(
      color: _cursorOn ? AppColors.lcdExprText : Colors.transparent,
      borderRadius: BorderRadius.circular(1),
    ),
  );

  TextStyle _ts(double size) => TextStyle(
    fontSize: size,
    color: _textColor,
    fontFamily: 'monospace',
    letterSpacing: 0.5,
    height: 1.0,
  );

  // ─── Build ───────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _blink,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: _buildTopLevel(),
      ),
    );
  }

  List<Widget> _buildTopLevel() {
    final widgets = <Widget>[];

    if (widget.tokens.isEmpty) {
      widgets.add(
        widget.showCursor
            ? _cursorBar()
            : Text(
                '0',
                style: _ts(
                  widget.baseFontSize,
                ).copyWith(color: AppColors.lcdDimText),
              ),
      );
      return widgets;
    }

    for (int i = 0; i <= widget.tokens.length; i++) {
      // Insert cursor at this gap if cursor is here
      if (widget.cursor.isTopLevel && widget.cursor.topIndex == i) {
        widgets.add(_cursorBar());
      }
      if (i >= widget.tokens.length) break;

      final token = widget.tokens[i];
      if (token is FractionToken) {
        final fracCursor =
            (!widget.cursor.isTopLevel && widget.cursor.topIndex == i)
            ? widget.cursor
            : null;
        widgets.add(
          _FractionWidget(
            token: token,
            cursor: fracCursor,
            cursorOn: _cursorOn,
            baseFontSize: widget.baseFontSize,
            textColor: _textColor,
          ),
        );
      } else if (token is SimpleToken) {
        widgets.add(Text(token.display, style: _ts(widget.baseFontSize)));
      }
    }

    return widgets;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Fraction widget — rendered via flutter_math_fork
//
// We build a TeX string from our token list and inject a colored cursor
// marker at the right sub-index position. flutter_math_fork handles all
// the visual layout (fraction bar height, sub-font sizing, alignment).
// ─────────────────────────────────────────────────────────────────────────────

class _FractionWidget extends StatelessWidget {
  final FractionToken token;
  final CursorPath? cursor; // non-null → cursor is inside this fraction
  final bool cursorOn; // driven by parent blink animation
  final double baseFontSize;
  final Color textColor;

  const _FractionWidget({
    required this.token,
    required this.cursor,
    required this.cursorOn,
    required this.baseFontSize,
    required this.textColor,
  });

  // ─── TeX builder ─────────────────────────────────────────

  /// Cursor is a thin vertical bar rendered as {\color{#7FC8F8}|}
  /// When the blink is off we inject a zero-width placeholder so the
  /// fraction doesn't jump in size.
  String get _cursorTex => cursorOn
      ? r'{\color{#7FC8F8}|}'
      : r'{\color{#000000}|}'; // invisible — same width, no layout shift

  String _subTex(List<CalcToken> list, {required int part}) {
    final hasCursor = cursor != null && cursor!.fracPart == part;
    final subIdx = hasCursor ? cursor!.subIndex! : -1;
    final buf = StringBuffer();

    if (list.isEmpty) {
      if (hasCursor)
        buf.write(_cursorTex);
      else
        buf.write(r'\square'); // empty-slot placeholder
      return buf.toString();
    }

    for (int i = 0; i <= list.length; i++) {
      if (hasCursor && subIdx == i) buf.write(_cursorTex);
      if (i >= list.length) break;
      final t = list[i];
      if (t is SimpleToken) buf.write(_toTex(t.display));
    }
    return buf.toString();
  }

  /// Minimal display→TeX escaping for characters that appear in our tokens.
  String _toTex(String d) {
    return d
        .replaceAll('π', r'\pi ')
        .replaceAll('²', r'^{2}')
        .replaceAll('³', r'^{3}')
        .replaceAll('⁻¹', r'^{-1}')
        .replaceAll('√', r'\sqrt')
        .replaceAll('∛', r'\sqrt[3]')
        .replaceAll('×', r'\times ')
        .replaceAll('÷', r'\div ')
        .replaceAll('−', '-')
        .replaceAll('≤', r'\leq ')
        .replaceAll('≥', r'\geq ');
  }

  String get _tex {
    final n = _subTex(token.numerator, part: 0);
    final d = _subTex(token.denominator, part: 1);
    return '\\frac{$n}{$d}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Math.tex(
        _tex,
        mathStyle: MathStyle.text,
        textStyle: TextStyle(fontSize: baseFontSize, color: textColor),
        onErrorFallback: (_) => Text(
          token.displayStr,
          style: TextStyle(fontSize: baseFontSize * 0.8, color: textColor),
        ),
      ),
    );
  }
}
