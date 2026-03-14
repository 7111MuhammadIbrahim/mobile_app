import 'package:flutter/material.dart';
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
// Fraction widget
// ─────────────────────────────────────────────────────────────────────────────

class _FractionWidget extends StatelessWidget {
  final FractionToken token;
  final CursorPath? cursor;
  final bool cursorOn;
  final double baseFontSize;
  final Color textColor;

  const _FractionWidget({
    required this.token,
    required this.cursor,
    required this.cursorOn,
    required this.baseFontSize,
    required this.textColor,
  });

  double get _sub => baseFontSize * 0.80;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _subRow(isNumerator: true),
            // Fraction bar
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Container(
                height: 1.3,
                color: textColor.withValues(alpha: 0.9),
              ),
            ),
            _subRow(isNumerator: false),
          ],
        ),
      ),
    );
  }

  Widget _subRow({required bool isNumerator}) {
    final part = isNumerator ? 0 : 1;
    final list = isNumerator ? token.numerator : token.denominator;
    final hasCursor = cursor != null && cursor!.fracPart == part;

    return Container(
      constraints: const BoxConstraints(minWidth: 16),
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: _subWidgets(list, hasCursor),
      ),
    );
  }

  List<Widget> _subWidgets(List<CalcToken> list, bool hasCursor) {
    final widgets = <Widget>[];
    final subIdx = hasCursor ? cursor!.subIndex! : -1;
    final cursorH = _sub + 3;

    Widget cursorBar() => Container(
      width: 2,
      height: cursorH,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        color: cursorOn ? AppColors.lcdExprText : Colors.transparent,
        borderRadius: BorderRadius.circular(1),
      ),
    );

    if (list.isEmpty) {
      // Empty slot: show cursor if active, otherwise a dim placeholder box
      if (hasCursor) {
        widgets.add(cursorBar());
      } else {
        widgets.add(
          Container(
            width: _sub * 0.8,
            height: _sub * 0.9,
            constraints: const BoxConstraints(minWidth: 12, minHeight: 12),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.lcdDimText.withValues(alpha: 0.4),
                width: 0.9,
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }
      return widgets;
    }

    for (int i = 0; i <= list.length; i++) {
      if (hasCursor && subIdx == i) widgets.add(cursorBar());
      if (i >= list.length) break;
      final t = list[i];
      if (t is SimpleToken) {
        widgets.add(
          Text(
            t.display,
            style: TextStyle(
              fontSize: _sub,
              color: textColor,
              fontFamily: 'monospace',
              letterSpacing: 0.3,
              height: 1.0,
            ),
          ),
        );
      }
    }

    return widgets;
  }
}
